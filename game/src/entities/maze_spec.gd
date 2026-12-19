extends RefCounted
class_name MazeSpec
## Everything that rebuilds one generated maze (`ADR-0036`): its size in cells, its seed and
## its difficulty. With the level file and `config/maze.tres` of the same build, a spec
## always gives the same maze (core-rule 9). A value: fields are set once in `_init`.

## No difficulty: the recursive backtracker's maze, as before the dial.
const LEGACY := -1

var cols: int
var rows: int
var maze_seed: int
var difficulty: int
## Which settings of `config/maze.tres` made it (`MazeConfig.generator_version`), so a
## recorded maze is rebuilt with the settings it was made with.
var generator_version: int


func _init(_cols: int, _rows: int, _maze_seed: int, _difficulty: int, _generator_version: int):
	assert(_cols >= 2 and _rows >= 2, "A maze needs at least 2x2 cells")
	assert(_difficulty == LEGACY or (_difficulty >= 0 and _difficulty <= 100), "0 to 100, or -1")
	cols = _cols
	rows = _rows
	maze_seed = _maze_seed
	difficulty = _difficulty
	generator_version = _generator_version


func is_legacy() -> bool:
	return difficulty == LEGACY


func size() -> Vector2i:
	return Vector2i(cols, rows)
