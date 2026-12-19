extends RefCounted
class_name MazeMaker
## Makes a maze for a difficulty from 0 to 100 (`ADR-0036`). Deterministic: one seed and one
## difficulty always give the same maze (core-rule 9).
##
## The difficulty sets the recipe: how branchy the growing tree is, whether the goal moves
## to the tile farthest from the start, and whether a decoy is wanted. Then it makes
## `candidates` mazes, each from a seed drawn from the maze's seed, measures each, and keeps
## the one whose score is nearest the difficulty. A wanted decoy comes first: a maze without
## one is kept only when no candidate has one.

const EASIEST := 0
const HARDEST := 100

var _config: MazeConfig
var _analyzer: MazeAnalyzer
var _paths: PathFinder


func _init(config: MazeConfig, analyzer: MazeAnalyzer, paths: PathFinder = PathFinder.new()):
	assert(config != null and analyzer != null, "MazeMaker requires a config and an analyzer")
	assert(config.candidates >= 1, "MazeMaker needs at least one candidate")
	_config = config
	_analyzer = analyzer
	_paths = paths


## Makes the maze.
##
## Args:
##     cols: Cells across, at least 2.
##     rows: Cells down, at least 2.
##     maze_seed: The maze's seed.
##     difficulty: From `EASIEST` (0) to `HARDEST` (100).
## Returns:
##     The chosen `GridWorld`, start at (1, 1).
func make(cols: int, rows: int, maze_seed: int, difficulty: int) -> GridWorld:
	assert(difficulty >= EASIEST and difficulty <= HARDEST, "Difficulty runs from 0 to 100")
	var seeds := RandomNumberGenerator.new()
	seeds.seed = maze_seed
	var share := float(difficulty) / HARDEST
	var newest_chance := lerpf(_config.newest_chance_easy, _config.newest_chance_hard, share)
	var wants_decoy := difficulty >= _config.decoy_from

	var best: GridWorld = null
	var best_rank := []
	for candidate in _config.candidates:
		var rng := RandomNumberGenerator.new()
		rng.seed = seeds.randi()
		var world := MazeGenerator.new(rng).generate(cols, rows, newest_chance)
		if difficulty >= _config.farthest_goal_from:
			world = _with_goal_farthest(world)
		var metrics := _analyzer.measure(world)
		var missing_decoy := 1 if wants_decoy and not metrics.has_decoy() else 0
		var rank := [missing_decoy, absi(metrics.score - difficulty)]
		if best == null or rank < best_rank:
			best = world
			best_rank = rank
	return best


func _with_goal_farthest(world: GridWorld) -> GridWorld:
	var farthest := _paths.farthest_from(world, Vector2i(world.start.x, world.start.y))
	return GridWorld.new(
		world.width,
		world.height,
		world.start,
		GridPos.new(farthest.x, farthest.y),
		world.get_walls()
	)
