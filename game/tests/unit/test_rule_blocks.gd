extends GutTest
## Blocks one after another (`ADR-0043`, `ADR-0044`): editing them in `RuleBook`, their
## code, and how one Go runs them in `ManualPlay`.


## A corridor "S..G" on one row.
func _corridor() -> GridWorld:
	var walls: Array[Vector2i] = []
	return GridWorld.new(4, 1, GridPos.new(0, 0), GridPos.new(3, 0), walls)


func _walker() -> Rule:
	return Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY)


## Two blocks: rules 1 and 2 in block 1, rule 3 in block 2.
func _two_blocks() -> RuleBook:
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	var second := book.add_block()
	book.add_to_block(second, Rule.new(Rule.CONDITION_BEEN_HERE, Rule.ACTION_CHALK_HERE))
	return book


func _conditions(book: RuleBook) -> Array:
	var names := []
	for rule in book.get_rules():
		names.append(rule.condition)
	return names


## The kinds of the events, leaving out the hero's map events (block 4.32), which
## `test_hero_map.gd` covers: these tests are about blocks.
func _kinds(events: Array[RunEvent]) -> Array:
	var kinds := []
	for event in events:
		if event.kind != RunEvent.KIND_MAP_GREW:
			kinds.append(event.kind)
	return kinds


func test_rules_are_numbered_across_blocks() -> void:
	var book := _two_blocks()
	assert_eq(book.size(), 3)
	assert_eq(book.block_of(0), 0)
	assert_eq(book.block_of(2), 1)
	assert_eq(book.block_of(3), -1)
	assert_eq(book.first_index_of_block(1), 2)


func test_moving_a_rule_up_or_down_crosses_a_block_edge() -> void:
	var book := _two_blocks()
	book.move(2, -1)
	assert_eq(book.get_blocks()[0].rules.size(), 3, "rule 3 now ends block 1")
	assert_eq(book.get_blocks()[1].rules.size(), 0, "block 2 is left empty, not removed")
	assert_eq(book.block_count(), 2)
	book.move(2, 1)
	assert_eq(book.get_blocks()[1].rules.size(), 1, "and back as block 2's first rule")
	book.move(0, -1)
	book.move(2, 1)
	assert_eq(
		_conditions(book), ["dead_end", "only_one_way_on", "been_here"], "no move past the ends"
	)


func test_a_dragged_rule_lands_in_the_block_of_the_rule_it_is_dropped_on() -> void:
	var book := _two_blocks()
	book.move_to(0, 2)
	assert_eq(book.block_of(2), 1)
	assert_eq(_conditions(book), ["only_one_way_on", "been_here", "dead_end"])
	book.move_to(2, 0)
	assert_eq(_conditions(book), ["dead_end", "only_one_way_on", "been_here"])
	assert_eq(book.get_blocks()[0].rules.size(), 2)
	book.move_to_block(0, 1)
	assert_eq(book.get_blocks()[1].rules[-1].condition, Rule.CONDITION_DEAD_END, "to the end")


func test_removing_a_block_takes_its_rules_but_never_the_last_block() -> void:
	var book := _two_blocks()
	book.set_block_runs(0, RuleBlock.RUNS_TIMES, 4)
	book.remove_block(1)
	assert_eq(book.block_count(), 1)
	assert_eq(book.size(), 2)
	book.remove_block(0)
	assert_eq(book.block_count(), 1, "the last block is emptied instead")
	assert_eq(book.size(), 0)
	assert_eq(book.get_blocks()[0].runs, RuleBlock.RUNS_ONCE, "and runs once")


func test_a_block_runs_in_one_of_three_ways_with_a_count_in_range() -> void:
	var block := RuleBlock.new()
	block.set_runs(RuleBlock.RUNS_TIMES, 99)
	assert_eq(block.count, RuleBlock.REPEAT_MAX)
	block.set_runs(RuleBlock.RUNS_TIMES, 1)
	assert_eq(block.count, RuleBlock.REPEAT_MIN)
	block.set_runs(RuleBlock.RUNS_UNTIL_STUCK, 7)
	assert_eq(block.count, 0, "only Repeat N times keeps a count")
	block.set_runs(RuleBlock.RUNS_TIMES, 0)
	assert_eq(block.runs, RuleBlock.RUNS_ONCE, "a count of 0 takes the repeat away")


func test_an_otherwise_chain_never_crosses_a_block_edge() -> void:
	var book := _two_blocks()
	book.get_rules()[2].otherwise = true
	assert_false(book.continues_chain(2), "block 2's first rule has nothing above it to join")
	book.move(2, -1)
	assert_true(book.continues_chain(2), "in block 1 it joins rule 2")


