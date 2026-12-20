extends RefCounted
class_name RunEvent
## One event in a run's event stream, made by the core as plain data
## (`_meta/architecture.md`, The event log).
##
## The same stream feeds replay, golden tests and telemetry. Field names follow
## `design/telemetry.md`, so the telemetry sink only adds its envelope. No clock: order is
## the event's place in the stream.

const KIND_RUN_STARTED := "run_started"
const KIND_MOVE := "move"
const KIND_GOAL_REACHED := "goal_reached"
const KIND_CHALK_MARKED := "chalk_marked"
## One rule checked during a Go (`ADR-0015`). Stays in the core's stream; telemetry does not
## send it yet (`design/telemetry.md`).
const KIND_RULE_CHECKED := "rule_checked"
## A rule not checked because an earlier rule in its "otherwise" chain held (`ADR-0025`).
const KIND_RULE_SKIPPED := "rule_skipped"
## A rule that said no earlier in this pass would say yes where the hero now stands: it was
## checked too early (`ADR-0035`). Stays in the core's stream, like `rule_checked`.
const KIND_RULE_MISSED := "rule_missed"
## A pass of a Repeat ×N run begins (`ADR-0021`): pass `pass` of `of`. Stays in the core's
## stream, like `rule_checked`.
const KIND_PASS_STARTED := "pass_started"
## A block of a program of two or more blocks begins (`ADR-0044`): its number from 1, how it
## runs (`RuleBlock.RUNS`) and its count. Stays in the core's stream and the run logs.
const KIND_BLOCK_STARTED := "block_started"
## A "repeat until stuck" run hit the round limit while still changing things (`ADR-0024`).
const KIND_LOOP_LIMIT_REACHED := "loop_limit_reached"
## "Pick a way" rolled the dice among two or more ways on (block 4.22).
const KIND_WAY_PICKED := "way_picked"
## A rule turned the hero a quarter turn without moving it (block 4.25).
const KIND_TURNED := "turned"
## The hero's map learned tiles (block 4.32, `ADR-0047`): why, and each new tile with its
## kind. Stays in the core's stream and the run logs; telemetry does not send it.
const KIND_MAP_GREW := "map_grew"
## The lamp's reach changed between Gos (block 4.32). Stays in the core's stream and the
## run logs.
const KIND_REACH_CHANGED := "reach_changed"

## Why the map grew: the run's start, a move that landed, a larger reach.
const MAP_CAUSE_START := "start"
const MAP_CAUSE_MOVE := "move"
const MAP_CAUSE_REACH := "reach"

const SOURCE_MANUAL := "manual"
const SOURCE_AUTO := "auto"

const ENTRY_START := "start"
const ENTRY_RESTART := "restart"

## Telemetry names for `MoveResult.BlockReason` (`design/telemetry.md`, Manual moves).
const BLOCK_REASON_NAMES := {
	MoveResult.BlockReason.NONE: "none",
	MoveResult.BlockReason.WALL: "wall",
	MoveResult.BlockReason.OUT_OF_BOUNDS: "bounds",
	MoveResult.BlockReason.INVALID_DIRECTION: "unknown",
}

var kind: String
var _fields: Dictionary


func _init(event_kind: String, fields: Dictionary):
	kind = event_kind
	_fields = fields.duplicate(true)


## Builds the event that opens a run.
##
## Args:
##     world: The level being played.
##     entry: `ENTRY_START` for a fresh run, `ENTRY_RESTART` after a restart.
## Returns:
##     A `run_started` event with the level's size, start and goal.
static func run_started(world: GridWorld, entry: String) -> RunEvent:
	return (
		RunEvent
		. new(
			KIND_RUN_STARTED,
			{
				"entry": entry,
				"level_width": world.width,
				"level_height": world.height,
				"start": _position(world.start),
				"goal": _position(world.goal),
			}
		)
	)


## Builds the event for one move attempt.
##
## Args:
##     sequence_index: The attempt's place in the run, counting from 0.
##     direction: The offset that was tried.
##     result: What the core decided.
##     rule_number: The rule that made the move, numbered from 1 as the player sees it;
##         0 for a key press.
## Returns:
##     A `move` event with both positions, so a run can be rebuilt from any event. A
##     rule's move is `source` "auto" and carries `rule`.
static func move(
	sequence_index: int, direction: Vector2i, result: MoveResult, rule_number: int = 0
) -> RunEvent:
	var fields := {
		"sequence_index": sequence_index,
		"direction": direction_name(direction),
		"outcome": "moved" if result.is_moved() else "blocked",
		"position_before": _position(result.start),
		"position_after": _position(result.destination),
		"blocked_reason": BLOCK_REASON_NAMES[result.block_reason],
		"source": SOURCE_AUTO if rule_number > 0 else SOURCE_MANUAL,
	}
	if rule_number > 0:
		fields["rule"] = rule_number
	return RunEvent.new(KIND_MOVE, fields)


## Rule `rule_number` chalked a tile (experiment E3).
static func chalk_marked(tile: Vector2i, rule_number: int) -> RunEvent:
	return RunEvent.new(
		KIND_CHALK_MARKED, {"tile": {"x": tile.x, "y": tile.y}, "rule": rule_number}
	)


