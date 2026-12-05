extends GutTest
## The rules engine: facing, one pass per Go (`ADR-0013`), every rule as a plain `if` in
## order (`ADR-0014`), each check recorded (`ADR-0015`), chalk, and the rule panel.


## A corridor with a corner and a junction:
##   S . . #
##   # # . #
##   . . . .
##   # # G #
func _world() -> GridWorld:
	var walls: Array[Vector2i] = [
		Vector2i(3, 0),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Vector2i(3, 1),
		Vector2i(0, 3),
		Vector2i(1, 3),
		Vector2i(3, 3),
	]
	return GridWorld.new(4, 4, GridPos.new(0, 0), GridPos.new(2, 3), walls)


func _play(with_walker: bool) -> ManualPlay:
	var play := ManualPlay.new(_world(), MovementService.new())
	if with_walker:
		play.set_rules(_walker())
	return play


## E2's corridor walker alone: "one way on: take it".
func _walker() -> RuleBook:
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	return book


func _decide(world: GridWorld, position: GridPos, facing: Vector2i) -> Vector2i:
	var runner := RuleRunner.new()
	var rule := _walker().get_rules()[0]
	if not runner.holds(rule, world, Chalk.new(), position, facing):
		return Vector2i.ZERO
	return runner.move_for(rule, world, Chalk.new(), position, facing)


## A rule book from (condition, action) pairs, all switched on.
func _book(pairs: Array) -> RuleBook:
	var book := RuleBook.new()
	for pair in pairs:
		book.add(Rule.new(pair[0], pair[1]))
	return book


func _kinds(events: Array[RunEvent]) -> Array:
	var kinds := []
	for event in events:
		kinds.append(event.kind)
	return kinds


func test_facing_follows_every_attempt_even_a_bump():
	var play := _play(false)
	assert_eq(play.get_facing(), Vector2i.ZERO, "no facing before the first move")
	play.try_move(Vector2i.DOWN)
	assert_eq(play.get_facing(), Vector2i.DOWN, "a bump still turns the hero")
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.get_facing(), Vector2i.RIGHT)
	play.reset()
	assert_eq(play.get_facing(), Vector2i.ZERO, "reset clears it")


func test_a_hand_move_runs_no_rules():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	assert_true(play.get_current_position().equals(GridPos.new(1, 0)), "one tile, no more")
	assert_eq(Route.from_events(play.get_events()).automatic_count(), 0)
	assert_false(_kinds(play.get_events()).has(RunEvent.KIND_RULE_CHECKED), "nothing checked")


func test_one_go_is_one_pass():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.run_rules(), 1, "Go 1: one tile along the corridor")
	assert_true(play.get_current_position().equals(GridPos.new(2, 0)))
	assert_eq(play.run_rules(), 1, "Go 2: round the corner")
	assert_eq(play.run_rules(), 1, "Go 3: down to the junction")
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)))
	assert_eq(play.run_rules(), 0, "Go 4: three ways on, the walker does nothing")


func test_every_rule_runs_as_a_plain_if():
	var play := ManualPlay.new(_world(), MovementService.new())
	(
		play
		. set_rules(
			_book(
				[
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				]
			)
		)
	)
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.run_rules(), 2, "the second rule acts too, where the first left the hero")
	assert_true(play.get_current_position().equals(GridPos.new(2, 1)), "along, then round")


func test_each_enabled_rule_is_checked_in_order_and_recorded():
	var play := ManualPlay.new(_world(), MovementService.new())
	var book := _book(
		[
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
			[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
		]
	)
	book.get_rules()[1].enabled = false
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	play.take_new_events()
	play.run_rules()
	var checks := []
	for event in play.take_new_events():
		if event.kind == RunEvent.KIND_RULE_CHECKED:
			var fields := event.get_fields()
			checks.append([fields["rule"], fields["held"]])
	assert_eq(checks, [[1, false], [3, true]], "rule 2 is off; numbers are the player's, from 1")


func test_the_reflex_stops_at_a_junction_dead_end_or_goal():
	var world := _world()
	assert_eq(_decide(world, GridPos.new(2, 2), Vector2i.DOWN), Vector2i.ZERO, "junction")
	assert_eq(_decide(world, GridPos.new(0, 2), Vector2i.LEFT), Vector2i.ZERO, "dead end")
	assert_eq(_decide(world, GridPos.new(2, 3), Vector2i.DOWN), Vector2i.ZERO, "goal")
	assert_eq(_decide(world, GridPos.new(1, 0), Vector2i.RIGHT), Vector2i.RIGHT, "corridor")
	assert_eq(_decide(world, GridPos.new(2, 0), Vector2i.RIGHT), Vector2i.DOWN, "corner")


func test_reaching_the_goal_ends_the_pass_and_is_recorded():
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	(
		play
		. set_rules(
			_book(
				[
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				]
			)
		)
	)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT]:
		play.try_move(direction)
	play.take_new_events()
	assert_eq(play.run_rules(), 1, "rule 1 walks onto the goal")
	assert_true(play.is_at_goal())
	var kinds := _kinds(play.take_new_events())
	assert_eq(
		kinds,
		[RunEvent.KIND_RULE_CHECKED, RunEvent.KIND_MOVE, RunEvent.KIND_GOAL_REACHED],
		"rule 2 is never checked: the run is over"
	)
	assert_eq(play.run_rules(), 0, "no rule runs on the goal")
	assert_eq(play.take_new_events().size(), 0, "nothing is checked there")


