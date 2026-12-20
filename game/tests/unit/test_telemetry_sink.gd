extends GutTest
## The local telemetry sink (block 3.2): envelope, event mapping, IDs, allowed fields.

const DIRECTORY := "user://test_telemetry"
const ENVELOPE_KEYS := [
	"app_version",
	"consent_version",
	"event_id",
	"event_name",
	"platform",
	"player_id",
	"schema_version",
	"session_id",
	"t_ms",
	"telemetry_enabled"
]


class FakeClock:
	var now := 1000

	func now_ms() -> int:
		return now


class FakeIds:
	var count := 0

	func next() -> String:
		count += 1
		return "id-%d" % count


var _clock: FakeClock
var _ids: FakeIds


func before_each():
	_remove_directory()
	_clock = FakeClock.new()
	_ids = FakeIds.new()


func after_all():
	_remove_directory()


func _sink() -> TelemetrySink:
	return TelemetrySink.new(DIRECTORY, "level-1", _clock, _ids, "0.1.0", "desktop")


func _read(sink: TelemetrySink) -> Array:
	var records := []
	for line in FileAccess.get_file_as_string(sink.get_session_path()).split("\n", false):
		records.append(JSON.parse_string(line))
	return records


func _play() -> ManualPlay:
	var world := GridWorld.new(3, 1, GridPos.new(0, 0), GridPos.new(2, 0), [])
	return ManualPlay.new(world, MovementService.new())


func _remove_directory() -> void:
	var absolute := ProjectSettings.globalize_path(DIRECTORY)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute("%s/%s" % [absolute, file])
		DirAccess.remove_absolute(absolute)


func test_session_start_carries_the_full_envelope():
	var records := _read(_sink())
	assert_eq(records.size(), 1)
	var keys: Array = records[0].keys()
	keys.sort()
	var expected := ENVELOPE_KEYS.duplicate()
	expected.append("cold_start")
	expected.sort()
	assert_eq(keys, expected, "envelope field names are fixed")
	assert_eq(records[0]["event_name"], "session_start")
	assert_eq(records[0]["t_ms"], 0, "t_ms counts from the session start")
	assert_eq(records[0]["schema_version"], 1)
	assert_eq(records[0]["app_version"], "0.1.0")


func test_player_id_persists_and_session_id_changes():
	var first: Dictionary = _read(_sink())[0]
	var second: Dictionary = _read(_sink())[0]
	assert_eq(first["player_id"], second["player_id"], "same install, same player_id")
	assert_ne(first["session_id"], second["session_id"], "a new session each launch")


func test_a_won_run_maps_to_level_start_moves_and_level_win():
	var sink := _sink()
	var play := _play()
	sink.record(play.take_new_events())
	_clock.now = 1500
	play.try_move(Vector2i.LEFT)
	play.try_move(Vector2i.RIGHT)
	_clock.now = 2200
	play.try_move(Vector2i.RIGHT)
	sink.record(play.take_new_events())

	var names := []
	for record in _read(sink):
		names.append(record["event_name"])
	assert_eq(
		names,
		["session_start", "level_start", "manual_move", "manual_move", "manual_move", "level_win"]
	)

	var records := _read(sink)
	assert_eq(records[1]["entry"], "select")
	assert_eq(records[2]["blocked_reason"], "bounds", "a blocked move names its reason")
	assert_false(records[3].has("blocked_reason"), "a successful move has no reason")
	assert_eq(records[5]["steps_taken"], 3)
	assert_eq(records[5]["attempt_elapsed_ms"], 1200)
	assert_eq(records[5]["t_ms"], 1200)
	assert_eq(records[2]["attempt_id"], records[5]["attempt_id"], "one attempt")


func test_a_restart_without_a_win_records_level_fail():
	# Events are forwarded after each action, as the game does: the sink stamps time on arrival.
	var sink := _sink()
	var play := _play()
	sink.record(play.take_new_events())
	play.try_move(Vector2i.RIGHT)
	sink.record(play.take_new_events())
	_clock.now = 1800
	play.reset()
	sink.record(play.take_new_events())
	var records := _read(sink)
	assert_eq(records[3]["event_name"], "level_fail")
	assert_eq(records[3]["reason"], "restart")
	assert_eq(records[3]["attempt_elapsed_ms"], 800)
	assert_eq(records[4]["event_name"], "level_start")
	assert_eq(records[4]["entry"], "restart")
	assert_ne(records[4]["attempt_id"], records[1]["attempt_id"], "a new attempt")


func test_fields_outside_the_allowed_list_drop_the_event():
	var sink := _sink()
	sink._emit("manual_move", {"level_id": "level-1", "player_name": "x"})
	assert_eq(_read(sink).size(), 1, "only session_start was written")


func test_close_records_session_end():
	var sink := _sink()
	sink.close("quit")
	var records := _read(sink)
	assert_eq(records[1]["event_name"], "session_end")
	assert_eq(records[1]["reason"], "quit")


