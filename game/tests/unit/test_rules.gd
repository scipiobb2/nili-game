extends GutTest
## The rules engine (experiments E2 and E3): facing, the corridor walker, chalk, order.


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


func _play(with_reflex: bool) -> ManualPlay:
	var play := ManualPlay.new(_world(), MovementService.new())
	if with_reflex:
		play.set_rules(_walker())
	return play


## E2's corridor walker alone.
func _walker() -> RuleBook:
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	return book


func _decide(world: GridWorld, position: GridPos, facing: Vector2i) -> Vector2i:
	return (
		RuleRunner
		. new()
		. decide(world, Chalk.new(), position, facing, _walker().get_rules())
		. direction
	)


func test_facing_follows_every_attempt_even_a_bump():
	var play := _play(false)
	assert_eq(play.get_facing(), Vector2i.ZERO, "no facing before the first move")
	play.try_move(Vector2i.DOWN)
	assert_eq(play.get_facing(), Vector2i.DOWN, "a bump still turns the hero")
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.get_facing(), Vector2i.RIGHT)
	play.reset()
	assert_eq(play.get_facing(), Vector2i.ZERO, "reset clears it")


func test_the_reflex_walks_the_corridor_and_turns_the_corner():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "stops at the junction")
	var route := Route.from_events(play.get_events())
	assert_eq(route.press_count(), 1, "one key press")
	assert_eq(route.automatic_count(), 3, "right, the corner down, then down to the junction")


func test_the_reflex_stops_at_a_junction_dead_end_or_goal():
	var world := _world()
	assert_eq(_decide(world, GridPos.new(2, 2), Vector2i.DOWN), Vector2i.ZERO, "junction")
	assert_eq(_decide(world, GridPos.new(0, 2), Vector2i.LEFT), Vector2i.ZERO, "dead end")
	assert_eq(_decide(world, GridPos.new(2, 3), Vector2i.DOWN), Vector2i.ZERO, "goal")
	assert_eq(_decide(world, GridPos.new(1, 0), Vector2i.RIGHT), Vector2i.RIGHT, "corridor")
	assert_eq(_decide(world, GridPos.new(2, 0), Vector2i.RIGHT), Vector2i.DOWN, "corner")


func test_the_reflex_reaches_the_goal_and_records_it():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	assert_true(play.is_at_goal())
	var kinds := []
	for event in play.get_events():
		kinds.append(event.kind)
	assert_eq(kinds[-1], RunEvent.KIND_GOAL_REACHED)


func test_without_the_reflex_nothing_moves_by_itself():
	var play := _play(false)
	play.try_move(Vector2i.RIGHT)
	assert_true(play.get_current_position().equals(GridPos.new(1, 0)))
	assert_eq(Route.from_events(play.get_events()).automatic_count(), 0)


func test_the_step_limit_stops_a_loop():
	# A 3x3 ring round a wall: every tile has one way on, forever.
	var ring := GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(9, 9), [Vector2i(1, 1)])
	var play := ManualPlay.new(ring, MovementService.new())
	play.set_rules(_walker())
	play.set_max_auto_steps(20)
	play.try_move(Vector2i.RIGHT)
	assert_eq(Route.from_events(play.get_events()).automatic_count(), 20, "stops at the limit")


func test_the_bear_pays_for_automatic_moves_but_presses_do_not():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	var score := HandOverScore.score(Route.from_events(play.get_events()), 5, 1.5, 2)
	assert_eq([score.presses, score.bear_cost], [2, 5], "2 presses, 5 moves for the bear")


## A dead branch two tiles long, above a junction on the way to the goal:
##   # # . # #
##   # # . # #
##   S . J . G
func _branch_world() -> GridWorld:
	var walls: Array[Vector2i] = []
	for y in 3:
		for x in 5:
			if y < 2 and x != 2:
				walls.append(Vector2i(x, y))
	return GridWorld.new(5, 3, GridPos.new(0, 2), GridPos.new(4, 2), walls)


func test_starter_rules_seal_a_dead_branch_and_stop_at_the_junction():
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	var book := RuleBook.starter()
	for rule in book.get_rules():
		rule.enabled = true
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "walks to the junction")
	play.try_move(Vector2i.UP)
	assert_eq(play.get_chalk(), [Vector2i(2, 0), Vector2i(2, 1)], "both branch tiles chalked")
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "back at the junction")
	var chalk_events := 0
	for event in play.get_events():
		if event.kind == RunEvent.KIND_CHALK_MARKED:
			chalk_events += 1
	assert_eq(chalk_events, 2, "each mark is an event")
	play.try_move(Vector2i.RIGHT)
	assert_true(play.is_at_goal())


func test_order_matters_turning_back_first_leaves_no_chalk():
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	book.add(Rule.new(Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE))
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.UP)
	assert_eq(play.get_chalk(), [], "turn back ends the step before chalk is read")


func test_the_walker_treats_chalk_as_a_wall():
	var world := _branch_world()
	var chalk := Chalk.new()
	chalk.mark(Vector2i(2, 1))
	var ways := RuleRunner.new().ways_on(world, chalk, Vector2i(2, 2), Vector2i.RIGHT)
	assert_eq(ways, [Vector2i.RIGHT], "up is chalked, left is back")


func test_reset_wipes_the_chalk():
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	var book := RuleBook.starter()
	for rule in book.get_rules():
		rule.enabled = true
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.UP)
	play.reset()
	assert_eq(play.get_chalk(), [])


func test_the_rule_book_reads_as_python_and_reorders():
	var book := RuleBook.starter()
	assert_false(book.has_enabled_rules(), "a new game plays by hand")
	book.get_rules()[1].enabled = true
	assert_eq(
		book.to_python(),
		"# Top to bottom. A move ends the step.\nif only_one_way_on():\n    take_that_way()"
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
	panel.toggle_walker()
	assert_true(book.get_rules()[1].enabled, "C switches the walker")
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
	assert_true(panel.get_python().contains("turn_back()"))
	panel.free()


func test_go_runs_the_rules_from_where_the_hero_stands():
	var play := _play(false)
	assert_eq(play.run_rules(), 0, "no rules, no moves")
	play.set_rules(_walker())
	assert_eq(play.run_rules(), 4, "from the start: right, right, the corner, down")
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)))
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
