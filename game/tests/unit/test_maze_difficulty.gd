extends MazeTest
## The difficulty dial (block 4.8, `ADR-0036`): the growing tree, the path finder's new
## queries, the analyzer's measures on a hand-made maze, and the maze maker's choice.


func test_growing_tree_makes_perfect_mazes_at_every_branchiness() -> void:
	for chance in [0.0, 0.5, 1.0]:
		var world := _generate(7, 10, 6, chance)
		var floor_tiles := _floor_tiles(world)
		# A perfect maze of n cells opens n cells and n - 1 walls between them.
		assert_eq(floor_tiles.size(), 2 * 60 - 1, "tile count at chance %s" % chance)
		var reach := PathFinder.new().distances_from(world, Vector2i(1, 1))
		assert_eq(reach.size(), floor_tiles.size(), "every floor tile reachable at %s" % chance)


func test_growing_tree_is_deterministic_and_the_dial_changes_the_maze() -> void:
	assert_eq(_generate(9, 10, 6, 0.5).get_walls(), _generate(9, 10, 6, 0.5).get_walls())
	assert_ne(_generate(9, 10, 6, 0.5).get_walls(), _generate(9, 10, 6, 1.0).get_walls())


func test_distances_skip_blocked_tiles_and_farthest_is_the_far_end() -> void:
	var world := world_from(BRANCH_ROWS)
	var paths := PathFinder.new()
	var all := paths.distances_from(world, Vector2i(1, 1))
	assert_eq(all[Vector2i(7, 1)], 6)
	assert_eq(all[Vector2i(5, 3)], 6)
	var blocked := paths.distances_from(world, Vector2i(3, 2), {Vector2i(3, 1): true})
	assert_eq(blocked.keys(), [Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)])
	# (7, 1) and (5, 3) are both 6 away; (7, 1) is found first in breadth-first order.
	assert_eq(paths.farthest_from(world, Vector2i(1, 1)), Vector2i(7, 1))
	assert_eq(paths.shortest_steps(world, GridPos.new(1, 1), GridPos.new(5, 3)), 6)


func test_analyzer_measures_the_hand_made_maze() -> void:
	var config := _score_only_decisions()
	var metrics := MazeAnalyzer.new(config).measure(world_from(BRANCH_ROWS))
	assert_eq(metrics.route_length, 6)
	assert_eq(metrics.straight_distance, 6)
	assert_almost_eq(metrics.tortuosity(), 1.0, 0.0001)
	assert_eq(metrics.decisions, 1, "only (3, 1) offers a choice")
	assert_eq(metrics.deepest_branch, 4)
	assert_almost_eq(metrics.dead_end_share, 1.0 / 11.0, 0.0001, "(5, 3) of 11 floor tiles")
	assert_eq(metrics.decoy_depth, 0, "the default decoy needs a branch 12 deep")
	assert_eq(metrics.score, 50, "1 decision of a cap of 2")


func test_a_decoy_must_come_close_enough_to_the_goal() -> void:
	var config := _score_only_decisions()
	config.decoy_min_depth = 3
	# The branch's nearest tile, (5, 3), is 4 straight steps from the goal.
	config.decoy_radius = 3
	assert_eq(MazeAnalyzer.new(config).measure(world_from(BRANCH_ROWS)).decoy_depth, 0)
	config.decoy_radius = 4
	assert_eq(MazeAnalyzer.new(config).measure(world_from(BRANCH_ROWS)).decoy_depth, 4)


func test_a_decoy_must_leave_the_route_well_before_the_goal() -> void:
	var config := _score_only_decisions()
	config.decoy_min_depth = 3
	config.decoy_radius = 10
	# Deep enough (6) and close enough, but it leaves the route 2 steps before the goal.
	var late_branch: Array[String] = [
		"#########",
		"#S.....G#",
		"#####.###",
		"#.....###",
		"#########",
	]
	assert_eq(MazeAnalyzer.new(config).measure(world_from(late_branch)).decoy_depth, 0)
	config.decoy_min_depth = 2
	assert_eq(MazeAnalyzer.new(config).measure(world_from(late_branch)).decoy_depth, 6)


