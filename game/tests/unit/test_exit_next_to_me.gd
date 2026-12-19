extends GutTest
## The exit next to me (block 4.24, catalogue W10 and D14): sense the exit on a tile next
## to the hero and step onto it, which "take it" cannot do at a crossroads.


##   # . #
##   S . G     the hero on (1, 1) has three ways on: up, right (the exit) and down
##   # . #
func _crossroads_by_the_exit() -> GridWorld:
	var walls: Array[Vector2i] = [Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 2)]
	return GridWorld.new(3, 3, GridPos.new(0, 1), GridPos.new(2, 1), walls)


func _book(specs: Array) -> RuleBook:
	var book := RuleBook.new()
	for spec in specs:
		book.add(Rule.new(spec[0], spec[1]))
	return book


func test_the_exit_card_sees_the_exit_next_to_the_hero_and_nowhere_else():
	var runner := RuleRunner.new()
	var world := _crossroads_by_the_exit()
	var rule := Rule.new(Rule.CONDITION_EXIT_NEXT_TO_ME, Rule.ACTION_STEP_TO_EXIT)
	assert_true(
		runner.holds(rule, Surroundings.new(world, Chalk.new(), GridPos.new(1, 1), Vector2i.LEFT))
	)
	assert_false(
		runner.holds(rule, Surroundings.new(world, Chalk.new(), GridPos.new(0, 1), Vector2i.ZERO))
	)
	assert_eq(runner.exit_way(world, Vector2i(1, 1)), Vector2i.RIGHT)
	assert_eq(runner.exit_way(world, Vector2i(0, 1)), Vector2i.ZERO)


func test_at_a_crossroads_take_it_waits_and_step_to_the_exit_wins():
	var play := ManualPlay.new(_crossroads_by_the_exit(), MovementService.new())
	play.try_move(Vector2i.RIGHT)
	play.set_rules(_book([[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY]]))
	play.run_rules()
	assert_false(play.is_at_goal(), "three ways on: the walker does nothing")
	(
		play
		. set_rules(
			_book(
				[
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
					[Rule.CONDITION_EXIT_NEXT_TO_ME, Rule.ACTION_STEP_TO_EXIT],
				]
			)
		)
	)
	play.run_rules()
	assert_true(play.is_at_goal(), "the exit card steps out")
