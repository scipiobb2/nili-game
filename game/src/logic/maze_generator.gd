extends RefCounted
class_name MazeGenerator
## Builds perfect mazes (one route between any two tiles) with the recursive backtracker
## (`design/vision.md`, Later). Deterministic: the caller passes a seeded generator, so the
## same seed always gives the same maze (core-rule 9).
##
## A maze of `cols` x `rows` cells is a grid of (2 * cols + 1) x (2 * rows + 1) tiles: cells
## sit on odd coordinates, walls fill the rest, and carving opens the wall between two cells.

## Neighbour order is fixed so the seed alone decides the maze.
const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var _rng: RandomNumberGenerator


func _init(rng: RandomNumberGenerator):
	assert(rng != null, "MazeGenerator requires a seeded RandomNumberGenerator")
	_rng = rng


## Carves a maze from the top-left cell; the goal is the bottom-right cell.
##
## Args:
##     cols: Cells across, at least 2.
##     rows: Cells down, at least 2.
## Returns:
##     A `GridWorld` with start (1, 1) and goal at the opposite corner.
func generate(cols: int, rows: int) -> GridWorld:
	assert(cols >= 2 and rows >= 2, "A maze needs at least 2x2 cells")
	var width := 2 * cols + 1
	var height := 2 * rows + 1
	var open_tiles := {Vector2i(1, 1): true}
	var visited := {Vector2i.ZERO: true}
	var stack: Array[Vector2i] = [Vector2i.ZERO]

	while not stack.is_empty():
		var cell: Vector2i = stack.back()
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
			stack.pop_back()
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


static func _cell_to_tile(cell: Vector2i) -> Vector2i:
	return cell * 2 + Vector2i.ONE
