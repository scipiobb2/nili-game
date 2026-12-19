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
## The maze's difficulty, 0 (easy) to 100 (hard), for `MazeMaker` (`ADR-0036`). `LEGACY`
## (-1) keeps the recursive backtracker's maze with the goal in the far corner, exactly as
## before the dial, so seeds already played rebuild the same maze.
@export_range(-1, 100) var difficulty: int = LEGACY

## No difficulty: the maze as made before the dial.
const LEGACY := -1
## `create_world`'s default: use the level's own difficulty.
const LEVEL_DIFFICULTY := -2
const MAZE_CONFIG_PATH := "res://src/config/maze.tres"


func is_maze() -> bool:
	return maze_cols > 0 and maze_rows > 0


## True when each play should get a new random maze.
func wants_random_seed() -> bool:
	return is_maze() and maze_seed == 0


## Builds the level's world.
##
## Args:
##     seed_override: The seed to use for a random maze; ignored when the level fixes one.
##     difficulty_override: A difficulty to use instead of the level's (the maze lab's
##         `[` and `]`); `LEVEL_DIFFICULTY` keeps the level's, `LEGACY` the old maze.
## Returns:
##     The `GridWorld`.
func create_world(seed_override: int = 0, difficulty_override: int = LEVEL_DIFFICULTY) -> GridWorld:
	if is_maze():
		var chosen_seed := maze_seed if maze_seed != 0 else seed_override
		var chosen := difficulty if difficulty_override == LEVEL_DIFFICULTY else difficulty_override
		if chosen == LEGACY:
			var rng := RandomNumberGenerator.new()
			rng.seed = chosen_seed
			return MazeGenerator.new(rng).generate(maze_cols, maze_rows)
		var config: MazeConfig = load(MAZE_CONFIG_PATH)
		var maker := MazeMaker.new(config, MazeAnalyzer.new(config))
		return maker.make(maze_cols, maze_rows, chosen_seed, chosen)
	var start_pos := GridPos.new(start.x, start.y)
	var goal_pos := GridPos.new(goal.x, goal.y)
	return GridWorld.new(width, height, start_pos, goal_pos, walls)
