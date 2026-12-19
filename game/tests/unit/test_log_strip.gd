extends GutTest
## The log strip under the maze (`ADR-0019`): one cell per effect, its cause as a badge,
## and the program's view switch deciding how each cell reads.


func _strip() -> LogStrip:
	var strip := LogStrip.new()
	strip.add_move(Vector2i.UP, true, 0)
	strip.add_move(Vector2i.RIGHT, false, 2)
	strip.add_chalk(1)
	strip.add_goal()
	return strip


func _texts(strip: LogStrip, view: String) -> Array:
	var texts := []
	for index in strip.entry_count():
		texts.append(strip.entry_text(index, view))
	return texts


func test_each_view_reads_the_same_entries_its_own_way():
	var strip := _strip()
	assert_eq(
		_texts(strip, "code"),
		["hero.move_up()", "hero.move_right()  # bonk", "hero.chalk_here()", "# goal reached"],
		"the same calls as the program's Code view (ADR-0018)"
	)
	assert_eq(_texts(strip, RuleCard.VIEW_WORDS), ["up", "bonk", "chalk", "goal"])
	assert_eq(_texts(strip, RuleCard.VIEW_PICTURES), ["", "", "", ""], "pictures draw, no words")
	strip.free()


func test_describe_names_each_cause_and_the_lit_cell():
	var strip := _strip()
	assert_eq(
		strip.describe(),
		(
			"key: hero.move_up() | rule 2: hero.move_right()  # bonk"
			+ " | rule 1: hero.chalk_here() | # goal reached"
		)
	)
	strip.set_highlight(1)
	assert_true(strip.describe().contains("> rule 2: hero.move_right()"), "the lit cell is marked")
	strip.free()


func test_a_cell_without_a_cause_has_no_badge():
	# The bear's walk: its moves are the bear's, not caused by a key or a rule.
	var strip := LogStrip.new()
	strip.add_move(Vector2i.DOWN, true, LogStrip.NO_CAUSE)
	assert_eq(strip.describe(), "hero.move_down()")
	strip.free()


func test_clear_empties_it_and_drops_the_light():
	var strip := _strip()
	strip.set_highlight(2)
	strip.clear()
	assert_eq(strip.entry_count(), 0)
	assert_eq(strip.get_highlight(), -1)
	strip.free()


func test_the_view_is_remembered_for_drawing():
	var strip := _strip()
	assert_eq(strip.get_view(), RuleCard.VIEW_PICTURES, "pictures first, like the cards")
	strip.set_view("code")
	assert_eq(strip.get_view(), "code")
	strip.free()


func test_the_newest_cell_always_shows_when_the_strip_overflows():
	var strip := LogStrip.new()
	for step in 6:
		strip.add_move(Vector2i.RIGHT, true, 0)
	assert_eq(strip.visible_range(10), Vector2i(0, 6), "all fit")
	assert_eq(strip.visible_range(5), Vector2i(2, 4), "+2, then the last four, newest included")
	strip.set_highlight(0)
	assert_eq(strip.visible_range(5), Vector2i(0, 4), "the bear's lit step stays in view")
	strip.free()


# Block 4.1p (`ADR-0027`): the strip scrolls. Picture cells are 56 px with a 4 px gap, so
# a strip 6 + 5 * 60 px wide holds five slots.
const FIVE_SLOTS := 306.0


func _long_strip(cells: int) -> LogStrip:
	var strip := LogStrip.new()
	strip.size = Vector2(FIVE_SLOTS, 64)
	for step in cells:
		strip.add_move(Vector2i.RIGHT, true, 0)
	return strip


func test_a_full_strip_follows_the_run_and_counts_what_is_hidden():
	var strip := _long_strip(10)
	assert_eq(strip.slot_count(), 5)
	assert_eq(strip.layout(), {"first": 6, "count": 4, "before": 6, "after": 0})
	assert_true(strip.is_following())
	strip.free()


func test_scrolling_back_shows_older_cells_with_a_button_each_side():
	var strip := _long_strip(10)
	strip.scroll_by(-2)
	assert_false(strip.is_following())
	assert_eq(
		strip.layout(),
		{"first": 4, "count": 3, "before": 4, "after": 3},
		"one slot each for '◀ 4 more' and '3 more ▶'"
	)
	strip.scroll_by(-100)
	assert_eq(
		strip.layout(), {"first": 0, "count": 4, "before": 0, "after": 6}, "stops at the start"
	)
	strip.free()


