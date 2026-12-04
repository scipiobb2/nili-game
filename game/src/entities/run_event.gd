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
##     source: `SOURCE_MANUAL` for a key press, `SOURCE_AUTO` for a reflex move.
## Returns:
##     A `move` event with both positions, so a run can be rebuilt from any event.
static func move(
	sequence_index: int, direction: Vector2i, result: MoveResult, source: String = SOURCE_MANUAL
) -> RunEvent:
	return (
		RunEvent
		. new(
			KIND_MOVE,
			{
				"sequence_index": sequence_index,
				"direction": direction_name(direction),
				"outcome": "moved" if result.is_moved() else "blocked",
				"position_before": _position(result.start),
				"position_after": _position(result.destination),
				"blocked_reason": BLOCK_REASON_NAMES[result.block_reason],
				"source": source,
			}
		)
	)


## A rule chalked a tile (experiment E3).
static func chalk_marked(tile: Vector2i) -> RunEvent:
	return RunEvent.new(KIND_CHALK_MARKED, {"tile": {"x": tile.x, "y": tile.y}})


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