func test_a_start_with_two_ways_is_a_decision() -> void:
	var two_ways: Array[String] = ["#######", "#.S..G#", "#######"]
	var metrics := MazeAnalyzer.new(_score_only_decisions()).measure(world_from(two_ways))
	assert_eq(metrics.decisions, 1)


func test_maker_is_deterministic() -> void:
	var maker := _maker()
	var first := maker.make(15, 9, 77, 70)
	var second := maker.make(15, 9, 77, 70)
	assert_eq(first.get_walls(), second.get_walls())
	assert_true(first.goal.equals(second.goal))


func test_maker_moves_the_goal_only_from_its_threshold() -> void:
	var config: MazeConfig = load("res://src/config/maze.tres")
	var maker := _maker()
	var paths := PathFinder.new()
	var easy := maker.make(15, 9, 5, config.farthest_goal_from - 1)
	var nearest := _dead_end_nearest_far_corner(easy)
	assert_true(easy.goal.equals(GridPos.new(nearest.x, nearest.y)), "below it, near the corner")
	var hard := maker.make(15, 9, 5, config.farthest_goal_from)
	var farthest := paths.farthest_from(hard, Vector2i(1, 1))
	assert_true(hard.goal.equals(GridPos.new(farthest.x, farthest.y)), "from it, the farthest tile")


# The owner, 2026-12-20 (run a855cfaf): at difficulty 20 a whole branch lay behind the flag,
# reachable only through it. The flag is now always a dead end, so no floor lies behind it.
func test_no_floor_lies_behind_the_goal_at_any_difficulty() -> void:
	var maker := _maker()
	var found: Array[String] = []
	for difficulty in [0, 10, 20, 29, 30, 50, 80, 100]:
		for size in [Vector2i(10, 6), Vector2i(15, 9)]:
			for seed in range(1, 26):
				var world := maker.make(size.x, size.y, seed, difficulty)
				var goal := Vector2i(world.goal.x, world.goal.y)
				if _floor_behind_goal(world) > 0 or not _is_dead_end(world, goal):
					found.append("difficulty %d, %s, seed %d" % [difficulty, size, seed])
	assert_eq(found, [] as Array[String], "every goal a dead end, nothing behind it")


# Push review 2026-12-21: two dead ends equally near the far corner (29, 17) of a 15 x 9
# maze, (29, 9) and (23, 15), 8 steps each: the first in reading order wins.
func test_equally_near_dead_ends_go_to_the_first_in_reading_order() -> void:
	var tied := _maker().make(15, 9, 19, 0)
	assert_true(tied.goal.equals(GridPos.new(29, 9)), "not (23, 15)")


## Run a855cfaf's maze as version 1 made it (`e1_maze_1`, 10 x 6, seed 1455621676,
## difficulty 20), drawn when the owner showed it: "#" wall, "S" start, "G" the flag, "x"
## the 14 floor tiles behind the flag.
const RUN_A855CFAF := [
	"#####################",
	"#S#...........#.....#",
	"#.###.#######.#.###.#",
	"#.........#.#...#...#",
	"#########.#.#.#######",
	"#.........#...#.....#",
	"#.#############.###.#",
	"#...#.....#.....#...#",
	"###.#.###.#.#####.###",
	"#...#...#...#xxx#...#",
	"#.#####.#####x#x###.#",
	"#.......#xxxxx#xxxxG#",
	"#####################",
]


# With the setting off, easy mazes keep the old corner goal (`ADR-0050`): the very maze of
# run a855cfaf comes back. Off is also the default, so settings written before the setting
# existed still make version 1 mazes (push review 2026-12-21).
func test_the_old_corner_goal_comes_back_with_the_setting_off() -> void:
	assert_false(MazeConfig.new().easy_goal_at_dead_end, "off unless the settings turn it on")
	var config: MazeConfig = load("res://src/config/maze.tres").duplicate()
	config.easy_goal_at_dead_end = false
	var old := MazeMaker.new(config, MazeAnalyzer.new(config)).make(10, 6, 1455621676, 20)
	assert_eq(_drawn(old), RUN_A855CFAF, "the same walls, start, flag and dead space")
	assert_eq(_floor_behind_goal(old), 14)


