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
		elif _config.easy_goal_at_dead_end:
			world = _with_goal_at_dead_end_near_corner(world)
		var metrics := _analyzer.measure(world)
		var missing_decoy := 1 if wants_decoy and not metrics.has_decoy() else 0
		var rank := [missing_decoy, absi(metrics.score - difficulty)]
		if best == null or rank < best_rank:
			best = world
			best_rank = rank
	return best


## The easy goal (`ADR-0050`): the dead end nearest the far corner, counted in steps across
## and down, the start left out; ties go to the first in reading order. A dead end has no
## floor behind it, so the whole maze is before the flag. In a perfect maze the far corner
## is often a dead end itself, and then it stays the goal.
func _with_goal_at_dead_end_near_corner(world: GridWorld) -> GridWorld:
	var corner := Vector2i(world.width - 2, world.height - 2)
	var start := Vector2i(world.start.x, world.start.y)
	var best := Vector2i(world.goal.x, world.goal.y)
	var best_distance := -1
	for y in world.height:
		for x in world.width:
			var tile := Vector2i(x, y)
			if tile == start or not _is_dead_end(world, tile):
				continue
			var distance := absi(corner.x - x) + absi(corner.y - y)
			if best_distance < 0 or distance < best_distance:
				best = tile
				best_distance = distance
	return GridWorld.new(
		world.width, world.height, world.start, GridPos.new(best.x, best.y), world.get_walls()
	)


## A floor tile with exactly one open neighbour.
func _is_dead_end(world: GridWorld, tile: Vector2i) -> bool:
	if not world.is_walkable(tile):
		return false
	var open := 0
	for way in RuleRunner.WAY_ORDER:
		if world.is_walkable(tile + way):
			open += 1
	return open == 1


func _with_goal_farthest(world: GridWorld) -> GridWorld:
	var farthest := _paths.farthest_from(world, Vector2i(world.start.x, world.start.y))
	return GridWorld.new(
		world.width,
		world.height,
		world.start,
		GridPos.new(farthest.x, farthest.y),
		world.get_walls()
	)
