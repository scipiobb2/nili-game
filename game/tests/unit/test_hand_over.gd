extends GutTest
## Experiment E1's core (block 4.1a): maze generation, shortest routes, the bear's route
## and the hand-over score.


func _maze(seed_value: int, cols: int = 8, rows: int = 6) -> GridWorld:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return MazeGenerator.new(rng).generate(cols, rows)


func _layout(world: GridWorld) -> String:
	var rows := []
	for y in world.height:
		var row := ""
		for x in world.width:
			row += "#" if world.is_wall(Vector2i(x, y)) else "."
		rows.append(row)
	return "\n".join(rows)


func _open_tiles(world: GridWorld) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for y in world.height:
		for x in world.width:
			if world.is_walkable(Vector2i(x, y)):
				tiles.append(Vector2i(x, y))
	return tiles


func test_the_same_seed_gives_the_same_maze():
	assert_eq(_layout(_maze(7)), _layout(_maze(7)), "deterministic (core-rule 9)")
	assert_ne(_layout(_maze(7)), _layout(_maze(8)), "a different seed, a different maze")


func test_size_start_goal_and_border():
	var world := _maze(3, 10, 7)
	assert_eq(world.width, 21)
	assert_eq(world.height, 15)
	assert_true(world.start.equals(GridPos.new(1, 1)))
	assert_true(world.goal.equals(GridPos.new(19, 13)))
	for x in world.width:
		assert_true(
			world.is_wall(Vector2i(x, 0)) and world.is_wall(Vector2i(x, world.height - 1)),
			"top and bottom are walls"
		)
	for y in world.height:
		assert_true(
			world.is_wall(Vector2i(0, y)) and world.is_wall(Vector2i(world.width - 1, y)),
			"sides are walls"
		)


func test_every_maze_is_perfect_across_many_seeds():
	# Perfect: every open tile is reachable, and there are no loops. A tree over C cells
	# has C - 1 openings between them, so open tiles = C + (C - 1).
	var finder := PathFinder.new()
	for seed_value in range(1, 41):
		var world := _maze(seed_value, 6, 5)
		var open := _open_tiles(world)
		assert_eq(open.size(), 30 + 29, "seed %d: a tree, no loops" % seed_value)
		for tile in open:
			var steps := finder.shortest_steps(world, world.start, GridPos.new(tile.x, tile.y))
			if steps == PathFinder.UNREACHABLE:
				fail_test("seed %d: %s is unreachable" % [seed_value, tile])
				return


func test_shortest_steps_on_a_known_grid():
	# . . .
	# # # .
	# . . .
	var world := GridWorld.new(
		3, 3, GridPos.new(0, 0), GridPos.new(0, 2), [Vector2i(0, 1), Vector2i(1, 1)]
	)
	var finder := PathFinder.new()
	assert_eq(finder.shortest_steps(world, world.start, world.goal), 6)
	assert_eq(finder.shortest_steps(world, world.start, world.start), 0)
	var walled := GridWorld.new(3, 1, GridPos.new(0, 0), GridPos.new(2, 0), [Vector2i(1, 0)])
	assert_eq(finder.shortest_steps(walled, walled.start, walled.goal), PathFinder.UNREACHABLE)


func test_route_counts_steps_not_bumps_and_keeps_the_latest_run():
	# . . .
	# . # .
	var world := GridWorld.new(3, 2, GridPos.new(0, 0), GridPos.new(2, 1), [Vector2i(1, 1)])
	var play := ManualPlay.new(world, MovementService.new())
	play.try_move(Vector2i.DOWN)
	play.try_move(Vector2i.RIGHT)  # bump
	play.try_move(Vector2i.UP)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	var route := Route.from_events(play.get_events())
	assert_eq(route.press_count(), 6, "every attempt is a press")
	assert_eq(route.action_count(), 6, "the bear repeats every action, the bump too")
	assert_eq(route.bump_count(), 1)
	var actions := route.get_actions()
	assert_false(actions[1].moved, "the second action is the bump")
	assert_eq(actions[1].direction, Vector2i.RIGHT)
	assert_true(actions[1].to.equals(GridPos.new(0, 1)), "a bump stays put")
	assert_true(route.get_start().equals(GridPos.new(0, 0)), "starts at the start")
	assert_true(actions[5].to.equals(GridPos.new(2, 1)), "ends at the goal")

	play.reset()
	play.try_move(Vector2i.RIGHT)
	var after_reset := Route.from_events(play.get_events())
	assert_eq(after_reset.action_count(), 1, "only the latest run")
	assert_eq(after_reset.press_count(), 1)


func test_stars_follow_the_bears_steps():
	var world := GridWorld.new(4, 1, GridPos.new(0, 0), GridPos.new(3, 0), [])
	var direct := ManualPlay.new(world, MovementService.new())
	for _i in 3:
		direct.try_move(Vector2i.RIGHT)
	var best := HandOverScore.score(Route.from_events(direct.get_events()), 3, 1.5)
	assert_eq(
		[best.presses, best.bear_actions, best.bumps, best.best_steps, best.stars], [3, 3, 0, 3, 3]
	)

	var wobbly := ManualPlay.new(world, MovementService.new())
	for direction in [
		Vector2i.RIGHT, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT
	]:
		wobbly.try_move(direction)
	var two := HandOverScore.score(Route.from_events(wobbly.get_events()), 3, 1.5)
	assert_eq([two.bear_actions, two.stars], [5, 1], "5 actions is over 1.5 x 3")
	var lenient := HandOverScore.score(Route.from_events(wobbly.get_events()), 3, 2.0)
	assert_eq(lenient.stars, 2, "within 2 x 3")


