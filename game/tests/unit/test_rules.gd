extends GutTest
## The rules engine: facing and the way back (`ADR-0030`), one pass per Go (`ADR-0013`), every rule as a plain `if` in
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


## The walker's move where the hero stands after arriving by `last_move`: the way back is
## its opposite (`ADR-0030`).
func _decide(world: GridWorld, position: GridPos, last_move: Vector2i) -> Vector2i:
	var runner := RuleRunner.new()
	var rule := _walker().get_rules()[0]
	var here := Surroundings.new(world, Chalk.new(), position, -last_move)
	if not runner.holds(rule, here):
		return Vector2i.ZERO
	return runner.move_for(rule, here)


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
	# ADR-0042: the start faces its first open way in up, right, down, left: right here.
	assert_eq(play.get_facing(), Vector2i.RIGHT, "the start faces its first open way")
	play.try_move(Vector2i.DOWN)
	assert_eq(play.get_facing(), Vector2i.DOWN, "a bump still turns the hero")
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.get_facing(), Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	play.reset()
	assert_eq(play.get_facing(), Vector2i.RIGHT, "reset faces the start's way again")


# Block 4.1q (`ADR-0030`): the way back is the tile the hero came from.
func test_the_way_back_follows_successful_moves_only():
	var play := _play(false)
	assert_eq(play.get_way_back(), Vector2i.ZERO, "no way back before the first move")
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.get_way_back(), Vector2i.LEFT)
	play.try_move(Vector2i.UP)
	assert_eq(play.get_way_back(), Vector2i.LEFT, "a bump leaves it")
	assert_eq(play.get_facing(), Vector2i.UP, "while facing follows the bump (ADR-0010)")
	play.reset()
	assert_eq(play.get_way_back(), Vector2i.ZERO, "reset clears it")


func test_after_a_bump_the_walker_still_walks_on():
	# The owner's case of 2026-12-07: walk right along the top corridor, bump up, Go.
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.UP)
	play.run_rules()
	assert_true(play.get_current_position().equals(GridPos.new(2, 0)), "on to the right")


func test_turn_back_with_no_way_back_says_yes_and_stays_put():
	var play := ManualPlay.new(_world(), MovementService.new())
	play.set_rules(_book([[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TURN_BACK]]))
	play.take_new_events()
	play.try_move(Vector2i.UP)
	play.take_new_events()
	play.run_rules()
	var events := play.take_new_events()
	assert_true(play.get_current_position().equals(GridPos.new(0, 0)), "no move")
	assert_false(_kinds(events).has(RunEvent.KIND_MOVE), "no move or bump in the log")
	var checks := events.filter(func(event): return event.kind == RunEvent.KIND_RULE_CHECKED)
	assert_eq(checks.size(), 1)
	assert_true(checks[0].get_fields()["held"], "the check says yes")


# The "missed" mark (`ADR-0035`): the owner's dead end of 2026-12-08. Rule 1 is checked one
# tile early, rule 2 walks into the dead end, where rule 1 would now say yes, then rule 3
# turns back in the same Go.
func test_a_rule_checked_too_early_is_marked_missed_after_the_move():
	var play := ManualPlay.new(_world(), MovementService.new())
	var book := RuleBook.starter()
	for rule in book.get_rules():
		rule.enabled = true
	play.set_rules(book)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.LEFT]:
		play.try_move(direction)
	play.take_new_events()
	play.run_rules()
	var steps := []
	for event in play.take_new_events():
		var fields := event.get_fields()
		match event.kind:
			RunEvent.KIND_RULE_CHECKED:
				steps.append("check %d %s" % [fields["rule"], "yes" if fields["held"] else "no"])
			RunEvent.KIND_MOVE:
				steps.append("move %s" % fields["direction"])
			RunEvent.KIND_RULE_MISSED:
				steps.append("missed %d" % fields["rule"])
	assert_eq(
		steps,
		["check 1 no", "check 2 yes", "move left", "missed 1", "check 3 yes", "move right"],
		"rule 1 is missed right after the move into the dead end"
	)


