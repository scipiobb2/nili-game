extends RefCounted
class_name Route
## What the hero did in its latest run: every move attempt in order, bumps included. The
## bear repeats exactly these actions (`design/concept.md`, E1), so detours and bumps cost
## it too.


## One action: the direction tried, and whether the hero moved or bumped.
class Action:
	var direction: Vector2i
	var moved: bool
	var from: GridPos
	var to: GridPos

	func _init(_direction: Vector2i, _moved: bool, _from: GridPos, _to: GridPos):
		direction = _direction
		moved = _moved
		from = _from
		to = _to


var _start := GridPos.new()
var _actions: Array[Action] = []


## Builds the route of the latest run in an event stream.
##
## Args:
##     events: A stream from `ManualPlay.get_events()`.
## Returns:
##     The start tile and every move attempt since the last `run_started`.
static func from_events(events: Array[RunEvent]) -> Route:
	var route := Route.new()
	for event in events:
		var fields := event.get_fields()
		match event.kind:
			RunEvent.KIND_RUN_STARTED:
				route._start = _to_pos(fields["start"])
				route._actions = []
			RunEvent.KIND_MOVE:
				route._actions.append(
					Action.new(
						RunEvent.direction_vector(fields["direction"]),
						fields["outcome"] == "moved",
						_to_pos(fields["position_before"]),
						_to_pos(fields["position_after"])
					)
				)
	return route


func get_start() -> GridPos:
	return GridPos.new(_start.x, _start.y)


## The actions in order. A copy of the list.
func get_actions() -> Array[Action]:
	return _actions.duplicate()


## Everything the bear does: every move and every bump.
func action_count() -> int:
	return _actions.size()


## Key presses: in manual play, one per action. Automatic moves will make these differ.
func press_count() -> int:
	return _actions.size()


func bump_count() -> int:
	var bumps := 0
	for action in _actions:
		if not action.moved:
			bumps += 1
	return bumps


static func _to_pos(point: Dictionary) -> GridPos:
	return GridPos.new(point["x"], point["y"])
