extends GutTest
## The player's log as causes and their effects (`ADR-0017`): `Happening`, built from the
## core's event stream, and the route the bear reads out of it.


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


func _play(pairs: Array) -> ManualPlay:
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	var book := RuleBook.new()
	for pair in pairs:
		book.add(Rule.new(pair[0], pair[1]))
	play.set_rules(book)
	return play


## Each happening as [cause, rule number, [effect kinds]].
func _rows_of(happenings: Array[Happening]) -> Array:
	var rows := []
	for happening in happenings:
		var kinds := []
		for effect in happening.effects:
			kinds.append(effect.kind)
		rows.append([happening.cause, happening.rule_number, kinds])
	return rows


func test_a_key_press_is_a_cause_with_its_move():
	var play := _play([])
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.UP)
	var happenings := Happening.from_events(play.get_events())
	assert_eq(
		_rows_of(happenings),
		[[Happening.CAUSE_KEY_PRESS, 0, ["move"]], [Happening.CAUSE_KEY_PRESS, 0, ["move"]]]
	)
	var bump := happenings[1].effects[0]
	assert_eq(bump.direction, Vector2i.UP)
	assert_false(bump.moved, "a bump is a move that did not move")


func test_each_rule_that_fired_is_a_cause_with_its_effects():
	var play := _play(
		[
			[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
		]
	)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP]:
		play.try_move(direction)
	play.take_new_events()
	play.run_rules()
	var happenings := Happening.from_events(play.take_new_events())
	assert_eq(
		_rows_of(happenings),
		[
			[Happening.CAUSE_RULE, 2, ["move"]],
			[Happening.CAUSE_RULE, 3, ["chalk"]],
			[Happening.CAUSE_RULE, 4, ["move"]],
		],
		"rule 1 said no, so it is not in the log"
	)
	assert_eq(happenings[1].effects[0].tile, Vector2i(2, 0))
	assert_eq(
		[happenings[1].rule_condition, happenings[1].rule_action],
		[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
		"the cause keeps the rule as it was when it fired"
	)


func test_a_cause_stays_true_after_the_rules_are_reordered():
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	var play := ManualPlay.new(_branch_world(), MovementService.new())
	play.set_rules(book)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP]:
		play.try_move(direction)
	play.run_rules()
	book.move(1, -1)
	var first := Happening.from_events(play.get_events())[3]
	assert_eq(
		[first.rule_number, first.rule_condition],
		[1, Rule.CONDITION_ONE_WAY_ON],
		"still rule 1 'one way on', although rule 1 is now 'dead end'"
	)


func test_a_rule_that_held_but_did_nothing_is_not_a_happening():
	# "dead end: take it" holds at D, but there is no way to take.
	var play := _play([[Rule.CONDITION_DEAD_END, Rule.ACTION_TAKE_THAT_WAY]])
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.UP]:
		play.try_move(direction)
	play.take_new_events()
	play.run_rules()
	var events := play.take_new_events()
	assert_eq(events.size(), 1, "the check is recorded")
	assert_true(events[0].get_fields()["held"])
	assert_eq(Happening.from_events(events), [], "nothing happened")


func test_the_route_reads_moves_from_the_happenings():
	var play := _play(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE],
		]
	)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP]:
		play.try_move(direction)
	play.run_rules()
	var route := Route.from_events(play.get_events())
	assert_eq(route.action_count(), 4, "three presses and rule 1's move; chalk is not a move")
	assert_eq([route.press_count(), route.automatic_count()], [3, 1])
	assert_true(route.get_start().equals(GridPos.new(0, 2)))


func test_a_new_run_starts_a_new_log():
	var play := _play([])
	play.try_move(Vector2i.RIGHT)
	play.reset()
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.RIGHT)
	assert_eq(Happening.from_events(play.get_events()).size(), 2, "only the latest run")


func test_the_route_hands_out_copies_of_its_tiles():
	var play := _play([])
	play.try_move(Vector2i.RIGHT)
	var route := Route.from_events(play.get_events())
	route.get_path_tiles()[1].x = 99
	assert_eq(route.get_path_tiles()[1].x, 1, "editing a returned tile changes nothing")
	assert_eq(route.get_actions()[0].to.x, 1, "the bear's destination is untouched")