func test_the_default_scoring_config_loads():
	var config: ScoringConfig = load("res://src/config/scoring.tres")
	assert_eq(config.two_star_ratio, 1.5)


func test_exactly_the_two_star_limit_still_earns_two_stars():
	var world := GridWorld.new(5, 1, GridPos.new(0, 0), GridPos.new(4, 0), [])
	var play := ManualPlay.new(world, MovementService.new())
	for direction in [
		Vector2i.RIGHT,
		Vector2i.LEFT,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.RIGHT
	]:
		play.try_move(direction)
	var score := HandOverScore.score(Route.from_events(play.get_events()), 4, 1.5)
	assert_eq([score.bear_actions, score.stars], [6, 2], "6 = 1.5 x 4, on the limit")


func test_bumps_count_against_the_bear():
	var world := GridWorld.new(4, 1, GridPos.new(0, 0), GridPos.new(3, 0), [])
	var play := ManualPlay.new(world, MovementService.new())
	for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.RIGHT]:
		play.try_move(direction)
	var score := HandOverScore.score(Route.from_events(play.get_events()), 3, 1.5)
	assert_eq([score.presses, score.bear_actions, score.bumps, score.bear_cost], [5, 5, 2, 7])
	assert_eq(score.stars, 1, "7 is over 1.5 x 3")
	var cheap := HandOverScore.score(Route.from_events(play.get_events()), 3, 1.5, 1)
	assert_eq(cheap.bear_cost, 5, "bump_cost 1: a bump costs one move")


func test_one_bump_on_a_best_route_costs_a_star():
	var world := GridWorld.new(3, 1, GridPos.new(0, 0), GridPos.new(2, 0), [])
	var play := ManualPlay.new(world, MovementService.new())
	for direction in [Vector2i.RIGHT, Vector2i.UP, Vector2i.RIGHT]:
		play.try_move(direction)
	var score := HandOverScore.score(Route.from_events(play.get_events()), 2, 1.5, 2)
	assert_eq([score.bear_cost, score.stars], [4, 1], "2 moves + 1 bump x 2 = 4, over 1.5 x 2")
	var lenient := HandOverScore.score(Route.from_events(play.get_events()), 2, 2.0, 2)
	assert_eq(lenient.stars, 2, "4 is within 2 x 2")


func test_a_random_maze_level_builds_from_the_seed_it_is_given():
	var level := LevelData.new()
	level.maze_cols = 6
	level.maze_rows = 4
	assert_true(level.wants_random_seed(), "seed 0 means random")
	assert_eq(
		_layout(level.create_world(99)), _layout(level.create_world(99)), "same seed, same maze"
	)
	assert_ne(
		_layout(level.create_world(99)), _layout(level.create_world(100)), "new seed, new maze"
	)
	level.maze_seed = 5
	assert_false(level.wants_random_seed())
	assert_eq(_layout(level.create_world(99)), _layout(_maze(5, 6, 4)), "a fixed seed wins")


## . . .
## . # .
func _detour_route() -> Route:
	var world := GridWorld.new(3, 2, GridPos.new(0, 0), GridPos.new(2, 1), [Vector2i(1, 1)])
	var play := ManualPlay.new(world, MovementService.new())
	for direction in [
		Vector2i.DOWN, Vector2i.UP, Vector2i.UP, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN
	]:
		play.try_move(direction)
	return Route.from_events(play.get_events())


func test_a_detour_or_a_bump_can_be_cut_and_the_route_still_fits():
	var route := _detour_route()
	assert_true(route.can_cut(0, 1), "down then up: back where it started")
	assert_true(route.can_cut(2, 2), "a bump alone")
	assert_false(route.can_cut(0, 0), "down alone ends elsewhere")
	assert_false(route.can_cut(3, 4), "two steps right end elsewhere")
	assert_false(route.can_cut(4, 3), "first after last")
	var clean := route.cut(0, 2)
	assert_eq(clean.action_count(), 3, "the detour and the bump are gone")
	assert_eq(clean.press_count(), 3)
	var tiles := clean.get_path_tiles()
	assert_true(tiles[-1].equals(GridPos.new(2, 1)), "still ends at the goal")
	assert_eq(tiles.size(), 4)
	assert_eq(route.action_count(), 6, "the original is untouched")
	assert_null(route.cut(0, 0), "an invalid cut gives nothing")


func test_cleaning_raises_the_stars_but_each_cut_costs():
	# Block 4.1o (`ADR-0033`): one Cut costs `cut_cost`, so a cleaned route earns at most 2.
	var route := _detour_route()
	var messy := HandOverScore.score(route, 3, 1.5, 2)
	var clean := HandOverScore.score(route.cut(0, 2), 3, 1.5, 2, -1, 1, 1)
	assert_eq([messy.bear_cost, messy.stars], [7, 1])
	assert_eq([clean.bear_cost, clean.cuts, clean.stars], [4, 1, 2], "3 steps + 1 Cut")
	var twice := HandOverScore.score(route.cut(0, 2), 3, 1.5, 2, -1, 2, 1)
	assert_eq([twice.bear_cost, twice.stars], [5, 1], "the same stretch in two Cuts costs more")
	var free := HandOverScore.score(route.cut(0, 2), 3, 1.5, 2)
	assert_eq([free.bear_cost, free.stars], [3, 3], "no Cuts counted: the clean walk")


func test_cleaning_does_not_change_the_presses_scored():
	var route := _detour_route()
	var clean := HandOverScore.score(route.cut(0, 2), 3, 1.5, 2, route.press_count())
	assert_eq(clean.presses, 6, "the real presses, not the cleaned route's")