func test_without_rules_go_does_nothing():
	var play := _play(false)
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.run_rules(), 0)
	assert_true(play.get_current_position().equals(GridPos.new(1, 0)))
	assert_eq(Route.from_events(play.get_events()).automatic_count(), 0)


func test_a_ring_cannot_loop_one_go_is_one_move():
	# A 3x3 ring round a wall: every tile has one way on, forever.
	var ring := GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(9, 9), [Vector2i(1, 1)])
	var play := ManualPlay.new(ring, MovementService.new())
	play.set_rules(_walker())
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.run_rules(), 1, "nothing repeats unless she builds a repeat")


func test_the_bear_pays_for_rule_moves_but_presses_do_not():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	for go in 3:
		play.run_rules()
	play.try_move(Vector2i.DOWN)
	assert_true(play.is_at_goal())
	var score := HandOverScore.score(Route.from_events(play.get_events()), 5, 1.5, 2)
	assert_eq([score.presses, score.bear_cost], [2, 5], "2 presses, 5 moves for the bear")


## A dead branch two tiles long, above a junction on the way to the goal:
##   # # D # #
##   # # T # #
##   S . J . G
func _branch_world() -> GridWorld:
	var walls: Array[Vector2i] = []
	for y in 3:
		for x in 5:
			if y < 2 and x != 2:
				walls.append(Vector2i(x, y))
	return GridWorld.new(5, 3, GridPos.new(0, 2), GridPos.new(4, 2), walls)


## The hero walks by hand into the branch: it stands on T facing up.
func _into_the_branch(book: RuleBook) -> ManualPlay:
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	play.set_rules(book)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP]:
		play.try_move(direction)
	return play


## The E3 starter rules, all on, in their order: chalk it, take it, turn back.
func _starter_on() -> RuleBook:
	var book := RuleBook.starter()
	for rule in book.get_rules():
		rule.enabled = true
	return book


func test_the_e3_starter_order_no_longer_seals_a_branch():
	# ADR-0014's hand trace: the hero enters the dead end and turns back in one pass,
	# after the chalk rule was read, so nothing is ever chalked.
	var play := _into_the_branch(_starter_on())
	play.run_rules()
	assert_true(play.get_current_position().equals(GridPos.new(2, 1)), "in and back out to T")
	assert_eq(play.get_chalk(), [], "the dead end was left unchalked")
	play.run_rules()
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "out to the junction")
	assert_eq(play.get_chalk(), [], "still nothing chalked")


