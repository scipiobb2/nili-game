extends GutTest
## Random choice at a crossroads (block 4.22, `ADR-0040`): the dice, "crossroads",
## "pick a way", the shared way order, and the same picks after a restart (core-rule 9).

## The first rolls of seed 7 on 2, 3 and 4 sides. `test_hero_library.py` holds the same
## numbers for the Python dice, so both sides are pinned to one sequence.
const ROLLS_OF_SEED_7 := [1, 1, 3]
## xorshift32's first output from its usual start word (Marsaglia, 2003), our seed 0.
const FIRST_STATE_OF_SEED_0 := 723471715


## A plus-shaped junction: the hero arrives at the centre from below, with three ways on.
##   # . #
##   . . .
##   # S #
##   # G #   (the goal below the start, so the walk never ends by chance)
func _junction() -> GridWorld:
	var walls: Array[Vector2i] = [
		Vector2i(0, 0),
		Vector2i(2, 0),
		Vector2i(0, 2),
		Vector2i(2, 2),
		Vector2i(0, 3),
		Vector2i(2, 3)
	]
	return GridWorld.new(3, 4, GridPos.new(1, 2), GridPos.new(1, 3), walls)


## A grid of corridors with junctions everywhere; the goal is walled in, so a random walk
## never ends by reaching it and keeps rolling.
##   . . . . .
##   . # . # .
##   . . . . .
##   . # . # #
##   . . S # G
func _crossings() -> GridWorld:
	var walls: Array[Vector2i] = [
		Vector2i(1, 1),
		Vector2i(3, 1),
		Vector2i(1, 3),
		Vector2i(3, 3),
		Vector2i(4, 3),
		Vector2i(3, 4),
	]
	return GridWorld.new(5, 5, GridPos.new(2, 4), GridPos.new(4, 4), walls)


func _book(specs: Array) -> RuleBook:
	var book := RuleBook.new()
	for spec in specs:
		book.add(Rule.new(spec[0], spec[1]))
	return book


func _picks(play: ManualPlay) -> Array:
	var picks := []
	for event in play.get_events():
		if event.kind == RunEvent.KIND_WAY_PICKED:
			picks.append(event.get_fields()["direction"])
	return picks


func test_the_dice_give_the_pinned_rolls():
	var dice := Dice.new(7)
	assert_eq([dice.roll(2), dice.roll(3), dice.roll(4)], ROLLS_OF_SEED_7)
	var zero := Dice.new(0)
	zero.roll(2)
	assert_eq(zero._state, FIRST_STATE_OF_SEED_0, "standard xorshift32")
	var a := Dice.new(12345)
	var b := Dice.new(12345)
	for roll in 20:
		assert_eq(a.roll(3), b.roll(3), "one seed, one sequence")


func test_the_ways_on_come_in_the_shared_order():
	var runner := RuleRunner.new()
	var world := _junction()
	# Standing on the centre (1, 1), having come up from (1, 2): back is down.
	var ways := runner.ways_on(world, Chalk.new(), Vector2i(1, 1), Vector2i.DOWN)
	assert_eq(ways, [Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT] as Array[Vector2i])
	assert_eq(RuleRunner.WAY_ORDER, MazeGenerator.DIRECTIONS, "the maze's order too")


func test_crossroads_holds_with_two_or_more_ways_on_and_never_on_the_goal():
	var runner := RuleRunner.new()
	var world := _junction()
	var rule := Rule.new(Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY)
	assert_true(
		runner.holds(rule, Surroundings.new(world, Chalk.new(), GridPos.new(1, 1), Vector2i.DOWN))
	)
	var chalk := Chalk.new()
	chalk.mark(Vector2i(1, 0))
	chalk.mark(Vector2i(2, 1))
	assert_false(
		runner.holds(rule, Surroundings.new(world, chalk, GridPos.new(1, 1), Vector2i.DOWN)),
		"with two ways chalked, one way on is left: no crossroads"
	)
	assert_false(
		runner.holds(rule, Surroundings.new(world, Chalk.new(), GridPos.new(1, 3), Vector2i.UP)),
		"never on the goal"
	)


func test_pick_a_way_rolls_among_two_or_more_and_keeps_the_roll():
	var play := ManualPlay.new(_junction(), MovementService.new())
	play.set_random_seed(7)
	play.try_move(Vector2i.UP)
	play.set_rules(_book([[Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY]]))
	play.run_rules()
	var picked: Array = []
	for event in play.get_events():
		if event.kind == RunEvent.KIND_WAY_PICKED:
			picked.append(event.get_fields())
	assert_eq(picked.size(), 1, "one roll")
	var expected := Dice.new(7).roll(3)
	assert_eq(picked[0]["ways"], ["up", "right", "left"])
	assert_eq(picked[0]["roll"], expected)
	assert_eq(picked[0]["rule"], 1)
	var way: Vector2i = [Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT][expected]
	var at := play.get_current_position()
	assert_eq(Vector2i(at.x, at.y), Vector2i(1, 1) + way, "the hero went the picked way")


func test_pick_a_way_with_one_way_on_takes_it_without_a_roll():
	var play := ManualPlay.new(_junction(), MovementService.new())
	play.set_random_seed(7)
	play.set_rules(_book([[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_PICK_A_WAY]]))
	# On the start, the way back is not set: ways on are up and down (the goal).
	play.try_move(Vector2i.UP)
	play.try_move(Vector2i.DOWN)
	# Back on the start from above: one way on, down to the goal.
	play.run_rules()
	assert_eq(_picks(play), [], "no roll for one way")
	assert_true(play.is_at_goal(), "it took the one way")


func test_play_again_makes_the_same_picks_and_another_seed_others():
	var rules := _book(
		[
			[Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
		]
	)
	rules.set_repeat(20)
	var play := ManualPlay.new(_crossings(), MovementService.new())
	play.set_random_seed(7)
	play.set_rules(rules)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	var first := _picks(play)
	assert_gt(first.size(), 1, "several rolls")
	play.reset()
	var before := play.get_events().size()
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	var again := []
	for event in play.get_events().slice(before):
		if event.kind == RunEvent.KIND_WAY_PICKED:
			again.append(event.get_fields()["direction"])
	assert_eq(again, first, "a restart rolls the same")
	var other := ManualPlay.new(_crossings(), MovementService.new())
	other.set_random_seed(8)
	other.set_rules(rules)
	other.run_rules()
	while other.has_passes_left():
		other.run_next_pass()
	assert_ne(_picks(other), first, "another seed rolls otherwise")


# Push review, 2026-12-19: seed 0 on a corridor then crossroads makes exactly these picks.
# A roll taken where only one way is on, or another start word for seed 0, changes them.
##   S . . # .
##   # . # . .
##   # . . . G
func test_seed_0_rolls_only_at_crossroads_and_makes_the_pinned_picks():
	var walls: Array[Vector2i] = [Vector2i(3, 0), Vector2i(0, 1), Vector2i(2, 1), Vector2i(0, 2)]
	var world := GridWorld.new(5, 3, GridPos.new(0, 0), GridPos.new(4, 2), walls)
	var book := _book(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_PICK_A_WAY],
			[Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY],
		]
	)
	book.set_until_stuck(true)
	var play := ManualPlay.new(world, MovementService.new())
	play.set_random_seed(0)
	play.set_round_limit(30)
	play.set_rules(book)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	assert_eq(_picks(play), ["down", "up", "up"])
