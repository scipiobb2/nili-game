extends RefCounted
class_name TelemetrySink
## Turns the core's run events into telemetry events (`design/telemetry.md`) and appends
## them, one JSON object per line, to a local file for this session.
##
## The one place that emits telemetry: it checks each event's fields against an allowed
## list and a size limit. Best effort: a failure prints a debug line and never reaches the
## player or changes the game (core-rule 10).

const SCHEMA_VERSION := 1
const MAX_EVENT_BYTES := 4096
const PLAYER_ID_FILE := "player_id.txt"

## Telemetry's name for the core's run entry (`design/telemetry.md`, Level attempt).
const ENTRY_NAMES := {RunEvent.ENTRY_START: "select", RunEvent.ENTRY_RESTART: "restart"}
## The fixed lists for `log_cell_opened` (`design/telemetry.md`). They mirror the log
## strip's cell kinds and causes; a test keeps the two in step.
const LOG_CELL_KINDS: Array[String] = [
	"move", "bump", "chalk", "goal", "go", "turn_left", "turn_right"
]
const LOG_CELL_CAUSES: Array[String] = ["key", "rule", "none"]

## The fields each event may carry beyond the envelope.
const ALLOWED_PROPERTIES := {
	"session_start": ["cold_start"],
	"session_end": ["reason"],
	"rules_changed": ["rules", "otherwise", "loop", "repeat_count", "blocks"],
	"log_cell_opened": ["kind", "cause"],
	"bear_scored": ["level_id", "attempt_id", "stars", "cuts", "bear_cost", "best_steps"],
	"level_start":
	[
		"level_id",
		"attempt_id",
		"entry",
		"maze_seed",
		"maze_difficulty",
		"maze_cols",
		"maze_rows",
		"maze_version"
	],
	"level_win": ["level_id", "attempt_id", "steps_taken", "attempt_elapsed_ms"],
	"level_fail": ["level_id", "attempt_id", "attempt_elapsed_ms", "reason"],
	"manual_move":
	[
		"level_id",
		"attempt_id",
		"sequence_index",
		"direction",
		"outcome",
		"position_before",
		"position_after",
		"blocked_reason"
	],
	"auto_move":
	[
		"level_id",
		"attempt_id",
		"sequence_index",
		"direction",
		"outcome",
		"position_before",
		"position_after",
		"blocked_reason"
	],
}

var _directory: String
var _level_id: String
## What rebuilds the level's maze (`ADR-0036`); null for a hand-made level.
var _maze_spec: MazeSpec
var _clock
var _ids
var _app_version: String
var _platform: String
var _player_id: String
var _session_id: String
var _session_start_ms: int
var _session_path: String
var _attempt_id := ""
var _attempt_start_ms := 0
var _attempt_won := false


## Opens a session and records `session_start`.
##
## Args:
##     directory: Where files go, e.g. "user://telemetry".
##     level_id: The level being played.
##     clock: An object with `now_ms() -> int` (a `SteadyClock`, or a fake in tests).
##     ids: An object with `next() -> String` (a `UuidSource`, or a fake in tests).
##     app_version: The build's version, from the release tag.
##     platform: "web" or "desktop".
func _init(directory: String, level_id: String, clock, ids, app_version: String, platform: String):
	_directory = directory
	_level_id = level_id
	_clock = clock
	_ids = ids
	_app_version = app_version
	_platform = platform
	_session_start_ms = _clock.now_ms()
	DirAccess.make_dir_recursive_absolute(_directory)
	_player_id = _load_or_create_player_id()
	_session_id = _ids.next()
	_session_path = "%s/session-%s.jsonl" % [_directory, _session_id]
	_emit("session_start", {"cold_start": true})


## A sink wired to this build: steady clock, random IDs, the version and platform.
static func for_this_build(level_id: String) -> TelemetrySink:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	if version == "":
		version = "dev"  # a local build; release builds get the tag's version
	var platform := "web" if OS.has_feature("web") else "desktop"
	return TelemetrySink.new(
		"user://telemetry", level_id, SteadyClock.new(), UuidSource.new(), version, platform
	)