# Push review, 2026-12-08: a rule missed twice in one pass is marked once. In the branch,
# rule 1 is missed in the dead end, then again on T once rule 3 has chalked the dead end.
func test_a_rule_missed_twice_in_one_pass_is_marked_once():
	var book := RuleBook.new()
	for pair in [
		[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
		[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
		[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
		[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
	]:
		book.add(Rule.new(pair[0], pair[1]))
	var play := _into_the_branch(book)
	play.take_new_events()
	play.run_rules()
	var missed := []
	for event in play.take_new_events():
		if event.kind == RunEvent.KIND_RULE_MISSED:
			missed.append(event.get_fields()["rule"])
	assert_eq(missed, [1], "once, though it would say yes in the dead end and again on T")
	assert_true(play.get_current_position().equals(GridPos.new(2, 1)), "back on T")


func test_a_go_that_misses_nothing_has_no_missed_mark():
	# In the top corridor rule 1 says no before the walk and would still say no after it.
	var play := ManualPlay.new(_world(), MovementService.new())
	var book := RuleBook.starter()
	for rule in book.get_rules():
		rule.enabled = true
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	play.take_new_events()
	play.run_rules()
	assert_false(_kinds(play.take_new_events()).has(RunEvent.KIND_RULE_MISSED))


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
	var ways := RuleRunner.new().ways_on(world, chalk, Vector2i(2, 2), Vector2i.LEFT)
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


func _edit_cards(panel: RulePanel) -> Array[EditRuleCard]:
	var cards: Array[EditRuleCard] = []
	for node in panel.find_children("*", "", true, false):
		if node is EditRuleCard:
			cards.append(node)
	return cards


func test_the_rule_book_moves_a_rule_to_another_place():
	var book := RuleBook.starter()
	var a := book.get_rules()[0]
	var b := book.get_rules()[1]
	var c := book.get_rules()[2]
	book.move_to(0, 2)
	assert_eq(book.get_rules(), [b, c, a] as Array[Rule], "A moves to the end; B, C close up")
	book.move_to(2, 0)
	assert_eq(book.get_rules(), [a, b, c] as Array[Rule], "and back to the top")
	book.move_to(0, 5)
	assert_eq(book.get_rules(), [a, b, c] as Array[Rule], "out of range changes nothing")


# ADR-0023, ADR-0041: edit mode keeps the picture cards; the card box's drawers hold the
# pieces, one drawer at a time.
func test_edit_mode_shows_the_card_box_and_picture_cards():
	var panel := RulePanel.new()
	panel.set_book(RuleBook.starter())
	var box := panel.get_card_box()
	assert_false(box.visible, "no card box out of edit mode")
	panel.set_editing(true)
	assert_true(box.visible, "the card box shows while editing")
	assert_eq(_edit_cards(panel).size(), 3, "every rule is a card")
	box.open(Card.ROLE_WHEN)
	assert_eq(panel.get_pieces().size(), Rule.CONDITIONS.size(), "one piece per condition")
	box.open(Card.ROLE_DO)
	assert_eq(panel.get_pieces().size(), Rule.ACTIONS.size(), "one piece per action")
	box.open(Card.ROLE_STRUCTURE)
	assert_eq(panel.get_pieces().size(), 3, "Repeat, Until stuck and Otherwise")
	panel.set_editing(false)
	assert_false(box.is_drawer_open(), "leaving edit mode closes the drawer")
	panel.free()


# ADR-0023, the second way: tap a piece, then tap a rule.
func test_a_tapped_piece_goes_into_the_next_tapped_rule():
	var book := RuleBook.starter()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.set_editing(true)
	panel.get_card_box().open(Card.ROLE_WHEN)
	var dead_end: RulePiece = null
	for piece in panel.get_pieces():
		if piece.key == Rule.CONDITION_DEAD_END:
			dead_end = piece
	dead_end.tapped.emit()
	assert_eq(panel.get_held(), [RulePiece.KIND_CONDITION, Rule.CONDITION_DEAD_END])
	assert_ne(book.get_rules()[0].condition, Rule.CONDITION_DEAD_END, "nothing changes yet")
	_edit_cards(panel)[0].tapped.emit()
	assert_eq(book.get_rules()[0].condition, Rule.CONDITION_DEAD_END, "rule 1 takes it")
	assert_eq(panel.get_held(), [], "the piece is put back")
	panel.hold_piece(RulePiece.KIND_ACTION, Rule.ACTION_CHALK_HERE)
	panel.hold_piece(RulePiece.KIND_ACTION, Rule.ACTION_CHALK_HERE)
	assert_eq(panel.get_held(), [], "a second tap on the same piece puts it back")
	panel.free()


# ADR-0023, the first way: drop a piece on a rule, or a rule on another rule.
func test_a_dropped_piece_or_rule_changes_the_program():
	var book := RuleBook.starter()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.set_editing(true)
	var cards := _edit_cards(panel)
	var turn_back := RulePiece.new(RulePiece.KIND_ACTION, Rule.ACTION_TURN_BACK)
	assert_true(cards[1]._can_drop_data(Vector2.ZERO, turn_back.drag_data()))
	cards[1]._drop_data(Vector2.ZERO, turn_back.drag_data())
	assert_eq(book.get_rules()[1].action, Rule.ACTION_TURN_BACK, "a do piece sets the action")
	cards = _edit_cards(panel)
	var before := book.get_rules()
	assert_false(cards[2]._can_drop_data(Vector2.ZERO, cards[2].drag_data()), "not on itself")
	assert_true(cards[0]._can_drop_data(Vector2.ZERO, cards[2].drag_data()))
	cards[0]._drop_data(Vector2.ZERO, cards[2].drag_data())
	assert_eq(
		book.get_rules(),
		[before[2], before[0], before[1]] as Array[Rule],
		"rule 3 dragged onto rule 1 goes to the top; the others move down, not swap"
	)
	assert_false(cards[0]._can_drop_data(Vector2.ZERO, "text"), "other drags are refused")
	turn_back.free()
	panel.free()


## Every rule's condition, action and switch, in order, plus the Repeat count.
func _snapshot(book: RuleBook) -> Array:
	var state := [book.get_repeat(), book.is_until_stuck()]
	for rule in book.get_rules():
		state.append([rule.condition, rule.action, rule.enabled, rule.otherwise])
	return state


func test_pieces_cannot_change_a_locked_program():
	var book := RuleBook.starter()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.set_editing(true)
	var before := _snapshot(book)
	panel.set_locked(true)
	panel.put_piece(0, RulePiece.KIND_ACTION, Rule.ACTION_TURN_BACK)
	panel.put_piece(1, RulePiece.KIND_CONDITION, Rule.CONDITION_DEAD_END)
	panel.move_rule_to(2, 0)
	panel.hold_piece(RulePiece.KIND_ACTION, Rule.ACTION_TAKE_THAT_WAY)
	panel.tap_rule(2)
	panel.set_repeat(3)
	panel.toggle_rule(0)
	panel.set_otherwise(1, true)
	panel.set_until_stuck(true)
	assert_eq(_snapshot(book), before, "no field, order, switch or count changed")
	panel.free()


func _click(card: Control, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	card._gui_input(event)


# A drag must not also count as a tap (ADR-0023): the tap fires on release, and only if no
# drag began after the press.
func test_a_click_taps_but_a_drag_does_not():
	var piece := RulePiece.new(RulePiece.KIND_CONDITION, Rule.CONDITION_DEAD_END)
	add_child_autofree(piece)
	var taps := [0]
	piece.tapped.connect(func(): taps[0] += 1)
	_click(piece, true)
	assert_eq(taps[0], 0, "not on the press")
	_click(piece, false)
	assert_eq(taps[0], 1, "on the release")
	_click(piece, true)
	piece._notification(Control.NOTIFICATION_DRAG_BEGIN)
	_click(piece, false)
	assert_eq(taps[0], 1, "a release that ends a drag is no tap")
	assert_false(piece.is_flipped(), "pieces never flip")


func _passes(events: Array[RunEvent]) -> Array:
	var passes := []
	for event in events:
		if event.kind == RunEvent.KIND_PASS_STARTED:
			passes.append([event.get_fields()["pass"], event.get_fields()["of"]])
	return passes


# ADR-0021: Repeat ×N runs the whole program N times, one pass per call, each recorded.
func test_repeat_runs_the_program_n_times_one_pass_at_a_time():
	var play := _play(false)
	var book := _walker()
	book.set_repeat(3)
	play.set_rules(book)
	assert_eq(play.run_rules(), 1, "Go runs pass 1")
	assert_true(play.has_passes_left(), "two passes wait")
	play.run_next_pass()
	play.run_next_pass()
	assert_false(play.has_passes_left(), "three passes, then done")
	assert_eq(play.run_next_pass(), 0, "no fourth pass")
	assert_true(play.get_current_position().equals(GridPos.new(2, 1)), "three tiles on")
	assert_eq(_passes(play.get_events()), [[1, 3], [2, 3], [3, 3]], "each pass is an event")


func test_a_repeat_can_be_stopped_between_passes():
	var play := _play(false)
	var book := _walker()
	book.set_repeat(5)
	play.set_rules(book)
	play.run_rules()
	play.stop_repeat()
	assert_false(play.has_passes_left(), "Esc ends the loop after the pass already run")
	assert_true(play.get_current_position().equals(GridPos.new(1, 0)), "one tile on")
	play.run_rules()
	assert_true(play.has_passes_left(), "the next Go starts a fresh loop")
	play.reset()
	assert_false(play.has_passes_left(), "a restart ends it too")


func test_a_repeat_stops_at_the_goal_and_never_runs_forever():
	var straight := GridWorld.new(4, 1, GridPos.new(0, 0), GridPos.new(3, 0), [])
	var play := ManualPlay.new(straight, MovementService.new())
	var book := _walker()
	book.set_repeat(10)
	play.set_rules(book)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	assert_true(play.is_at_goal(), "the walker reaches the goal")
	assert_eq(_passes(play.get_events()).size(), 3, "the goal ends the loop after pass 3")
	# A ring has one way on everywhere, forever; the count still ends it.
	var ring := GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(9, 9), [Vector2i(1, 1)])
	var loop := ManualPlay.new(ring, MovementService.new())
	loop.set_rules(book)
	loop.try_move(Vector2i.RIGHT)
	loop.run_rules()
	var passes := 1
	while loop.has_passes_left():
		loop.run_next_pass()
		passes += 1
	assert_eq(passes, 10, "exactly N passes")


func test_the_repeat_card_reads_as_a_python_for_loop():
	var book := _walker()
	book.set_repeat(1)
	assert_eq(book.get_repeat(), RuleBook.REPEAT_MIN, "the count stays in the card's range")
	book.set_repeat(99)
	assert_eq(book.get_repeat(), RuleBook.REPEAT_MAX)
	book.set_repeat(3)
	assert_eq(
		book.to_python(),
		(
			RuleBook.PYTHON_REPEAT_HEADER
			+ "\nfor _ in range(3):\n    if hero.only_one_way_on():\n        hero.take_that_way()"
		),
		"the rules are the loop's indented body"
	)
	book.set_repeat(0)
	assert_eq(book.get_repeat(), 0, "0 takes the card away")
	assert_false(book.to_python().contains("for _"), "and its line")


func test_the_rule_panel_shows_and_edits_the_repeat_card():
	var book := _walker()
	var panel := RulePanel.new()
	panel.set_book(book)
	assert_eq(panel.get_repeat_text(), "", "no card, no line")
	panel.set_editing(true)
	panel.set_repeat(3)
	# While editing the count sits on its chip (`ADR-0041` section 4), not in the words.
	assert_eq(panel.get_repeat_text(), "Repeat")
	assert_eq(panel.get_count_chip().text, "×3")
	panel.change_repeat(1)
	assert_eq(book.get_repeat(), 4, "+ adds one")
	panel.set_editing(false)
	panel.show_pass(2, 4)
	assert_eq(panel.get_repeat_text(), "Repeat ×4   left: 2", "the count goes down as it runs")
	assert_true(panel.get_python().contains("for _ in range(4):  # left: 2"), "code view too")
	panel.show_pass(4, 4)
	assert_eq(panel.get_repeat_text(), "Repeat ×4   left: 0", "down to 0 on the last pass")
	panel.show_pass(0, 0)
	assert_eq(panel.get_repeat_text(), "Repeat ×4", "and gone after the run")
	panel.set_editing(true)
	panel.set_locked(true)
	panel.set_repeat(0)
	assert_eq(book.get_repeat(), 4, "a locked program keeps its card")
	panel.free()


# Push review follow-up: a Repeat ends when its book is replaced or cleared.
func test_clearing_the_rules_ends_a_repeat():
	var play := _play(false)
	var book := _walker()
	book.set_repeat(3)
	play.set_rules(book)
	play.run_rules()
	play.set_rules(null)
	assert_false(play.has_passes_left(), "no book, no passes")
	assert_eq(play.run_next_pass(), 0)
	assert_eq(_passes(play.get_events()).size(), 1, "no false pass start")
	play.set_rules(book)
	play.run_rules()
	play.set_rules(_walker())
	assert_false(play.has_passes_left(), "a different book ends the loop too")


# Push review follow-up: the Repeat controls themselves, not only the panel's methods. Since
# block 4.21b the count is a chip with a picker of 2 to 20 (`ADR-0041` section 4).
func test_the_repeat_card_chip_and_bin_add_count_and_remove_the_card():
	var book := _walker()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.set_editing(true)
	var chip := panel.get_count_chip()
	var remove := panel.get_loop_button(IconButton.ICON_BIN)
	assert_false(panel._loop_head.visible, "no loop head without a loop")
	panel.get_card_box().open(Card.ROLE_STRUCTURE)
	panel.get_card_box().get_piece(CardCatalogue.STRUCTURE_REPEAT).tapped.emit()
	_edit_cards(panel)[0].tapped.emit()
	assert_eq(book.get_repeat(), 2, "the Repeat card, tapped then put on a rule, starts at 2")
	assert_true(panel._loop_head.visible)
	assert_true(chip.visible)
	chip.pressed.emit()
	assert_true(chip.is_picker_open(), "a tap opens the picker")
	var values := chip.get_picker().get_values()
	assert_eq(values.front(), RuleBook.REPEAT_MIN, "from 2")
	assert_eq(values.back(), RuleBook.REPEAT_MAX, "to 20, nothing else")
	assert_eq(values.size(), RuleBook.REPEAT_MAX - RuleBook.REPEAT_MIN + 1)
	assert_true(chip.get_picker().get_button(2).button_pressed, "the count now is marked")
	chip.get_picker().get_button(7).pressed.emit()
	assert_eq(book.get_repeat(), 7, "a picked number is the count")
	assert_false(chip.is_picker_open(), "and the picker closes")
	assert_eq(chip.text, "×7")
	chip.pressed.emit()
	assert_true(panel.handle_escape(), "Esc closes the picker first")
	assert_false(chip.is_picker_open())
	remove.pressed.emit()
	assert_eq(book.get_repeat(), 0, "the bin takes the card away")
	assert_false(panel._loop_head.visible)
	panel.free()


# ADR-0024: repeat until a round changes nothing.
func test_repeat_until_stuck_runs_until_a_round_changes_nothing():
	var play := _play(false)
	var book := _walker()
	book.set_until_stuck(true)
	play.set_rules(book)
	play.set_round_limit(30)
	assert_false(play.is_stuck(), "not stuck before the first round")
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	# The walker goes right, right, down, down to the junction, then has three ways on.
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "at the junction")
	assert_true(play.is_stuck(), "the last round changed nothing")
	var passes := _passes(play.get_events())
	assert_eq(passes.size(), 5, "four rounds that moved, then one that did not")
	assert_eq(passes[0], [1, 0], "a round of an open-ended loop has no 'of'")
	assert_false(RunEvent.KIND_LOOP_LIMIT_REACHED in _kinds(play.get_events()), "no limit hit")


func test_repeat_until_stuck_stops_at_the_round_limit_and_says_so():
	var ring := GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(9, 9), [Vector2i(1, 1)])
	var play := ManualPlay.new(ring, MovementService.new())
	var book := _walker()
	book.set_until_stuck(true)
	play.set_rules(book)
	play.set_round_limit(7)
	play.try_move(Vector2i.RIGHT)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	assert_eq(_passes(play.get_events()).size(), 7, "the ring never gets stuck: 7 rounds")
	var last: RunEvent = play.get_events()[-1]
	assert_eq(last.kind, RunEvent.KIND_LOOP_LIMIT_REACHED, "the stop is recorded last")
	assert_eq(last.get_fields()["rounds"], 7)
	play.run_rules()
	play.stop_repeat()
	assert_false(play.has_passes_left(), "Esc ends it after the round already run")


func test_the_until_stuck_card_reads_as_a_while_loop_and_replaces_repeat():
	var book := _walker()
	book.set_repeat(3)
	book.set_until_stuck(true)
	assert_eq(book.get_repeat(), 0, "one loop card at a time")
	assert_eq(
		book.to_python({}, {1: "round 2"}),
		(
			RuleBook.PYTHON_REPEAT_HEADER
			+ "\nwhile not hero.stuck():  # round 2"
			+ "\n    if hero.only_one_way_on():\n        hero.take_that_way()"
		)
	)
	book.set_repeat(2)
	assert_false(book.is_until_stuck(), "and Repeat takes it away again")


func test_the_until_stuck_buttons_and_line():
	var book := _walker()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.set_editing(true)
	panel.get_card_box().open(Card.ROLE_STRUCTURE)
	panel.get_card_box().get_piece(CardCatalogue.STRUCTURE_UNTIL_STUCK).tapped.emit()
	panel.tap_new_rule()
	assert_true(book.is_until_stuck(), "the Until stuck card, put on the slot, adds the loop")
	assert_eq(panel.get_repeat_text(), "Repeat until stuck")
	assert_false(panel.get_count_chip().visible, "no count to change")
	assert_true(panel.get_loop_button(IconButton.ICON_BIN).visible, "but a bin")
	panel.set_editing(false)
	panel.show_pass(3, 0)
	assert_eq(panel.get_repeat_text(), "Repeat until stuck   round 3", "it counts the rounds")
	assert_true(panel.get_python().contains("while not hero.stuck():  # round 3"))
	panel.set_editing(true)
	panel.get_loop_button(IconButton.ICON_BIN).pressed.emit()
	assert_false(book.is_until_stuck(), "the bin takes it away")
	panel.free()


# ADR-0024: a chalk mark is a change too, so a round that only chalks is not stuck.
func test_a_round_that_only_chalks_is_not_stuck():
	var play := _play(false)
	var book := _book([[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE]])
	book.set_until_stuck(true)
	play.set_rules(book)
	play.set_round_limit(30)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	assert_eq(play.get_chalk(), [Vector2i(0, 0)] as Array[Vector2i], "round 1 chalked the start")
	assert_eq(_passes(play.get_events()).size(), 2, "round 2 found it marked and changed nothing")


func _chain(pairs: Array, otherwise_at: Array) -> RuleBook:
	var book := _book(pairs)
	for index in otherwise_at:
		book.get_rules()[index].otherwise = true
	return book


# ADR-0025: once a rule in a chain holds, the rest of that chain is skipped; a rule without
# "otherwise" starts a new chain and is checked.
func test_otherwise_skips_the_rest_of_a_chain_once_a_rule_holds():
	var play := _play(false)
	(
		play
		. set_rules(
			_chain(
				[
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
					[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
					[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
				],
				[1]
			)
		)
	)
	play.run_rules()
	var events := play.get_events().slice(1)
	assert_eq(
		_kinds(events),
		[
			RunEvent.KIND_RULE_CHECKED,
			RunEvent.KIND_MOVE,
			RunEvent.KIND_RULE_SKIPPED,
			RunEvent.KIND_RULE_CHECKED,
		],
		"rule 1 holds and moves, rule 2 is skipped, rule 3 starts a new chain"
	)
	assert_eq(events[2].get_fields()["rule"], 2)
	assert_eq(events[3].get_fields()["rule"], 3)


func test_a_chain_goes_on_while_its_rules_do_not_hold():
	var play := _play(false)
	(
		play
		. set_rules(
			_chain(
				[
					[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				],
				[1]
			)
		)
	)
	assert_eq(play.run_rules(), 1, "rule 1 says no, so rule 2 is checked and walks")
	assert_false(RunEvent.KIND_RULE_SKIPPED in _kinds(play.get_events()), "nothing skipped")


func test_otherwise_reads_as_elif_and_never_starts_the_program():
	var book := _chain(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
		],
		[1]
	)
	assert_eq(
		book.to_python({2: "skipped"}),
		(
			RuleBook.PYTHON_HEADER
			+ "\nif hero.only_one_way_on():\n    hero.take_that_way()"
			+ "\nelif hero.dead_end():  # skipped\n    hero.turn_back()"
		)
	)
	book.get_rules()[0].enabled = false
	assert_false(book.continues_chain(1), "with rule 1 off, rule 2 starts the program")
	assert_true(book.to_python().contains("\nif hero.dead_end():"), "as an if, not an elif")


func test_the_rule_panel_shows_skips_and_switches_otherwise():
	var book := _starter_on()
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.show_skip(2)
	assert_eq(panel.get_check(2), RuleCard.CHECK_SKIPPED)
	assert_eq(panel.get_pointer(), 2, "the pointer stops on a skipped rule")
	panel.set_editing(true)
	# ADR-0041: "otherwise" is a card from the Repeat & join drawer, put on a rule.
	panel.get_card_box().open(Card.ROLE_STRUCTURE)
	panel.get_card_box().get_piece(CardCatalogue.STRUCTURE_OTHERWISE).tapped.emit()
	for node in panel.find_children("*", "EditRuleCard", true, false):
		if node.index == 1:
			node.tapped.emit()
	assert_true(book.get_rules()[1].otherwise, "the card sets rule 2's otherwise")
	assert_true(panel.get_python().contains("elif hero."), "and the code shows elif")
	panel.free()


# Push review, 2026-12-08: two elifs in a row are both skipped, then the next if is checked.
func test_a_chain_skips_every_later_elif_then_the_next_if_is_checked():
	var play := _play(false)
	(
		play
		. set_rules(
			_chain(
				[
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
					[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
					[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
					[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
				],
				[1, 2]
			)
		)
	)
	play.run_rules()
	var events := play.get_events().slice(1)
	var trace := []
	for event in events:
		trace.append([event.kind, event.get_fields().get("rule", 0)])
	assert_eq(
		trace,
		[
			[RunEvent.KIND_RULE_CHECKED, 1],
			[RunEvent.KIND_MOVE, 1],
			[RunEvent.KIND_RULE_SKIPPED, 2],
			[RunEvent.KIND_RULE_SKIPPED, 3],
			[RunEvent.KIND_RULE_CHECKED, 4],
		]
	)


# Push review, 2026-12-08: the card the panel builds says `elif` on its back, like the
# Code view.
func test_a_chained_card_back_reads_elif_like_the_code_view():
	var book := _chain(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
		],
		[1]
	)
	var panel := RulePanel.new()
	panel.set_book(book)
	var cards: Array = []
	for node in panel.find_children("*", "", true, false):
		if node is RuleCard and not node is RulePiece and not node is EditRuleCard:
			cards.append(node)
	cards[1].flip()
	assert_eq(cards[1].back_code()[0], "elif hero.dead_end():", "the panel's card says elif")
	assert_true(book.to_python().contains("elif hero.dead_end():"), "as the Code view does")
	panel.free()


# Push review, 2026-12-08: a switched-off rule is in no chain, so its card shows no tag;
# its switch is kept for when it is switched on again.
func test_a_switched_off_rule_leaves_its_chain_but_keeps_its_switch():
	var book := _chain(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
		],
		[1]
	)
	book.get_rules()[1].enabled = false
	assert_false(book.continues_chain(1))
	assert_true(book.get_rules()[1].otherwise, "the switch is kept")
	book.get_rules()[1].enabled = true
	assert_true(book.continues_chain(1), "and works again when switched on")


# Push review, 2026-12-08: stuck after an ordinary Go that changed nothing, too.
func test_is_stuck_after_an_ordinary_go_that_changed_nothing():
	var play := _play(false)
	play.set_rules(_book([[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK]]))
	assert_false(play.is_stuck(), "no Go yet")
	play.run_rules()
	assert_true(play.is_stuck(), "the rule said no; nothing changed")
	play.reset()
	assert_false(play.is_stuck(), "a restart clears it")
