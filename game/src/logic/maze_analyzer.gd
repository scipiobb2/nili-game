extends RefCounted
class_name MazeAnalyzer
## Measures how hard a maze is to solve by eye (`design/maze-research.md`, metrics M1 to M5;
## `ADR-0036`). Pure: it reads a `GridWorld` and returns a `MazeMetrics`.
##
## The route is the best walk from start to goal. A false branch is everything reachable
## from a route tile through a side exit without stepping back onto the route; its depth is
## its longest walk, counting the first tile. A decoy is a deep false branch that leaves the
## route well before the goal and then comes close to it, so the eye says "almost there".

var _config: MazeConfig
var _paths: PathFinder


func _init(config: MazeConfig, paths: PathFinder = PathFinder.new()):
	assert(config != null, "MazeAnalyzer requires a MazeConfig")
	var problems := config.problems()
	for problem in problems:
		push_error("Maze config: %s" % problem)
	assert(problems.is_empty(), "MazeAnalyzer refuses maze settings with problems")
	_config = config
	_paths = paths


## Measures one maze.
##
## Args:
##     world: A maze whose goal can be reached from its start.
## Returns:
##     The `MazeMetrics`, with its score from the config's caps and weights.
func measure(world: GridWorld) -> MazeMetrics:
	var start := Vector2i(world.start.x, world.start.y)
	var goal := Vector2i(world.goal.x, world.goal.y)
	var to_goal := _paths.distances_from(world, goal)
	assert(to_goal.has(start), "MazeAnalyzer needs a goal reachable from the start")
	var route := _route(world, start, to_goal)
	var on_route := {}
	for tile in route:
		on_route[tile] = true

	var decisions := 0
	var deepest := 0
	var decoy := 0
	for index in route.size() - 1:
		var tile: Vector2i = route[index]
		var exits := _exits(world, tile)
		# At the start every way is a choice; further on, one way is where the walker came from.
		if exits.size() >= (2 if index == 0 else 3):
			decisions += 1
		var steps_to_goal := route.size() - 1 - index
		for exit in exits:
			if on_route.has(exit):
				continue
			var branch := _paths.distances_from(world, exit, on_route)
			var depth := 0
			var nearest := GridPos.UNREACHABLE_DISTANCE
			for branch_tile in branch:
				depth = maxi(depth, branch[branch_tile] + 1)
				nearest = mini(nearest, _straight(branch_tile, goal))
			deepest = maxi(deepest, depth)
			if (
				steps_to_goal >= _config.decoy_min_depth
				and depth >= _config.decoy_min_depth
				and nearest <= _config.decoy_radius
			):
				decoy = maxi(decoy, depth)

	var dead_end_share := _dead_end_share(world, start, goal)
	var metrics := MazeMetrics.new(
		route.size() - 1, _straight(start, goal), decisions, deepest, decoy, dead_end_share
	)
	return metrics.with_score(_score(metrics))


## The best route as tiles from start to goal, always stepping to a neighbour one move
## nearer the goal; neighbours are tried in `MazeGenerator.DIRECTIONS` order.
func _route(world: GridWorld, start: Vector2i, to_goal: Dictionary) -> Array[Vector2i]:
	var route: Array[Vector2i] = [start]
	var tile := start
	while to_goal[tile] > 0:
		for exit in _exits(world, tile):
			if to_goal.get(exit, -1) == to_goal[tile] - 1:
				tile = exit
				break
		route.append(tile)
	return route


func _exits(world: GridWorld, tile: Vector2i) -> Array[Vector2i]:
	var exits: Array[Vector2i] = []
	for direction in MazeGenerator.DIRECTIONS:
		if world.is_walkable(tile + direction):
			exits.append(tile + direction)
	return exits


func _dead_end_share(world: GridWorld, start: Vector2i, goal: Vector2i) -> float:
	var floor_tiles := 0
	var dead_ends := 0
	for y in world.height:
		for x in world.width:
			var tile := Vector2i(x, y)
			if not world.is_walkable(tile):
				continue
			floor_tiles += 1
			if tile != start and tile != goal and _exits(world, tile).size() == 1:
				dead_ends += 1
	return float(dead_ends) / floor_tiles if floor_tiles > 0 else 0.0


func _straight(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## The weighted share of each measure against its cap, as 0 to 100.
func _score(metrics: MazeMetrics) -> int:
	var parts := [
		[
			clampf((metrics.tortuosity() - 1.0) / (_config.tortuosity_cap - 1.0), 0.0, 1.0),
			_config.tortuosity_weight
		],
		[_share(metrics.decisions, _config.decisions_cap), _config.decisions_weight],
		[_share(metrics.deepest_branch, _config.deepest_branch_cap), _config.deepest_branch_weight],
		[_share(metrics.decoy_depth, _config.decoy_cap), _config.decoy_weight],
		[minf(metrics.dead_end_share / _config.dead_end_cap, 1.0), _config.dead_end_weight],
	]
	var total := 0.0
	var weights := 0.0
	for part in parts:
		total += part[0] * part[1]
		weights += part[1]
	return roundi(100.0 * total / weights) if weights > 0.0 else 0


func _share(value: int, cap: int) -> float:
	return minf(float(value) / cap, 1.0) if cap > 0 else 0.0