## Rule `rule_number` (from 1) was checked during a Go; `held` says whether its condition
## held.
static func rule_checked(rule_number: int, rule: Rule, held: bool) -> RunEvent:
	return RunEvent.new(
		KIND_RULE_CHECKED,
		{"rule": rule_number, "condition": rule.condition, "action": rule.action, "held": held}
	)


## Rule `rule_number` (from 1) was skipped: an earlier rule in its chain held (`ADR-0025`).
static func rule_skipped(rule_number: int) -> RunEvent:
	return RunEvent.new(KIND_RULE_SKIPPED, {"rule": rule_number})


## Rule `rule_number` (from 1) said no earlier in this pass and would say yes now (`ADR-0035`).
static func rule_missed(rule_number: int) -> RunEvent:
	return RunEvent.new(KIND_RULE_MISSED, {"rule": rule_number})


## A "repeat until stuck" run stopped at the round limit after `rounds` rounds (`ADR-0024`).
## Builds the event of a roll for "pick a way".
##
## Args:
##     rule_number: The rule that rolled, from 1.
##     ways: The ways on it rolled among, in `RuleRunner.WAY_ORDER`.
##     roll: The outcome, an index into `ways`.
## Returns:
##     A `way_picked` event with the ways by name and the picked one.
static func way_picked(rule_number: int, ways: Array[Vector2i], roll: int) -> RunEvent:
	var names: Array[String] = []
	for way in ways:
		names.append(direction_name(way))
	return RunEvent.new(
		KIND_WAY_PICKED,
		{"rule": rule_number, "ways": names, "roll": roll, "direction": names[roll]}
	)


## Builds the event of a quarter turn.
##
## Args:
##     rule_number: The rule that turned the hero, from 1.
##     action: `Rule.ACTION_TURN_LEFT` or `Rule.ACTION_TURN_RIGHT`.
##     facing: The way the hero faces after the turn.
## Returns:
##     A `turned` event with the side and the new facing by name.
static func turned(rule_number: int, action: String, facing: Vector2i) -> RunEvent:
	var side := "left" if action == Rule.ACTION_TURN_LEFT else "right"
	return RunEvent.new(
		KIND_TURNED, {"rule": rule_number, "side": side, "facing": direction_name(facing)}
	)


## Builds the event of the map learning tiles.
##
## Args:
##     cause: `MAP_CAUSE_START`, `MAP_CAUSE_MOVE` or `MAP_CAUSE_REACH`.
##     tiles: The tiles newly known, in `HeroMap.reads_before` order.
##     kinds: The map's kinds by tile (`HeroMap.get_known`), to name what each is.
## Returns:
##     A `map_grew` event listing each tile as x, y and kind.
static func map_grew(cause: String, tiles: Array[Vector2i], kinds: Dictionary) -> RunEvent:
	var listed: Array[Dictionary] = []
	for tile in tiles:
		listed.append({"x": tile.x, "y": tile.y, "kind": kinds[tile]})
	return RunEvent.new(KIND_MAP_GREW, {"cause": cause, "tiles": listed})


## The lamp's reach is `reach` steps of walking from now on (block 4.32).
static func reach_changed(reach: int) -> RunEvent:
	return RunEvent.new(KIND_REACH_CHANGED, {"reach": reach})


static func loop_limit_reached(rounds: int) -> RunEvent:
	return RunEvent.new(KIND_LOOP_LIMIT_REACHED, {"rounds": rounds})


## Block `block_number` (from 1) begins: it runs `runs` (`RuleBlock.RUNS`), `count` times
## for "times", else with count 0 (`ADR-0044`).
static func block_started(block_number: int, runs: String, count: int) -> RunEvent:
	return RunEvent.new(KIND_BLOCK_STARTED, {"block": block_number, "runs": runs, "count": count})


## Pass `pass_number` of a loop run begins: of Repeat ×`of` (`ADR-0021`), or of a "repeat
## until stuck" run when `of` is 0 (`ADR-0024`).
static func pass_started(pass_number: int, of: int) -> RunEvent:
	return RunEvent.new(KIND_PASS_STARTED, {"pass": pass_number, "of": of})


static func goal_reached(steps_taken: int) -> RunEvent:
	return RunEvent.new(KIND_GOAL_REACHED, {"steps_taken": steps_taken})


## Names an offset as telemetry does: "up", "down", "left", "right", or "invalid".
static func direction_name(direction: Vector2i) -> String:
	match direction:
		Vector2i.UP:
			return "up"
		Vector2i.DOWN:
			return "down"
		Vector2i.LEFT:
			return "left"
		Vector2i.RIGHT:
			return "right"
	return "invalid"


## The offset for a telemetry direction name; `Vector2i.ZERO` for "invalid".
static func direction_vector(name: String) -> Vector2i:
	match name:
		"up":
			return Vector2i.UP
		"down":
			return Vector2i.DOWN
		"left":
			return Vector2i.LEFT
		"right":
			return Vector2i.RIGHT
	return Vector2i.ZERO


## Returns a copy of the event's fields, so a reader cannot change the stream.
func get_fields() -> Dictionary:
	return _fields.duplicate(true)


## The event as one line of JSON with sorted keys, for golden files and sinks.
func to_json() -> String:
	var record := get_fields()
	record["kind"] = kind
	return JSON.stringify(record, "", true)


static func _position(position: GridPos) -> Dictionary:
	return {"x": position.x, "y": position.y}