func test_undo_copies_keep_blocks_and_the_saved_id() -> void:
	var book := _two_blocks()
	book.saved_id = "abc"
	var copy := book.copy()
	assert_true(copy.same_as(book))
	copy.move_block(1, -1)
	assert_false(copy.same_as(book), "a block move is a change")
	copy.restore(book)
	copy.saved_id = ""
	assert_false(copy.same_as(book), "where it came from counts too")


func test_one_block_reads_as_before_and_two_blocks_get_comments() -> void:
	var book := RuleBook.new()
	book.add(_walker())
	book.set_block_runs(0, RuleBlock.RUNS_TIMES, 3)
	assert_eq(
		book.to_python({}, {1: "left: 2"}),
		(
			"# Go runs this loop once.\nfor _ in range(3):  # left: 2\n"
			+ "    if hero.only_one_way_on():\n        hero.take_that_way()"
		)
	)
	book.add_block()
	var third := book.add_block()
	book.set_block_runs(third, RuleBlock.RUNS_UNTIL_STUCK)
	book.add_to_block(third, Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK, false))
	assert_eq(
		book.to_python(),
		(
			"\n"
			. join(
				[
					"# Go runs these blocks in order, top to bottom.",
					"# block 1: repeat 3 times",
					"for _ in range(3):",
					"    if hero.only_one_way_on():",
					"        hero.take_that_way()",
					"# block 2: empty",
					"# block 3: repeat until stuck",
					"while not hero.stuck():",
					"    pass",
				]
			)
		)
	)


func test_a_go_runs_the_blocks_in_order_and_marks_each_start() -> void:
	var play := ManualPlay.new(_corridor(), MovementService.new())
	play.set_round_limit(30)
	var book := RuleBook.new()
	book.add(_walker())
	var second := book.add_block()
	book.set_block_runs(second, RuleBlock.RUNS_TIMES, 2)
	book.add_to_block(second, _walker())
	play.set_rules(book)
	play.take_new_events()
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	var events := play.take_new_events()
	var starts := []
	for event in events:
		if event.kind == RunEvent.KIND_BLOCK_STARTED:
			starts.append(event.get_fields())
	assert_eq(
		starts,
		[{"block": 1, "runs": "once", "count": 0}, {"block": 2, "runs": "times", "count": 2}]
	)
	assert_true(play.is_at_goal(), "one step in block 1, two in block 2")
	var checks := []
	for event in events:
		if event.kind == RunEvent.KIND_RULE_CHECKED:
			checks.append(event.get_fields()["rule"])
	assert_eq(checks, [1, 2, 2], "rule numbers run across blocks")


func test_a_program_of_one_block_keeps_todays_events() -> void:
	var play := ManualPlay.new(_corridor(), MovementService.new())
	var book := RuleBook.new()
	book.add(_walker())
	play.set_rules(book)
	play.take_new_events()
	play.run_rules()
	assert_false(play.has_passes_left())
	assert_eq(_kinds(play.take_new_events()), ["rule_checked", "move"], "no block or pass events")


func test_esc_ends_the_whole_go_and_stuck_starts_fresh_in_each_block() -> void:
	var play := ManualPlay.new(_corridor(), MovementService.new())
	play.set_round_limit(30)
	var book := RuleBook.new()
	book.set_block_runs(0, RuleBlock.RUNS_UNTIL_STUCK)
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	var second := book.add_block()
	book.set_block_runs(second, RuleBlock.RUNS_UNTIL_STUCK)
	book.add_to_block(second, _walker())
	play.set_rules(book)
	play.run_rules()
	assert_true(play.is_stuck(), "block 1 changed nothing")
	assert_true(play.has_passes_left(), "but block 2 is still to run")
	play.run_next_pass()
	assert_false(play.is_stuck(), "block 2 starts fresh and moves")
	play.stop_repeat()
	assert_false(play.has_passes_left(), "Esc ends the Go, later passes and blocks too")
	assert_eq(play.get_current_position().x, 1)


# The design: the running block's head counts its passes; a block that has run says "done".
func test_the_panel_heads_count_and_say_done() -> void:
	var book := RuleBook.new()
	book.add(_walker())
	var second := book.add_block()
	book.set_block_runs(second, RuleBlock.RUNS_UNTIL_STUCK)
	book.add_to_block(second, _walker())
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.show_block(2)
	panel.show_pass(3, 0)
	assert_eq(panel.get_repeat_text(), "Block 2: Repeat until stuck   round 3")
	assert_eq(panel._heads[0].text, "Block 1: once   done")
	assert_eq(panel.get_switch(0).text, "1 on", "on and off in words")
	panel.free()


# Push review, 2026-12-20: a block added after a finished Go is not "left" to run.
func test_a_finished_go_has_nothing_left_after_a_new_block() -> void:
	var play := ManualPlay.new(_corridor(), MovementService.new())
	var book := RuleBook.new()
	book.add(_walker())
	play.set_rules(book)
	play.run_rules()
	assert_false(play.has_passes_left())
	book.add_block()
	assert_false(play.has_passes_left(), "the Go is over")
