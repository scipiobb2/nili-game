extends GutTest
## Breadcrumbs (block 4.23, catalogue K1 and W8): every tile the hero stands on gets a
## crumb, the start included; "been here" holds on a tile visited before this arrival.


## A corridor: S . . G
func _corridor() -> GridWorld:
	return GridWorld.new(4, 1, GridPos.new(0, 0), GridPos.new(3, 0), [] as Array[Vector2i])


func _been_here() -> RuleBook:
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_BEEN_HERE, Rule.ACTION_CHALK_HERE))
	return book


func test_crumbs_count_arrivals_and_list_their_tiles_in_order():
	var crumbs := Crumbs.new()
	crumbs.drop(Vector2i(2, 0))
	crumbs.drop(Vector2i(0, 1))
	crumbs.drop(Vector2i(2, 0))
	assert_eq(crumbs.visits(Vector2i(2, 0)), 2)
	assert_eq(crumbs.visits(Vector2i(5, 5)), 0)
	assert_eq(crumbs.get_tiles(), [Vector2i(2, 0), Vector2i(0, 1)] as Array[Vector2i])
	crumbs.clear()
	assert_eq(crumbs.get_tiles(), [] as Array[Vector2i])


func test_every_tile_walked_gets_a_crumb_the_start_too_and_a_bump_none():
	var play := ManualPlay.new(_corridor(), MovementService.new())
	assert_eq(play.get_crumbs(), [Vector2i(0, 0)] as Array[Vector2i], "the start")
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.UP)
	assert_eq(play.get_crumbs(), [Vector2i(0, 0), Vector2i(1, 0)] as Array[Vector2i])
	play.reset()
	assert_eq(play.get_crumbs(), [Vector2i(0, 0)] as Array[Vector2i], "a restart clears them")


func test_been_here_holds_only_after_an_earlier_visit():
	var play := ManualPlay.new(_corridor(), MovementService.new())
	play.set_rules(_been_here())
	play.try_move(Vector2i.RIGHT)
	play.run_rules()
	assert_eq(play.get_chalk(), [] as Array[Vector2i], "first time on (1, 0): no")
	play.try_move(Vector2i.LEFT)
	play.run_rules()
	assert_eq(play.get_chalk(), [Vector2i(0, 0)] as Array[Vector2i], "back on the start: yes")


func test_a_rule_move_drops_a_crumb_too():
	var play := ManualPlay.new(_corridor(), MovementService.new())
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	play.run_rules()
	assert_has(play.get_crumbs(), Vector2i(2, 0), "the walker's tile")


func test_been_here_is_never_true_on_the_goal():
	var runner := RuleRunner.new()
	var crumbs := Crumbs.new()
	crumbs.drop(Vector2i(3, 0))
	crumbs.drop(Vector2i(3, 0))
	var rule := Rule.new(Rule.CONDITION_BEEN_HERE, Rule.ACTION_CHALK_HERE)
	assert_false(
		runner.holds(
			rule,
			Surroundings.new(_corridor(), Chalk.new(), GridPos.new(3, 0), Vector2i.LEFT, crumbs)
		)
	)
	assert_false(
		runner.holds(
			rule, Surroundings.new(_corridor(), Chalk.new(), GridPos.new(1, 0), Vector2i.LEFT)
		),
		"with no crumbs given, nowhere has been visited"
	)


# Push review, 2026-12-19: a bump on the start adds no visit, so "been here" stays no.
func test_a_bump_on_the_start_is_no_second_visit():
	var play := ManualPlay.new(_corridor(), MovementService.new())
	play.set_rules(_been_here())
	play.try_move(Vector2i.UP)
	play.run_rules()
	assert_eq(play.get_chalk(), [] as Array[Vector2i], "no chalk: one visit only")
