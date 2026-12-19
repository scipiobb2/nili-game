extends RefCounted
class_name PathFinder
## Shortest routes on a grid, by breadth-first search. Used to score how close the bear's
## walk is to the best possible route.

const UNREACHABLE := -1


## Counts the fewest moves from one tile to another.
##
## Args:
##     world: The level, for walls and bounds.
##     from: Where the walk starts.
##     to: Where it ends.
## Returns:
##     The number of moves, or `UNREACHABLE` (-1) when no route exists.
func shortest_steps(world: GridWorld, from: GridPos, to: GridPos) -> int:
	var distance := distances_from(world, Vector2i(from.x, from.y))
	return distance.get(Vector2i(to.x, to.y), UNREACHABLE)


## The tile farthest from `from` by walking; of two equally far, the first one found.
func farthest_from(world: GridWorld, from: Vector2i) -> Vector2i:
	var distance := distances_from(world, from)
	var farthest := from
	for tile in distance:
		if distance[tile] > distance[farthest]:
			farthest = tile
	return farthest


## Walking distance from one tile to every tile it can reach.
##
## Args:
##     world: The level, for walls and bounds.
##     from: Where the walks start.
##     blocked: Tiles the walks may not enter, as keys (the start may be one of them).
## Returns:
##     A dictionary from each reachable tile (`Vector2i`) to its number of moves. Its keys
##     come in breadth-first order, so the first of two equally far tiles is fixed.
func distances_from(world: GridWorld, from: Vector2i, blocked: Dictionary = {}) -> Dictionary:
	var distance := {from: 0}
	var queue: Array[Vector2i] = [from]
	var head := 0
	while head < queue.size():
		var tile := queue[head]
		head += 1
		for direction in MazeGenerator.DIRECTIONS:
			var next := tile + direction
			if not distance.has(next) and not blocked.has(next) and world.is_walkable(next):
				distance[next] = distance[tile] + 1
				queue.append(next)
	return distance