## A maze drawn as RUN_A855CFAF is: "x" for floor behind the goal.
func _drawn(world: GridWorld) -> Array:
	var rows := []
	var behind := _tiles_behind_goal(world)
	for y in world.height:
		var row := ""
		for x in world.width:
			var tile := Vector2i(x, y)
			if world.is_wall(tile):
				row += "#"
			elif world.start.equals(GridPos.new(x, y)):
				row += "S"
			elif world.goal.equals(GridPos.new(x, y)):
				row += "G"
			elif behind.has(tile):
				row += "x"
			else:
				row += "."
		rows.append(row)
	return rows


## The test's own reading of the rule: the dead end nearest the far corner, the start left
## out, nearer by steps across and down; ties go to the first in reading order.
func _dead_end_nearest_far_corner(world: GridWorld) -> Vector2i:
	var corner := Vector2i(world.width - 2, world.height - 2)
	var best := Vector2i(-1, -1)
	var best_distance := -1
	for y in world.height:
		for x in world.width:
			var tile := Vector2i(x, y)
			if tile == Vector2i(world.start.x, world.start.y) or not _is_dead_end(world, tile):
				continue
			var distance := absi(corner.x - x) + absi(corner.y - y)
			if best_distance < 0 or distance < best_distance:
				best = tile
				best_distance = distance
	return best


func _is_dead_end(world: GridWorld, tile: Vector2i) -> bool:
	if not world.is_walkable(tile):
		return false
	var open := 0
	for way in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		if world.is_walkable(tile + way):
			open += 1
	return open == 1


## How many floor tiles can be reached from the start only by walking through the goal.
func _floor_behind_goal(world: GridWorld) -> int:
	return _tiles_behind_goal(world).size()


## The floor tiles reachable from the start only by walking through the goal, as keys.
func _tiles_behind_goal(world: GridWorld) -> Dictionary:
	var start := Vector2i(world.start.x, world.start.y)
	var goal := Vector2i(world.goal.x, world.goal.y)
	var seen := {start: true}
	var todo: Array[Vector2i] = [start]
	while not todo.is_empty():
		var tile: Vector2i = todo.pop_front()
		for way in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var next: Vector2i = tile + way
			if next != goal and world.is_walkable(next) and not seen.has(next):
				seen[next] = true
				todo.append(next)
	var behind := {}
	for y in world.height:
		for x in world.width:
			var tile := Vector2i(x, y)
			if world.is_walkable(tile) and tile != goal and not seen.has(tile):
				behind[tile] = true
	return behind


func test_maker_finds_decoys_when_wanted_and_harder_means_a_higher_score() -> void:
	var config: MazeConfig = load("res://src/config/maze.tres")
	var maker := _maker()
	var analyzer := MazeAnalyzer.new(config)
	var easy_total := 0
	var hard_total := 0
	for maze_seed in range(1, 6):
		easy_total += analyzer.measure(maker.make(21, 12, maze_seed, 10)).score
		var hard := analyzer.measure(maker.make(21, 12, maze_seed, 90))
		hard_total += hard.score
		assert_true(hard.has_decoy(), "seed %d at 90 has a decoy" % maze_seed)
	assert_gt(hard_total, easy_total + 5 * 30, "90 scores well above 10 on average")


func test_a_wanted_decoy_beats_a_nearer_score() -> void:
	# Branchy mazes (about half have a decoy), a decoy always wanted, and a score that does
	# not see decoys: only the decoy preference can make every pick have one.
	var config: MazeConfig = load("res://src/config/maze.tres").duplicate()
	config.newest_chance_easy = 0.0
	config.decoy_from = 0
	config.decoy_weight = 0.0
	var analyzer := MazeAnalyzer.new(config)
	var maker := MazeMaker.new(config, analyzer)
	for maze_seed in range(1, 6):
		assert_true(
			analyzer.measure(maker.make(15, 9, maze_seed, 0)).has_decoy(), "seed %d" % maze_seed
		)


func test_level_difficulty_and_its_override() -> void:
	var level := LevelData.new()
	level.maze_cols = 15
	level.maze_rows = 9
	level.difficulty = 70
	var expected := _maker().make(15, 9, 31, 70)
	assert_eq(level.create_world(31).get_walls(), expected.get_walls(), "the level's own")
	var lab := _maker().make(15, 9, 31, 20)
	assert_eq(level.create_world(31, 20).get_walls(), lab.get_walls(), "the override wins")
	var legacy := _generate(31, 15, 9, 1.0)
	assert_eq(level.create_world(31, LevelData.LEGACY).get_walls(), legacy.get_walls())


