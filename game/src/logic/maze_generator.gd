extends RefCounted
class_name MazeGenerator
## Builds perfect mazes (one route between any two tiles) with the growing-tree method
## (`design/maze-research.md`). Deterministic: the caller passes a seeded generator, so the
## same seed always gives the same maze (core-rule 9).
##
## The growing tree keeps a list of cells still being carved and, each step, carves on from
## one of them. Which one is the `newest_chance` dial (`ADR-0036`): always the newest gives
## the recursive backtracker's long winding corridors; a random one gives many short side
## branches, like Prim's method. At 1.0 the generator draws no extra random numbers, so it
## makes exactly the mazes the backtracker made before the dial (pinned by
## `tests/regression/test_maze_generator_golden.gd`).
##
## A maze of `cols` x `rows` cells is a grid of (2 * cols + 1) x (2 * rows + 1) tiles: cells
## sit on odd coordinates, walls fill the rest, and carving opens the wall between two cells.

## Neighbour order is fixed so the seed alone decides the maze.
const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## Always carve on from the newest cell: the recursive backtracker.
const BACKTRACKER := 1.0

var _rng: RandomNumberGenerator


func _init(rng: RandomNumberGenerator):
	assert(rng != null, "MazeGenerator requires a seeded RandomNumberGenerator")
	_rng = rng


## Carves a maze from the top-left cell; the goal is the bottom-right cell.
##
## Args:
##     cols: Cells across, at least 2.
##     rows: Cells down, at least 2.
##     newest_chance: From 0.0 to 1.0, the chance of carving on from the newest cell rather
##         than a random one. 1.0 (the default) is the recursive backtracker.
## Returns:
##     A `GridWorld` with start (1, 1) and goal at the opposite corner.
func generate(cols: int, rows: int, newest_chance: float = BACKTRACKER) -> GridWorld:
	assert(cols >= 2 and rows >= 2, "A maze needs at least 2x2 cells")
	assert(newest_chance >= 0.0 and newest_chance <= 1.0, "newest_chance is a share, 0 to 1")
	var width := 2 * cols + 1
	var height := 2 * rows + 1
	var open_tiles := {Vector2i(1, 1): true}
	var visited := {Vector2i.ZERO: true}
	var stack: Array[Vector2i] = [Vector2i.ZERO]

	while not stack.is_empty():
		var index := _pick_index(stack.size(), newest_chance)
		var cell: Vector2i = stack[index]
		var choices: Array[Vector2i] = []
		for direction in DIRECTIONS:
			var next := cell + direction
			if (
				next.x >= 0
				and next.x < cols
				and next.y >= 0
				and next.y < rows
				and not visited.has(next)
			):
				choices.append(direction)
		if choices.is_empty():
			stack.remove_at(index)
			continue
		var step: Vector2i = choices[_rng.randi_range(0, choices.size() - 1)]
		var next_cell := cell + step
		visited[next_cell] = true
		open_tiles[_cell_to_tile(cell) + step] = true
		open_tiles[_cell_to_tile(next_cell)] = true
		stack.append(next_cell)

	var walls: Array[Vector2i] = []
	for y in height:
		for x in width:
			if not open_tiles.has(Vector2i(x, y)):
				walls.append(Vector2i(x, y))
	return GridWorld.new(
		width, height, GridPos.new(1, 1), GridPos.new(width - 2, height - 2), walls
	)


## Which cell in the growing list to carve on from. At `BACKTRACKER` it is always the newest
## and no random number is drawn, which keeps the old mazes.
func _pick_index(size: int, newest_chance: float) -> int:
	if newest_chance >= BACKTRACKER or _rng.randf() < newest_chance:
		return size - 1
	return _rng.randi_range(0, size - 1)


static func _cell_to_tile(cell: Vector2i) -> Vector2i:
	return cell * 2 + Vector2i.ONE
