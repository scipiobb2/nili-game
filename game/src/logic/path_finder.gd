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
	var start := Vector2i(from.x, from.y)
	var target := Vector2i(to.x, to.y)
	var distance := {start: 0}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var tile := queue[head]
		head += 1
		if tile == target:
			return distance[tile]
		for direction in MazeGenerator.DIRECTIONS:
			var next := tile + direction
			if not distance.has(next) and world.is_walkable(next):
				distance[next] = distance[tile] + 1
				queue.append(next)
	return UNREACHABLE