func test_a_chalk_rule_after_the_walker_seals_the_branch():
	var play := _into_the_branch(
		_book(
			[
				[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
				[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
				[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
			]
		)
	)
	play.run_rules()
	assert_eq(play.get_chalk(), [Vector2i(2, 0)], "Go 1: in, chalk the dead end, back to T")
	play.run_rules()
	assert_eq(play.get_chalk(), [Vector2i(2, 0), Vector2i(2, 1)], "Go 2: chalk T, out")
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "stops at the junction")
	var chalk_events := 0
	for event in play.get_events():
		if event.kind == RunEvent.KIND_CHALK_MARKED:
			chalk_events += 1
	assert_eq(chalk_events, 2, "each mark is an event")


func test_the_walker_treats_chalk_as_a_wall():
	var world := _branch_world()
	var chalk := Chalk.new()
	chalk.mark(Vector2i(2, 1))
	var ways := RuleRunner.new().ways_on(world, chalk, Vector2i(2, 2), Vector2i.RIGHT)
	assert_eq(ways, [Vector2i.RIGHT], "up is chalked, left is back")


func test_reset_wipes_the_chalk():
	var play := _into_the_branch(
		_book(
			[
				[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
			]
		)
	)
	play.run_rules()
	assert_eq(play.get_chalk(), [Vector2i(2, 0)])
	play.reset()
	assert_eq(play.get_chalk(), [])


func test_the_rule_book_reads_as_python_and_reorders():
	var book := RuleBook.starter()
	assert_false(book.has_enabled_rules(), "a new game plays by hand")
	book.get_rules()[1].enabled = true
	assert_eq(
		book.to_python(),
		"# Go runs these once, top to bottom.\nif hero.only_one_way_on():\n    hero.take_that_way()"
	)
	book.get_rules()[2].enabled = true
	book.move(2, -1)
	assert_eq(book.get_rules()[1].condition, Rule.CONDITION_DEAD_END, "moved up one")
	book.move(0, -1)
	assert_eq(
		book.get_rules()[0].condition, Rule.CONDITION_LEADS_NOWHERE, "nothing moves past the top"
	)
	book.remove_at(0)
	assert_eq(book.size(), 2)


func test_the_rule_panel_edits_the_book_and_its_python():
	var book := RuleBook.starter()
	var panel := RulePanel.new()
	panel.set_book(book)
	var changes := [0]
	panel.rules_changed.connect(func(): changes[0] += 1)
	panel.toggle_rule(1)
	assert_true(book.get_rules()[1].enabled, "key 2 switches rule 2")
	panel.set_editing(true)
	panel.set_action(1, Rule.ACTION_TURN_BACK)
	assert_eq(book.get_rules()[1].action, Rule.ACTION_TURN_BACK)
	panel.add_rule()
	assert_eq(book.size(), 4)
	panel.move_rule(3, -1)
	panel.remove_rule(0)
	assert_eq(book.size(), 3)
	assert_eq(changes[0], 5, "every edit is reported")
	assert_eq(panel.get_python(), book.to_python(), "the python shown is the book's")
	assert_true(panel.get_python().contains("hero.turn_back()"))
	panel.free()


func test_the_rule_panel_shows_each_check_as_yes_or_no():
	var book := _starter_on()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.show_check(1, true)
	panel.show_check(3, false)
	assert_eq(panel.get_check(1), RuleCard.CHECK_YES, "rule 1 said yes")
	assert_eq(panel.get_check(3), RuleCard.CHECK_NO, "rule 3 said no")
	assert_eq(panel.get_check(2), RuleCard.CHECK_NONE, "rule 2 was not reached")
	assert_eq(panel.get_pointer(), 3, "the pointer is on the last rule checked")
	panel.set_view("code")
	assert_true(panel.get_python().contains("hero.dead_end():  # no"), "code view marks it too")
	panel.clear_checks()
	assert_eq(panel.get_check(1), RuleCard.CHECK_NONE)
	assert_eq(panel.get_pointer(), 0, "no pointer")
	panel.free()


func test_go_runs_the_rules_from_where_the_hero_stands():
	var play := _play(false)
	assert_eq(play.run_rules(), 0, "no rules, no moves")
	play.set_rules(_walker())
	assert_eq(play.run_rules(), 1, "from the start: one tile right")
	assert_true(play.get_current_position().equals(GridPos.new(1, 0)))
	assert_eq(Route.from_events(play.get_events()).press_count(), 0, "Go is not a key press")


func test_the_rule_panel_switches_views_and_cards_flip():
	var book := RuleBook.starter()
	var panel := RulePanel.new()
	panel.set_book(book)
	assert_eq(panel.get_view(), RuleCard.VIEW_PICTURES, "pictures first (ADR-0012)")
	panel.set_view("code")
	assert_eq(panel.get_view(), "code")
	var card := RuleCard.new(book.get_rules()[0])
	assert_false(card.is_flipped())
	card.flip()
	assert_true(card.is_flipped(), "a click turns it over")
	card.set_view(RuleCard.VIEW_SYMBOLS)
	assert_false(card.is_flipped(), "a new view shows the face")
	for condition in Rule.CONDITIONS:
		assert_true(RuleCard.PICTURES.has(condition), "%s has a picture" % condition)
	card.free()
	panel.free()


func test_the_card_back_shows_the_same_python_as_the_code_view():
	var rule := Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY)
	var card := RuleCard.new(rule)
	assert_eq(
		card.back_code(),
		PackedStringArray(["if hero.only_one_way_on():", "hero.take_that_way()"]),
		"the back calls the hero, as the Code view does (ADR-0018)"
	)
	var drawn := []
	for line in card.back_layout(Rect2(0, 0, 140, 76), Rect2(150, 0, 100, 76)):
		drawn.append(line[0])
	assert_eq(
		drawn,
		["one way on", "if hero.only_one_way_on():", "take it", "hero.take_that_way()"],
		"what the back draws, words and code"
	)
	card.free()