## Records each core event as telemetry, in order.
func record(events: Array[RunEvent]) -> void:
	for event in events:
		var fields := event.get_fields()
		match event.kind:
			RunEvent.KIND_RUN_STARTED:
				_start_attempt(fields["entry"])
			RunEvent.KIND_MOVE:
				_record_move(fields)
			RunEvent.KIND_GOAL_REACHED:
				_attempt_won = true
				_emit(
					"level_win",
					_attempt_fields(
						{
							"steps_taken": fields["steps_taken"],
							"attempt_elapsed_ms": _attempt_elapsed()
						}
					)
				)


## Records the switched-on rules after the player changes them (experiments E2, E3), as
## "condition->action" names from the fixed lists, in order. No free text.
func record_rules(book: RuleBook) -> void:
	var rules: Array[String] = []
	var otherwise: Array[bool] = []
	var all_rules := book.get_rules()
	for index in all_rules.size():
		var rule := all_rules[index]
		# An unfinished rule never runs, so it is not part of the program (`ADR-0041`).
		if not rule.runs():
			continue
		# Only names from the fixed lists ever leave (`design/telemetry.md`): a rule edited
		# to anything else drops the whole event (push review follow-up, 2026-12-08).
		if not (Rule.CONDITIONS.has(rule.condition) and Rule.ACTIONS.has(rule.action)):
			print_debug("Telemetry: dropped rules_changed, a rule name is not on the fixed lists")
			return
		rules.append("%s->%s" % [rule.condition, rule.action])
		otherwise.append(book.continues_chain(index))
	# Each block: how it runs and how many of the rules that run are in it (`ADR-0044`).
	var blocks: Array[Dictionary] = []
	for block in book.get_blocks():
		# Only names from the fixed list leave (push review 2026-12-20).
		if not RuleBlock.RUNS.has(block.runs):
			print_debug("Telemetry: dropped rules_changed, a block mode is not on the fixed list")
			return
		var running := 0
		for rule in block.rules:
			if rule.runs():
				running += 1
		blocks.append({"runs": block.runs, "count": block.count, "rules": running})
	var loop := "none"
	var repeat_count := book.get_repeat()
	if book.block_count() > 1:
		loop = "blocks"
		repeat_count = 0
	elif book.get_repeat() > 0:
		loop = "repeat"
	elif book.is_until_stuck():
		loop = "until_stuck"
	_emit(
		"rules_changed",
		{
			"rules": rules,
			"otherwise": otherwise,
			"loop": loop,
			"repeat_count": repeat_count,
			"blocks": blocks,
		}
	)


## Records `log_cell_opened` (`ADR-0027`): she tapped a log cell to see its details.
## Only names from the fixed lists leave; anything else drops the event.
##
## Args:
##     kind: The cell's kind, one of `LOG_CELL_KINDS`.
##     cause: What caused it, one of `LOG_CELL_CAUSES`.
func record_log_cell(kind: String, cause: String) -> void:
	if not (LOG_CELL_KINDS.has(kind) and LOG_CELL_CAUSES.has(cause)):
		print_debug("Telemetry: dropped log_cell_opened, a name is not on the fixed lists")
		return
	_emit("log_cell_opened", {"kind": kind, "cause": cause})


## Records `bear_scored` (`ADR-0033`): the bear's walk ended and the route was scored.
##
## Args:
##     stars: 1 to 3.
##     cuts: Cuts made in the map editor.
##     bear_cost: The scored cost of the walk.
##     best_steps: The best possible route.
func record_bear_scored(stars: int, cuts: int, bear_cost: int, best_steps: int) -> void:
	_emit(
		"bear_scored",
		_attempt_fields(
			{"stars": stars, "cuts": cuts, "bear_cost": bear_cost, "best_steps": best_steps}
		)
	)


## Records `session_end`, best effort.
##
## Args:
##     reason: "quit", "crash", "background" or "unknown".
func close(reason: String) -> void:
	_emit("session_end", {"reason": reason})


## Switches to another level within the same session; the next `run_started` opens an
## attempt on it. A generated maze's spec goes into each `level_start`, so the maze can be
## rebuilt (`ADR-0036`).
func change_level(level_id: String, maze_spec: MazeSpec = null) -> void:
	_level_id = level_id
	_maze_spec = maze_spec
	_attempt_id = ""


