extends Resource
class_name LevelData

@export var width: int = 0
@export var height: int = 0
@export var start: Vector2i = Vector2i.ZERO
@export var goal: Vector2i = Vector2i.ZERO
@export var walls: Array[Vector2i] = []
## Tile size in pixels; 0 fits the level to the screen.
@export var tile_size: float = 64.0
## A generated maze instead of the fields above: cells across and down, and its seed.
## Zero cells means a hand-made level.
@export var maze_cols: int = 0
@export var maze_rows: int = 0
@export var maze_seed: int = 0


func create_world() -> GridWorld:
	if maze_cols > 0 and maze_rows > 0:
		var rng := RandomNumberGenerator.new()
		rng.seed = maze_seed
		return MazeGenerator.new(rng).generate(maze_cols, maze_rows)
	var start_pos := GridPos.new(start.x, start.y)
	var goal_pos := GridPos.new(goal.x, goal.y)
	return GridWorld.new(width, height, start_pos, goal_pos, walls)