func _generate(maze_seed: int, cols: int, rows: int, chance: float) -> GridWorld:
	var rng := RandomNumberGenerator.new()
	rng.seed = maze_seed
	return MazeGenerator.new(rng).generate(cols, rows, chance)


func _maker() -> MazeMaker:
	var config: MazeConfig = load("res://src/config/maze.tres")
	return MazeMaker.new(config, MazeAnalyzer.new(config))


## A config whose score counts decisions only, at a cap of 2.
func _score_only_decisions() -> MazeConfig:
	var config := MazeConfig.new()
	config.decisions_cap = 2
	config.decisions_weight = 1.0
	config.tortuosity_weight = 0.0
	config.deepest_branch_weight = 0.0
	config.decoy_weight = 0.0
	config.dead_end_weight = 0.0
	return config


func _floor_tiles(world: GridWorld) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for y in world.height:
		for x in world.width:
			if world.is_walkable(Vector2i(x, y)):
				tiles.append(Vector2i(x, y))
	return tiles


# Push review, 2026-12-19: the maker keeps exactly the nearest score, the first of equals,
# and a wanted decoy before a nearer score; shown with scores the test chooses.
func test_maker_keeps_the_nearest_score_and_a_wanted_decoy_first() -> void:
	assert_eq(
		_winner([70, 51, 49], [false, false, false], 50, false), 1, "51 is nearest; 49 ties later"
	)
	assert_eq(
		_winner([50, 90, 30], [false, true, true], 50, true), 2, "a decoy first, then nearest"
	)
	assert_eq(
		_winner([80, 52, 60], [false, false, false], 50, true), 1, "no decoy anywhere: nearest"
	)
	assert_eq(_winner([50, 90, 30], [false, true, true], 50, false), 0, "decoys not wanted")


func test_config_problems_are_named_and_the_shipped_config_has_none() -> void:
	var shipped: MazeConfig = load("res://src/config/maze.tres")
	assert_eq(shipped.problems(), [] as Array[String])
	var broken := MazeConfig.new()
	broken.tortuosity_cap = 1.0
	broken.decisions_cap = 0
	broken.candidates = 0
	var problems := broken.problems()
	assert_has(problems, "tortuosity_cap must be above 1")
	assert_has(problems, "decisions_cap, deepest_branch_cap and decoy_cap must be above 0")
	assert_has(problems, "candidates must be at least 1")
	var weightless := MazeConfig.new()
	for field in [
		"tortuosity_weight",
		"decisions_weight",
		"deepest_branch_weight",
		"decoy_weight",
		"dead_end_weight"
	]:
		weightless.set(field, 0.0)
	assert_has(weightless.problems(), "at least one score weight must be above 0")


## Which candidate the maker keeps, by index, when the analyzer reports these scores.
func _winner(scores: Array, decoys: Array, difficulty: int, wants_decoy: bool) -> int:
	var config: MazeConfig = load("res://src/config/maze.tres").duplicate()
	config.candidates = scores.size()
	config.farthest_goal_from = MazeMaker.HARDEST + 1
	config.decoy_from = 0 if wants_decoy else MazeMaker.HARDEST + 1
	var analyzer := FakeAnalyzer.new(config, scores, decoys)
	var kept := MazeMaker.new(config, analyzer).make(10, 6, 3, difficulty)
	for index in analyzer.worlds.size():
		if is_same(analyzer.worlds[index], kept):
			return index
	return -1


## An analyzer that reports the scores and decoys it is given, in turn, and keeps the
## worlds it was shown.
class FakeAnalyzer:
	extends MazeAnalyzer
	var worlds: Array[GridWorld] = []
	var _scores: Array
	var _decoys: Array

	func _init(config: MazeConfig, scores: Array, decoys: Array):
		super(config)
		_scores = scores
		_decoys = decoys

	func measure(world: GridWorld) -> MazeMetrics:
		var index := worlds.size()
		worlds.append(world)
		var decoy_depth := 20 if _decoys[index] else 0
		return MazeMetrics.new(10, 5, 0, 0, decoy_depth, 0.0, _scores[index])