## The maze lab is remaking the maze under an attempt not yet won: that attempt ends as a
## `level_fail` with reason "other", so its start has an end (push review, 2026-12-19;
## `design/telemetry.md`). Moving on to the next level records no fail.
func abandon_attempt() -> void:
	if _attempt_id == "" or _attempt_won:
		return
	_emit(
		"level_fail", _attempt_fields({"attempt_elapsed_ms": _attempt_elapsed(), "reason": "other"})
	)
	_attempt_id = ""


## Where this session's events are written.
func get_session_path() -> String:
	return _session_path


func _start_attempt(entry: String) -> void:
	if _attempt_id != "" and not _attempt_won and entry == RunEvent.ENTRY_RESTART:
		_emit(
			"level_fail",
			_attempt_fields({"attempt_elapsed_ms": _attempt_elapsed(), "reason": "restart"})
		)
	_attempt_id = _ids.next()
	_attempt_start_ms = _clock.now_ms()
	_attempt_won = false
	var start_fields := {"entry": ENTRY_NAMES.get(entry, "select")}
	if _maze_spec != null:
		start_fields["maze_seed"] = _maze_spec.maze_seed
		start_fields["maze_cols"] = _maze_spec.cols
		start_fields["maze_rows"] = _maze_spec.rows
		start_fields["maze_version"] = _maze_spec.generator_version
		if not _maze_spec.is_legacy():
			start_fields["maze_difficulty"] = _maze_spec.difficulty
	_emit("level_start", _attempt_fields(start_fields))


func _record_move(fields: Dictionary) -> void:
	var properties := _attempt_fields(
		{
			"sequence_index": fields["sequence_index"],
			"direction": fields["direction"],
			"outcome": fields["outcome"],
			"position_before": fields["position_before"],
			"position_after": fields["position_after"],
		}
	)
	if fields["outcome"] == "blocked":
		properties["blocked_reason"] = fields["blocked_reason"]
	var is_auto: bool = fields.get("source") == RunEvent.SOURCE_AUTO
	_emit("auto_move" if is_auto else "manual_move", properties)


func _attempt_fields(extra: Dictionary) -> Dictionary:
	var properties := {"level_id": _level_id, "attempt_id": _attempt_id}
	properties.merge(extra)
	return properties


func _attempt_elapsed() -> int:
	return _clock.now_ms() - _attempt_start_ms


func _emit(event_name: String, properties: Dictionary) -> void:
	var allowed: Array = ALLOWED_PROPERTIES.get(event_name, [])
	for key in properties:
		if not allowed.has(key):
			print_debug("Telemetry: dropped %s, field %s is not allowed" % [event_name, key])
			return
	var record := {
		"event_name": event_name,
		"event_id": _ids.next(),
		"schema_version": SCHEMA_VERSION,
		"t_ms": _clock.now_ms() - _session_start_ms,
		"player_id": _player_id,
		"session_id": _session_id,
		"app_version": _app_version,
		"platform": _platform,
		"telemetry_enabled": true,
		"consent_version": "",
	}
	record.merge(properties)
	var line := JSON.stringify(record, "", true)
	if line.to_utf8_buffer().size() > MAX_EVENT_BYTES:
		print_debug("Telemetry: dropped %s, over %d bytes" % [event_name, MAX_EVENT_BYTES])
		return
	_append_line(line)


func _append_line(line: String) -> void:
	var file := FileAccess.open(
		_session_path,
		FileAccess.READ_WRITE if FileAccess.file_exists(_session_path) else FileAccess.WRITE
	)
	if file == null:
		print_debug(
			"Telemetry: could not write %s (%s)" % [_session_path, FileAccess.get_open_error()]
		)
		return
	file.seek_end()
	file.store_line(line)
	file.close()


func _load_or_create_player_id() -> String:
	var path := "%s/%s" % [_directory, PLAYER_ID_FILE]
	if FileAccess.file_exists(path):
		var stored := FileAccess.get_file_as_string(path).strip_edges()
		if stored != "":
			return stored
	var fresh: String = _ids.next()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(fresh)
		file.close()
	return fresh
