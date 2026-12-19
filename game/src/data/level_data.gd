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
const LEGACY := MazeSpec.LEGACY
## `create_world`'s default: use the level's own difficulty.
const LEVEL_DIFFICULTY := -2
## `create_world`'s default: use the level's own size.
const LEVEL_SIZE := Vector2i.ZERO
const MAZE_CONFIG_PATH := "res://src/config/maze.tres"


func is_maze() -> bool:
	return maze_cols > 0 and maze_rows > 0


## True when each play should get a new random maze.
func wants_random_seed() -> bool:
	return is_maze() and maze_seed == 0


func get_size() -> Vector2i:
	return Vector2i(maze_cols, maze_rows)


## The spec of the maze this level makes, with the maze lab's changes.
##
## Args:
##     seed_override: The seed for a random maze; a level that fixes its seed keeps it.
##     difficulty_override: A difficulty instead of the level's; `LEVEL_DIFFICULTY` keeps
##         the level's, `LEGACY` the old maze.
##     size_override: Cells across and down instead of the level's; `LEVEL_SIZE` keeps them.
## Returns:
##     The `MazeSpec`, or null for a hand-made level.
func maze_spec(
	seed_override: int = 0,
	difficulty_override: int = LEVEL_DIFFICULTY,
	size_override: Vector2i = LEVEL_SIZE
) -> MazeSpec:
	if not is_maze():
		return null
	var size := get_size() if size_override == LEVEL_SIZE else size_override
	var chosen_seed := maze_seed if maze_seed != 0 else seed_override
	var chosen := difficulty if difficulty_override == LEVEL_DIFFICULTY else difficulty_override
	var config: MazeConfig = load(MAZE_CONFIG_PATH)
	return MazeSpec.new(size.x, size.y, chosen_seed, chosen, config.generator_version)


## Builds the level's world; the arguments are `maze_spec`'s.
func create_world(
	seed_override: int = 0,
	difficulty_override: int = LEVEL_DIFFICULTY,
	size_override: Vector2i = LEVEL_SIZE
) -> GridWorld:
	if is_maze():
		return world_for(maze_spec(seed_override, difficulty_override, size_override))
	var start_pos := GridPos.new(start.x, start.y)
	var goal_pos := GridPos.new(goal.x, goal.y)
	return GridWorld.new(width, height, start_pos, goal_pos, walls)


## Builds the maze a spec describes.
func world_for(spec: MazeSpec) -> GridWorld:
	if spec.is_legacy():
		var rng := RandomNumberGenerator.new()
		rng.seed = spec.maze_seed
		return MazeGenerator.new(rng).generate(spec.cols, spec.rows)
	var config: MazeConfig = load(MAZE_CONFIG_PATH)
	var maker := MazeMaker.new(config, MazeAnalyzer.new(config))
	return maker.make(spec.cols, spec.rows, spec.maze_seed, spec.difficulty)
