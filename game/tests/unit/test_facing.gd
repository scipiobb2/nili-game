extends GutTest
## Facing and turns (block 4.25, `ADR-0042`; catalogue B1, W5, W6, D4, D5, X1): the start
## facing, the walls ahead, left and right, a step that can bump, quarter turns, and what
## counts as progress.


##   S . .
##   # . #      the hero starts on (0, 0); up is outside, so it faces right
##   # . G
func _world() -> GridWorld:
	var walls: Array[Vector2i] = [Vector2i(0, 1), Vector2i(2, 1), Vector2i(0, 2)]
	return GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(2, 2), walls)


func _book(specs: Array) -> RuleBook:
	var book := RuleBook.new()
	for spec in specs:
		book.add(Rule.new(spec[0], spec[1]))
	return book


func _kinds(play: ManualPlay) -> Array:
	var kinds := []
	for event in play.get_events():
		kinds.append(event.kind)
	return kinds


func test_left_and_right_of_each_way():
	assert_eq(RuleRunner.left_of(Vector2i.UP), Vector2i.LEFT)
	assert_eq(RuleRunner.right_of(Vector2i.UP), Vector2i.RIGHT)
	assert_eq(RuleRunner.left_of(Vector2i.RIGHT), Vector2i.UP)
	assert_eq(RuleRunner.right_of(Vector2i.DOWN), Vector2i.LEFT)
	for way in RuleRunner.WAY_ORDER:
		assert_eq(RuleRunner.left_of(RuleRunner.right_of(way)), way, "left undoes right")


func test_the_walls_ahead_left_and_right_follow_the_facing_and_chalk_counts():
	var runner := RuleRunner.new()
	var world := _world()
	var ahead := Rule.new(Rule.CONDITION_WALL_AHEAD, Rule.ACTION_STEP)
	var left := Rule.new(Rule.CONDITION_WALL_LEFT, Rule.ACTION_STEP)
	var right := Rule.new(Rule.CONDITION_WALL_RIGHT, Rule.ACTION_STEP)
	var here := Surroundings.new(
		world, Chalk.new(), GridPos.new(1, 0), Vector2i.LEFT, null, Vector2i.RIGHT
	)
	assert_false(runner.holds(ahead, here), "facing right from (1, 0): (2, 0) is open")
	assert_true(runner.holds(left, here), "its left is up: outside the maze")
	assert_false(runner.holds(right, here), "its right is down: (1, 1) is open")
	var chalk := Chalk.new()
	chalk.mark(Vector2i(2, 0))
	here = Surroundings.new(world, chalk, GridPos.new(1, 0), Vector2i.LEFT, null, Vector2i.RIGHT)
	assert_true(runner.holds(ahead, here), "chalk ahead counts as a wall")


func test_step_moves_the_way_the_hero_faces_or_bumps_and_faces_the_wall():
	var play := ManualPlay.new(_world(), MovementService.new())
	play.set_rules(_book([[Rule.CONDITION_WALL_LEFT, Rule.ACTION_STEP]]))
	play.run_rules()
	var at := play.get_current_position()
	assert_eq(Vector2i(at.x, at.y), Vector2i(1, 0), "a step to the right")
	play.try_move(Vector2i.DOWN)
	play.try_move(Vector2i.LEFT)
	assert_eq(play.get_facing(), Vector2i.LEFT, "a bump turns the hero to the wall")
	play.set_rules(_book([[Rule.CONDITION_WALL_AHEAD, Rule.ACTION_STEP]]))
	play.run_rules()
	at = play.get_current_position()
	assert_eq(Vector2i(at.x, at.y), Vector2i(1, 1), "a step into the wall is a bump")


func test_turns_change_the_facing_and_are_kept_as_events():
	var play := ManualPlay.new(_world(), MovementService.new())
	play.set_rules(_book([[Rule.CONDITION_WALL_LEFT, Rule.ACTION_TURN_RIGHT]]))
	play.run_rules()
	assert_eq(play.get_facing(), Vector2i.DOWN, "right of right is down")
	assert_has(_kinds(play), RunEvent.KIND_TURNED)
	var turned: Dictionary = {}
	for event in play.get_events():
		if event.kind == RunEvent.KIND_TURNED:
			turned = event.get_fields()
	assert_eq(turned, {"rule": 1, "side": "right", "facing": "down"})


func test_a_turn_is_progress_and_a_bump_is_not():
	# Walled in on all four sides, "wall ahead: turn left" turns for ever: only the round
	# limit stops it, since every turn is progress.
	var walls: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(2, 1), Vector2i(1, 2)]
	var box := GridWorld.new(3, 3, GridPos.new(1, 1), GridPos.new(0, 0), walls)
	var play := ManualPlay.new(box, MovementService.new())
	var turning := _book([[Rule.CONDITION_WALL_AHEAD, Rule.ACTION_TURN_LEFT]])
	turning.set_until_stuck(true)
	play.set_rules(turning)
	play.set_round_limit(6)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	assert_has(_kinds(play), RunEvent.KIND_LOOP_LIMIT_REACHED, "turns kept it going")
	# Stepping into a wall again and again changes nothing: stuck after one round.
	var bumping := ManualPlay.new(_world(), MovementService.new())
	bumping.try_move(Vector2i.UP)
	var stepping := _book([[Rule.CONDITION_WALL_AHEAD, Rule.ACTION_STEP]])
	stepping.set_until_stuck(true)
	bumping.set_rules(stepping)
	bumping.set_round_limit(6)
	bumping.run_rules()
	while bumping.has_passes_left():
		bumping.run_next_pass()
	assert_does_not_have(_kinds(bumping), RunEvent.KIND_LOOP_LIMIT_REACHED, "bumps stop it")
	assert_true(bumping.is_stuck())