func test_uuid_source_makes_version_4_uuids():
	var source := UuidSource.new()
	var uuid := source.next()
	var pattern := RegEx.new()
	# 8-4-4-4-12 lowercase hex, version nibble 4, variant 8, 9, a or b (RFC 4122).
	pattern.compile("^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$")
	assert_not_null(pattern.search(uuid), "%s is a version-4 UUID" % uuid)
	assert_ne(uuid, source.next(), "two calls differ")


func test_change_level_tags_the_next_attempt_with_the_new_level():
	var sink := _sink()
	var first := _play()
	sink.record(first.take_new_events())
	sink.change_level("level-2")
	var second := _play()
	sink.record(second.take_new_events())
	var records := _read(sink)
	assert_eq(records[1]["level_id"], "level-1")
	assert_eq(records[2]["event_name"], "level_start")
	assert_eq(records[2]["level_id"], "level-2")
	assert_eq(records.size(), 3, "no level_fail when moving on")


func test_rule_moves_are_recorded_as_auto_move_and_checks_are_not_sent():
	var sink := _sink()
	var play := _play()
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	play.run_rules()
	sink.record(play.take_new_events())
	var names := []
	for record in _read(sink):
		names.append(record["event_name"])
	assert_eq(
		names,
		["session_start", "level_start", "manual_move", "auto_move", "level_win"],
		"rule checks stay in the core's stream (design/telemetry.md)"
	)


func test_level_start_carries_the_maze_seed_when_there_is_one():
	var sink := _sink()
	sink.change_level("maze-1", MazeSpec.new(10, 6, 4242, MazeSpec.LEGACY, 1))
	sink.record(_play().take_new_events())
	var starts := _starts(sink)
	assert_eq(starts[0]["maze_seed"], 4242)
	assert_false(starts[0].has("maze_difficulty"), "no difficulty for a legacy maze")
	sink.change_level("hand-made")
	sink.record(_play().take_new_events())
	assert_false(_starts(sink)[1].has("maze_seed"), "no seed for a hand-made level")
	assert_false(_starts(sink)[1].has("maze_cols"), "no size for a hand-made level")
	sink.change_level("maze-3", MazeSpec.new(35, 20, 99, 80, 7))
	sink.record(_play().take_new_events())
	var harder: Dictionary = _starts(sink)[2]
	assert_true(harder.has("maze_difficulty"), "seed, size and difficulty rebuild the maze")
	# JSON numbers come back as floats.
	assert_eq(int(harder.get("maze_difficulty", -1)), 80)
	assert_eq(int(harder.get("maze_cols", -1)), 35)
	assert_eq(int(harder.get("maze_rows", -1)), 20)
	assert_eq(int(harder.get("maze_version", -1)), 7, "the settings' version too")


# Push review, 2026-12-19: a maze remade by the lab closes the attempt left unfinished.
func test_a_remade_maze_closes_the_unfinished_attempt():
	var sink := _sink()
	sink.change_level("maze-1", MazeSpec.new(10, 6, 1, 50, 1))
	sink.record(_play().take_new_events())
	sink.abandon_attempt()
	sink.abandon_attempt()
	sink.change_level("maze-1", MazeSpec.new(15, 9, 1, 50, 1))
	var names: Array = []
	var fail: Dictionary = {}
	for record in _read(sink):
		names.append(record["event_name"])
		if record["event_name"] == "level_fail":
			fail = record
	assert_eq(names, ["session_start", "level_start", "level_fail"])
	assert_eq(fail.get("reason", ""), "other")
	assert_eq(fail.get("level_id", ""), "maze-1")


## The `level_start` records, in order.
func _starts(sink: TelemetrySink) -> Array:
	var starts := []
	for record in _read(sink):
		if record["event_name"] == "level_start":
			starts.append(record)
	return starts


func test_rule_changes_record_the_switched_on_rules_by_name():
	var sink := _sink()
	var book := RuleBook.starter()
	book.get_rules()[1].enabled = true
	sink.record_rules(book)
	var record: Dictionary = _read(sink)[1]
	assert_eq(record["event_name"], "rules_changed")
	assert_eq(record["rules"], ["only_one_way_on->take_that_way"])


# ADR-0041: an unfinished rule never runs, so it is not part of the recorded program.
func test_rule_changes_leave_out_an_unfinished_rule():
	var sink := _sink()
	var book := RuleBook.new()
	book.add(Rule.new(Rule.EMPTY, Rule.ACTION_TURN_BACK))
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	sink.record_rules(book)
	var record: Dictionary = _read(sink)[1]
	assert_eq(record["rules"], ["dead_end->turn_back"], "only the rule that runs")


