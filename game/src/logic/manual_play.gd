extends RefCounted
class_name ManualPlay
## One manual-play run on a level: where the hero is and faces, moving it, restarting it,
## and the run's event stream. With a reflex set (experiment E2), each manual move may be
## followed by automatic ones.
##
## Holds a copy of the start position and restores it on reset (`_meta/architecture.md`,
## Restart). Every action adds to the event stream (`RunEvent`); a reset starts a new run.
## Pure core: no Node, Input or clock.

var _world: GridWorld
var _movement_service: MovementService
var _start_position: GridPos
var _current_position: GridPos
var _events: Array[RunEvent] = []
var _undelivered_from := 0
var _moves_in_run := 0
## The way the hero faces: the last direction it tried, even when blocked (`ADR-0010`).
var _facing := Vector2i.ZERO
var _reflex: CorridorReflex


func _init(world: GridWorld, movement_service: MovementService):
	assert(world != null, "ManualPlay requires a world")
	assert(movement_service != null, "ManualPlay requires a movement_service")
	_world = world
	_movement_service = movement_service
	_start_position = GridPos.new(world.start.x, world.start.y)
	_current_position = GridPos.new(_start_position.x, _start_position.y)
	assert(
		_world.is_within_bounds(Vector2i(_start_position.x, _start_position.y)),
		"Start position must be within world bounds"
	)
	_start_run(RunEvent.ENTRY_START)


## Tries one move and updates the hero's position when it succeeds.
##
## Args:
##     direction: One of the four unit offsets (`ADR-0008`).
## Returns:
##     The `MoveResult`, moved or blocked with its reason.
func try_move(direction: Vector2i) -> MoveResult:
	var result := _apply_move(direction, RunEvent.SOURCE_MANUAL)
	if result.is_moved() and _reflex != null:
		_run_reflex()
	return result


## Turns the automatic reflex on (a `CorridorReflex`) or off (`null`).
func set_reflex(reflex: CorridorReflex) -> void:
	_reflex = reflex


func has_reflex() -> bool:
	return _reflex != null


## The way the hero faces; `Vector2i.ZERO` before its first move.
func get_facing() -> Vector2i:
	return _facing


func _apply_move(direction: Vector2i, source: String) -> MoveResult:
	var result := _movement_service.try_move(_world, _current_position, direction)
	if absi(direction.x) + absi(direction.y) == 1:
		_facing = direction
	_events.append(RunEvent.move(_moves_in_run, direction, result, source))
	_moves_in_run += 1
	if result.is_moved():
		_current_position = GridPos.new(result.destination.x, result.destination.y)
		if is_at_goal():
			_events.append(RunEvent.goal_reached(_moves_in_run))
	return result


func _run_reflex() -> void:
	for _step in _reflex.max_steps:
		var direction := _reflex.next_direction(_world, _current_position, _facing)
		if direction == Vector2i.ZERO:
			return
		_apply_move(direction, RunEvent.SOURCE_AUTO)


## Puts the hero back on the start tile and begins a new run in the event stream.
func reset() -> void:
	_current_position = GridPos.new(_start_position.x, _start_position.y)
	_facing = Vector2i.ZERO
	_start_run(RunEvent.ENTRY_RESTART)


## Returns a copy, so a caller cannot move the hero by editing it.
func get_current_position() -> GridPos:
	return GridPos.new(_current_position.x, _current_position.y)


func is_at_goal() -> bool:
	return _world.is_goal(_current_position)


## The whole event stream since this play began, across restarts.
func get_events() -> Array[RunEvent]:
	return _events.duplicate()


## The events added since the last call, for a sink that forwards them once each.
func take_new_events() -> Array[RunEvent]:
	var fresh := _events.slice(_undelivered_from)
	_undelivered_from = _events.size()
	return fresh


func _start_run(entry: String) -> void:
	_moves_in_run = 0
	_events.append(RunEvent.run_started(_world, entry))