func test_scrolling_forward_to_the_end_follows_again():
	var strip := _long_strip(10)
	strip.scroll_by(-3)
	strip.scroll_by(100)
	assert_true(strip.is_following())
	assert_eq(strip.layout()["first"], 6)
	strip.free()


func test_a_new_cell_brings_the_strip_back_to_the_newest():
	var strip := _long_strip(10)
	strip.scroll_by(-4)
	strip.add_goal()
	assert_true(strip.is_following(), "R6: while she plays, the newest cells show")
	assert_eq(strip.layout(), {"first": 7, "count": 4, "before": 7, "after": 0})
	strip.free()


func test_the_bear_lit_step_stays_in_view_even_when_scrolled_elsewhere():
	var strip := _long_strip(10)
	strip.scroll_by(-100)
	strip.set_highlight(8)
	var shown: Dictionary = strip.layout()
	assert_between(8, shown["first"], shown["first"] + shown["count"] - 1, "lit cell shown")
	strip.free()


func test_hits_tell_the_buttons_from_the_cells():
	var strip := _long_strip(10)
	strip.scroll_by(-2)
	# Slots: [◀ 4 more] [4] [5] [6] [3 more ▶], each 60 px from x = 6.
	assert_eq(strip.item_at(20.0), {"kind": "before", "index": -1})
	assert_eq(strip.item_at(80.0), {"kind": "cell", "index": 4})
	assert_eq(strip.item_at(200.0), {"kind": "cell", "index": 6})
	assert_eq(strip.item_at(260.0), {"kind": "after", "index": -1})
	strip.free()


func _click(strip: LogStrip, x: float) -> void:
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		click.position = Vector2(x, 30)
		strip._gui_input(click)


func test_tapping_a_cell_opens_its_details_and_tapping_again_closes_them():
	var strip := _long_strip(10)
	var opened := []
	strip.cell_opened.connect(func(kind, cause): opened.append([kind, cause]))
	_click(strip, 80.0)
	assert_eq(strip.get_open_index(), 6, "first shown cell after '◀ 6 more'")
	assert_eq(opened, [[LogStrip.KIND_MOVE, LogStrip.CAUSE_KEY]], "one telemetry signal")
	_click(strip, 80.0)
	assert_eq(strip.get_open_index(), -1)
	strip.free()


func test_the_more_buttons_page_through_the_log():
	var strip := _long_strip(10)
	_click(strip, 20.0)
	assert_eq(strip.layout()["first"], 3, "back by the three cells shown between two buttons")
	_click(strip, 260.0)
	assert_true(strip.is_following(), "forward again reaches the end")
	strip.free()


func test_a_drag_scrolls_and_does_not_open_a_cell():
	var strip := _long_strip(10)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(80, 30)
	strip._gui_input(press)
	var motion := InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = Vector2(200, 30)
	motion.relative = Vector2(120, 0)
	strip._gui_input(motion)
	var release := press.duplicate()
	release.pressed = false
	release.position = Vector2(200, 30)
	strip._gui_input(release)
	assert_eq(strip.layout()["first"], 4, "dragged right by two cells: older cells come in")
	assert_eq(strip.get_open_index(), -1, "a drag is not a tap")
	strip.free()


func test_the_mouse_wheel_scrolls_one_cell():
	var strip := _long_strip(10)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	strip._gui_input(wheel)
	assert_eq(strip.layout()["first"], 5)
	strip.free()