# Push review, 2026-12-08: an "otherwise" switch or a loop card changes the record too, with
# fixed-list fields only.
func test_rule_changes_record_chains_and_the_loop_card():
	var sink := _sink()
	var book := RuleBook.starter()
	for rule in book.get_rules():
		rule.enabled = true
	book.get_rules()[2].otherwise = true
	book.set_until_stuck(true)
	sink.record_rules(book)
	var record: Dictionary = _read(sink)[1]
	assert_eq(record["otherwise"], [false, false, true], "rule 3 continues a chain")
	assert_eq(record["loop"], "until_stuck")
	assert_eq(record["repeat_count"], 0)
	book.set_repeat(4)
	sink.record_rules(book)
	var second: Dictionary = _read(sink)[2]
	assert_eq(second["loop"], "repeat")
	assert_eq(int(second["repeat_count"]), 4, "JSON reads numbers back as floats")


# ADR-0044: a program of two or more blocks says "blocks", and each block how it runs and
# how many rules that run are in it; a block move changes the record.
func test_rule_changes_record_the_blocks():
	var sink := _sink()
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_WALL_LEFT, Rule.ACTION_TURN_RIGHT))
	sink.record_rules(book)
	var single: Dictionary = _read(sink)[1]
	assert_eq(single["loop"], "none")
	assert_eq(single["blocks"].size(), 1)
	var second := book.add_block()
	book.set_block_runs(second, RuleBlock.RUNS_TIMES, 3)
	book.add_to_block(second, Rule.new(Rule.CONDITION_WALL_RIGHT, Rule.ACTION_STEP))
	book.add_to_block(second, Rule.new(Rule.CONDITION_DEAD_END, Rule.EMPTY))
	sink.record_rules(book)
	var record: Dictionary = _read(sink)[2]
	assert_eq(record["loop"], "blocks")
	assert_eq(int(record["repeat_count"]), 0)
	assert_eq(record["blocks"][0], {"runs": "once", "count": 0.0, "rules": 1.0})
	assert_eq(
		record["blocks"][1], {"runs": "times", "count": 3.0, "rules": 1.0}, "the ? rule is out"
	)
	book.move_block(1, -1)
	sink.record_rules(book)
	assert_eq(_read(sink)[3]["blocks"][0]["runs"], "times", "a block move shows")


# Push review follow-up: a rule name outside the fixed lists never leaves.
func test_a_rule_name_off_the_fixed_lists_drops_the_event():
	var sink := _sink()
	var book := RuleBook.starter()
	book.get_rules()[0].enabled = true
	book.get_rules()[0].action = "sample text"
	sink.record_rules(book)
	assert_eq(_read(sink).size(), 1, "only the session start; the rules event was dropped")
	# Push review, 2026-12-20: a block's mode is checked the same way.
	book.get_rules()[0].action = Rule.ACTION_TURN_BACK
	book.get_blocks()[0].runs = "sample text"
	sink.record_rules(book)
	assert_eq(_read(sink).size(), 1, "a block mode off the list drops it too")


# Block 4.1p (`ADR-0027`): opening a log cell records what kind of cell and what kind of
# cause, from fixed lists only.
func test_opening_a_log_cell_records_its_kind_and_cause():
	var sink := _sink()
	sink.record_log_cell(LogStrip.KIND_BUMP, LogStrip.CAUSE_RULE)
	var records := _read(sink)
	assert_eq(records.size(), 2, "session_start, then the event")
	var record: Dictionary = records[records.size() - 1]
	assert_eq(record["event_name"], "log_cell_opened")
	assert_eq(record.get("kind"), "bump")
	assert_eq(record.get("cause"), "rule")


func test_a_log_cell_outside_the_fixed_lists_is_dropped():
	var sink := _sink()
	sink.record_log_cell("anything", LogStrip.CAUSE_KEY)
	sink.record_log_cell(LogStrip.KIND_MOVE, "free text")
	assert_eq(_read(sink).size(), 1, "only session_start was written")


func test_the_log_cell_lists_match_the_strip():
	assert_eq(TelemetrySink.LOG_CELL_KINDS, LogStrip.KINDS)
	assert_eq(TelemetrySink.LOG_CELL_CAUSES, LogStrip.CAUSES)


# Block 4.1o (`ADR-0033`): the bear's scored walk, numbers and IDs only.
func test_a_scored_walk_records_stars_cuts_and_cost():
	var sink := _sink()
	sink.record(_play().take_new_events())
	sink.record_bear_scored(2, 1, 4, 3)
	var records := _read(sink)
	var record: Dictionary = records[records.size() - 1]
	assert_eq(record["event_name"], "bear_scored")
	assert_eq(
		[
			int(record["stars"]),
			int(record["cuts"]),
			int(record["bear_cost"]),
			int(record["best_steps"])
		],
		[2, 1, 4, 3]
	)
	assert_eq(record.get("level_id"), "level-1")
	assert_true(record.has("attempt_id"))
