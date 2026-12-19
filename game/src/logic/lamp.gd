extends RefCounted
class_name Lamp
## What a lamp lights in a maze (`ADR-0038`): every floor tile within `radius` steps of
## walking, so light follows the corridors and never shines through a wall, and every wall
## tile touching a lit floor tile, corners included, so the corridor's sides show. Pure.

var radius: int
var _paths: PathFinder


func _init(_radius: int, paths: PathFinder = PathFinder.new()):
	assert(_radius >= 0, "A lamp's radius is at least 0")
	radius = _radius
	_paths = paths


## The lit tiles, as keys.
##
## Args:
##     world: The maze.
##     from: Where the lamp is.
## Returns:
##     A dictionary whose keys are the lit tiles (`Vector2i`).
func lit_tiles(world: GridWorld, from: Vector2i) -> Dictionary:
	var lit := {}
	var walk := _paths.distances_from(world, from)
	for tile in walk:
		if walk[tile] > radius:
			continue
		lit[tile] = true
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				var side: Vector2i = tile + Vector2i(dx, dy)
				if world.is_within_bounds(side) and world.is_wall(side):
					lit[side] = true
	return lit