func test_details_say_what_happened_in_words_and_code_and_name_the_cause():
	var strip := LogStrip.new()
	strip.add_move(Vector2i.UP, true, 0)
	var rule := Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY)
	strip.add_move(Vector2i.RIGHT, false, 2, rule, true)
	strip.add_go()
	strip.mark_last_go_empty()
	strip.add_goal()
	var key: Dictionary = strip.details(0)
	assert_eq(key["sentence"], "Moved up")
	assert_eq(key["code"], "hero.move_up()")
	assert_eq(key["cause"], LogStrip.CAUSE_KEY)
	var bump: Dictionary = strip.details(1)
	assert_eq(bump["sentence"], "Bumped into a wall going right")
	assert_eq(bump["cause"], LogStrip.CAUSE_RULE)
	assert_eq(bump["rule_number"], 2)
	assert_true(bump["chained"], "it fired as part of an 'otherwise' chain")
	assert_eq(strip.details(2)["sentence"], "Go: nothing happened")
	assert_eq(strip.details(2)["cause"], LogStrip.CAUSE_NONE, "a Go cell has no cause badge")
	assert_eq(strip.details(3)["sentence"], "Reached the goal")
	strip.free()


func test_the_rule_in_the_details_is_the_rule_as_it_was_when_it_fired():
	var strip := LogStrip.new()
	var rule := Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK)
	strip.add_move(Vector2i.LEFT, true, 1, rule)
	rule.action = Rule.ACTION_CHALK_HERE
	var shown: Rule = strip.details(0)["rule"]
	assert_eq(shown.action, Rule.ACTION_TURN_BACK, "a later edit does not change the record")
	strip.free()


func test_the_details_card_shows_the_lines_and_the_rule_card():
	var strip := LogStrip.new()
	var rule := Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK)
	strip.add_move(Vector2i.LEFT, true, 1, rule)
	strip.add_move(Vector2i.UP, true, 0)
	strip.open_details(0)
	var card: LogDetailCard = strip.get_detail_card()
	assert_true(card.visible)
	assert_eq(
		card.lines(), PackedStringArray(["Moved left", "hero.move_left()", "Because of rule 1"])
	)
	assert_not_null(card.get_rule_card(), "a rule shows as its own card")
	strip.open_details(1)
	assert_eq(card.lines()[2], "Because of your key press")
	assert_null(card.get_rule_card(), "a key press shows a key cap, not a card")
	strip.clear()
	assert_false(card.visible, "clearing the strip closes the card")
	strip.free()


# ADR-0026: the Go cell in each view, and its "nothing happened" form.
func test_a_go_cell_reads_go_and_can_say_nothing_happened():
	var strip := LogStrip.new()
	strip.add_go()
	strip.add_move(Vector2i.RIGHT, true, 2)
	strip.add_go()
	assert_eq(strip.entry_text(0, "code"), "# Go")
	assert_eq(strip.entry_text(0, RuleCard.VIEW_WORDS), "Go")
	strip.mark_last_go_empty()
	assert_eq(strip.entry_text(0, "code"), "# Go", "only the last Go is marked")
	assert_eq(strip.entry_text(2, "code"), "# Go: nothing happened")
	assert_eq(strip.entry_text(2, RuleCard.VIEW_WORDS), "nothing")
	assert_eq(strip.entry_text(2, RuleCard.VIEW_PICTURES), "", "pictures draw an icon instead")
	strip.free()


# Push review, 2026-12-08: the card follows its cell, closes when it leaves the view, and a
# Go cell that turns into "nothing happened" says so.
func test_the_details_card_closes_when_its_cell_scrolls_away():
	var strip := _long_strip(10)
	strip.open_details(8)
	assert_true(strip.get_detail_card().visible)
	strip.scroll_by(-100)
	assert_eq(strip.get_open_index(), -1, "cell 8 left the view")
	assert_false(strip.get_detail_card().visible)
	strip.free()


func test_an_open_go_card_updates_when_the_go_changed_nothing():
	var strip := LogStrip.new()
	strip.add_go()
	strip.open_details(0)
	strip.mark_last_go_empty()
	assert_eq(strip.get_detail_card().lines()[0], LogStrip.EMPTY_GO_SENTENCE)
	strip.free()


# Block 4.25: a rule's turn is a cell of its own, read like the program's calls.
func test_a_turn_reads_as_its_call_and_its_words():
	var strip := LogStrip.new()
	strip.add_turn("left", 1)
	strip.add_turn("right", 2)
	assert_eq(_texts(strip, "code"), ["hero.turn_left()", "hero.turn_right()"])
	assert_eq(_texts(strip, RuleCard.VIEW_WORDS), ["turn left", "turn right"])
	assert_eq(strip.details(0)["sentence"], "Turned left")
	strip.free()
