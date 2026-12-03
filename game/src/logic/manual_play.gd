extends RefCounted
class_name ManualPlay
## One manual-play run on a level: where the hero is, moving it, restarting it.
##
## Holds a copy of the start position and restores it on reset (`_meta/architecture.md`,
## Restart). Pure core: no Node, Input or clock.

var _world: GridWorld
var _movement_service: MovementService
var _start_position: GridPos
var _current_position: GridPos


func _init(world: GridWorld, movement_service: MovementService):
	assert(world != null, "ManualPlay requires a world")
	assert(movement_service != null, "ManualPlay requires a movement_service")
	_world = world
	_movement_service = movement_service
	_start_position = GridPos.new(world.start.x, world.start.y)
	_current_position = GridPos.new(_start_position.x, _start_position.y)
	assert(_world.is_within_bounds(Vector2i(_start_position.x, _start_position.y)), "Start position must be within world bounds")


## Tries one move and updates the hero's position when it succeeds.
##
## Args:
##     direction: One of the four unit offsets (`ADR-0008`).
## Returns:
##     The `MoveResult`, moved or blocked with its reason.
func try_move(direction: Vector2i) -> MoveResult:
	var result := _movement_service.try_move(_world, _current_position, direction)
	if result.is_moved():
		_current_position = GridPos.new(result.destination.x, result.destination.y)
	return result


func reset() -> void:
	_current_position = GridPos.new(_start_position.x, _start_position.y)


## Returns a copy, so a caller cannot move the hero by editing it.
func get_current_position() -> GridPos:
	return GridPos.new(_current_position.x, _current_position.y)


func is_at_goal() -> bool:
	return _world.is_goal(_current_position)
