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
## Zero cells means a hand-made level. Seed 0 means a new random maze each time; the
## caller draws the seed and keeps it, so the maze can be rebuilt.
@export var maze_cols: int = 0
@export var maze_rows: int = 0
@export var maze_seed: int = 0


func is_maze() -> bool:
	return maze_cols > 0 and maze_rows > 0


## True when each play should get a new random maze.
func wants_random_seed() -> bool:
	return is_maze() and maze_seed == 0


## Builds the level's world.
##
## Args:
##     seed_override: The seed to use for a random maze; ignored when the level fixes one.
## Returns:
##     The `GridWorld`.
func create_world(seed_override: int = 0) -> GridWorld:
	if is_maze():
		var rng := RandomNumberGenerator.new()
		rng.seed = maze_seed if maze_seed != 0 else seed_override
		return MazeGenerator.new(rng).generate(maze_cols, maze_rows)
	var start_pos := GridPos.new(start.x, start.y)
	var goal_pos := GridPos.new(goal.x, goal.y)
	return GridWorld.new(width, height, start_pos, goal_pos, walls)
