extends GutTest
## The rule editor at scale (`ADR-0041`, `design/rule-editor.md`): which rules run, the
## card list, the card box, placing Repeat & join cards, the selected rule, the bin, the
## new-rule slot, undo and Esc's order. The UX checklist's automatic checks live here.

## The vocabulary whose Word column is the authority for display words (U13).
const VOCABULARY_PATH := "res://../design/visual-language.md"


## Corridor: S . . . G
func _corridor() -> GridWorld:
	return GridWorld.new(5, 1, GridPos.new(0, 0), GridPos.new(4, 0), [] as Array[Vector2i])


func _panel(book: RuleBook) -> RulePanel:
	var panel := RulePanel.new()
	panel.set_book(book)
	panel.set_editing(true)
	return panel


func _edit_cards(panel: RulePanel) -> Array[EditRuleCard]:
	var cards: Array[EditRuleCard] = []
	for node in panel.find_children("*", "", true, false):
		if node is EditRuleCard:
			cards.append(node)
	return cards


func _book(specs: Array) -> RuleBook:
	var book := RuleBook.new()
	for spec in specs:
		var rule := Rule.new(spec[0], spec[1])
		if spec.size() > 2:
			rule.otherwise = spec[2]
		book.add(rule)
	return book


# --- Which rules run (design section 2) ---


func test_a_rule_with_an_empty_half_does_not_run():
	var rule := Rule.new(Rule.EMPTY, Rule.ACTION_TAKE_THAT_WAY)
	assert_false(rule.is_finished())
	assert_false(rule.runs(), "switched on but unfinished")
	rule.condition = Rule.CONDITION_ONE_WAY_ON
	assert_true(rule.runs())
	rule.enabled = false
	assert_false(rule.runs(), "switched off")


func test_an_unfinished_rule_is_a_comment_and_breaks_no_chain():
	var book := _book(
		[
			[Rule.EMPTY, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY, true],
		]
	)
	assert_false(book.continues_chain(1), "rule 2 starts the program: no leading elif")
	var code := book.to_python()
	assert_true(code.contains("# rule 1: not finished"), code)
	assert_true(code.contains("if hero.only_one_way_on():"), code)
	assert_false(code.contains("elif"), code)


func test_a_loop_round_only_unfinished_rules_has_pass():
	var book := _book([[Rule.CONDITION_DEAD_END, Rule.EMPTY]])
	book.set_repeat(3)
	assert_eq(
		book.to_python(),
		(
			"\n"
			. join(
				[
					RuleBook.PYTHON_REPEAT_HEADER,
					"# (no rules on: the hero waits for you)",
					"for _ in range(3):",
					"    # rule 1: not finished",
					"    pass",
				]
			)
		)
	)


func test_a_go_skips_an_unfinished_rule_and_keeps_the_numbers():
	var play := ManualPlay.new(_corridor(), MovementService.new())
	(
		play
		. set_rules(
			_book(
				[
					[Rule.CONDITION_ONE_WAY_ON, Rule.EMPTY],
					[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				]
			)
		)
	)
	play.run_rules()
	var checked := []
	for event in play.get_events():
		if event.kind == RunEvent.KIND_RULE_CHECKED:
			checked.append(event.get_fields()["rule"])
	assert_eq(checked, [2], "rule 1 is never checked; rule 2 keeps its number")
	assert_eq(play.get_current_position().x, 1, "rule 2 moved the hero")


func test_the_first_unfinished_rule_is_named():
	var book := _book(
		[
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
			[Rule.EMPTY, Rule.ACTION_TURN_BACK],
		]
	)
	book.get_rules()[0].enabled = false
	assert_true(book.has_switched_on_rules())
	assert_false(book.has_enabled_rules(), "nothing can run")
	assert_eq(book.first_unfinished(), 2)


# --- The card list (design sections 1 and 6) ---


func test_every_rule_name_is_a_card_once_in_its_drawer():
	var catalogue := CardCatalogue.new()
	for condition in Rule.CONDITIONS:
		assert_eq(catalogue.card(condition).role, Card.ROLE_WHEN, condition)
	for action in Rule.ACTIONS:
		assert_eq(catalogue.card(action).role, Card.ROLE_DO, action)
	assert_eq(
		catalogue.all().size(),
		Rule.CONDITIONS.size() + Rule.ACTIONS.size() + 3,
		"no card is listed twice and none is missing"
	)
	for role in Card.ROLES:
		for card in catalogue.for_role(role):
			assert_true(CardCatalogue.SECTION_WORDS.has(card.section), card.key)


# U13: the words on screen are the vocabulary's Word column.
func test_every_card_word_is_the_vocabularys_word():
	var text := FileAccess.get_file_as_string(ProjectSettings.globalize_path(VOCABULARY_PATH))
	assert_ne(text, "", "the vocabulary file is readable")
	var words := []
	for line in text.split("\n"):
		var cells := line.split("|")
		# A table row: | concept | icon | shape | "word" | code |
		if cells.size() >= 6 and cells[4].strip_edges().begins_with('"'):
			words.append(cells[4].strip_edges().trim_prefix('"').trim_suffix('"'))
	for card in CardCatalogue.new().all():
		assert_has(words, card.words, "%s's words are in the vocabulary" % card.key)


# --- The card box (design section 1) ---


func test_the_card_box_opens_one_drawer_at_a_time_in_catalogue_order():
	var panel := _panel(RuleBook.starter())
	var box := panel.get_card_box()
	assert_false(box.is_drawer_open(), "closed until a tab is tapped")
	box.get_tab(Card.ROLE_DO).pressed.emit()
	assert_eq(box.get_open_role(), Card.ROLE_DO)
	var keys := []
	for piece in panel.get_pieces():
		keys.append(piece.key)
	var expected := []
	for card in CardCatalogue.new().for_role(Card.ROLE_DO):
		expected.append(card.key)
	assert_eq(keys, expected, "the Do cards in the card list's order, section by section")
	assert_eq(
		keys.slice(0, 3),
		[Rule.ACTION_TAKE_THAT_WAY, Rule.ACTION_TURN_BACK, Rule.ACTION_STEP_TO_EXIT]
	)
	box.get_tab(Card.ROLE_DO).pressed.emit()
	assert_false(box.is_drawer_open(), "a second tap on its tab closes it")
	panel.free()


# U4: every target is at least 44 by 44; cards at least 76 high.
func test_targets_are_big_enough():
	var panel := _panel(_book([[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK]]))
	panel.set_repeat(3)
	panel.tap_rule(0)
	for node in panel.find_children("*", "IconButton", true, false):
		assert_gte(node.get_combined_minimum_size().x, IconButton.MIN_SIDE)
		assert_gte(node.get_combined_minimum_size().y, IconButton.MIN_SIDE)
	for role in Card.ROLES:
		panel.get_card_box().open(role)
		for piece in panel.get_pieces():
			assert_gte(piece.get_combined_minimum_size().y, RuleCard.HEIGHT, piece.key)
	assert_gte(_edit_cards(panel)[0].get_combined_minimum_size().y, RuleCard.HEIGHT)
	panel.free()


# --- Placing cards by tap (design section 2's table) ---


func test_a_when_card_on_the_slot_starts_an_unfinished_rule():
	var book := RuleBook.new()
	var panel := _panel(book)
	panel.hold_card(Card.ROLE_WHEN, Rule.CONDITION_DEAD_END)
	panel.tap_new_rule()
	assert_eq(book.size(), 1)
	assert_eq(book.get_rules()[0].condition, Rule.CONDITION_DEAD_END)
	assert_eq(book.get_rules()[0].action, Rule.EMPTY, "the other half is ?")
	assert_eq(_edit_cards(panel)[0].get_check(), RuleCard.CHECK_UNFINISHED, "it says so")
	panel.hold_card(Card.ROLE_DO, Rule.ACTION_TURN_BACK)
	panel.tap_rule(0)
	assert_true(book.get_rules()[0].runs(), "filled, it runs")
	panel.free()


func test_a_tap_on_the_slot_with_nothing_chosen_opens_the_when_drawer():
	var panel := _panel(RuleBook.new())
	panel.tap_new_rule()
	assert_eq(panel.get_card_box().get_open_role(), Card.ROLE_WHEN)
	assert_eq(panel.get_note(), RulePanel.NEW_RULE_NOTE)
	panel.free()


func test_a_loop_card_wraps_even_an_empty_program_and_swaps_the_other_loop():
	var book := RuleBook.new()
	var panel := _panel(book)
	panel.hold_card(Card.ROLE_STRUCTURE, CardCatalogue.STRUCTURE_REPEAT)
	panel.tap_new_rule()
	assert_eq(book.get_repeat(), RuleBook.REPEAT_MIN, "Repeat starts at 2")
	assert_eq(book.size(), 0, "and starts no rule")
	panel.hold_card(Card.ROLE_STRUCTURE, CardCatalogue.STRUCTURE_UNTIL_STUCK)
	panel._tap_loop_head()
	assert_true(book.is_until_stuck(), "on the head, the other loop swaps in")
	assert_eq(book.get_repeat(), 0)
	panel.free()


func test_otherwise_joins_any_rule_but_the_first():
	var book := _book(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
		]
	)
	var panel := _panel(book)
	panel.hold_card(Card.ROLE_STRUCTURE, CardCatalogue.STRUCTURE_OTHERWISE)
	panel.tap_rule(0)
	assert_false(book.get_rules()[0].otherwise, "the first rule has nothing above it")
	assert_eq(panel.get_note(), RulePanel.FIRST_RULE_NOTE)
	panel.hold_card(Card.ROLE_STRUCTURE, CardCatalogue.STRUCTURE_OTHERWISE)
	panel.tap_new_rule()
	assert_eq(book.size(), 2, "otherwise starts no rule on the slot")
	assert_eq(panel.get_note(), RulePanel.OTHERWISE_NOTE)
	panel.tap_rule(1)
	assert_true(book.get_rules()[1].otherwise, "rule 2 joins rule 1")
	panel.free()


func test_a_chosen_card_outlines_the_half_it_fills():
	var panel := _panel(_book([[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK]]))
	panel.hold_card(Card.ROLE_DO, Rule.ACTION_CHALK_HERE)
	assert_eq(_edit_cards(panel)[0].hint_half, RuleCard.HALF_DO)
	assert_true(panel.get_new_rule_slot().hinted)
	panel.hold_card(Card.ROLE_DO, Rule.ACTION_CHALK_HERE)
	assert_eq(_edit_cards(panel)[0].hint_half, "", "put back, no outline")
	panel.free()


# --- Drops (the same table, by drag) ---


func test_drop_targets_accept_what_the_table_says():
	var panel := _panel(
		_book(
			[
				[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
				[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
			]
		)
	)
	var cards := _edit_cards(panel)
	var otherwise := {"structure": CardCatalogue.STRUCTURE_OTHERWISE}
	var repeat := {"structure": CardCatalogue.STRUCTURE_REPEAT}
	assert_false(cards[0]._can_drop_data(Vector2.ZERO, otherwise), "not on the first rule")
	assert_true(cards[1]._can_drop_data(Vector2.ZERO, otherwise))
	assert_true(cards[0]._can_drop_data(Vector2.ZERO, repeat))
	var slot := panel.get_new_rule_slot()
	assert_true(slot.accepts({"piece_kind": RulePiece.KIND_ACTION, "key": "turn_back"}))
	assert_true(slot.accepts(repeat))
	assert_false(slot.accepts(otherwise), "otherwise needs a rule")
	assert_false(slot.accepts({"rule_index": 0}), "a rule is not a card")
	var bin := panel.get_bin()
	assert_true(bin.accepts({"rule_index": 1}))
	assert_true(bin.accepts({"loop": true}))
	assert_false(bin.accepts(repeat), "a drawer card is not binned, it goes back")
	cards[1]._drop_data(Vector2.ZERO, otherwise)
	assert_true(panel._book.get_rules()[1].otherwise, "dropped otherwise joins rule 2")
	bin._drop_data(Vector2.ZERO, {"rule_index": 0})
	assert_eq(panel._book.size(), 1, "dropped in the bin, rule 1 is gone")
	panel.free()


# --- The selected rule (design section 2) ---


func test_a_tapped_rule_shows_its_icon_buttons_and_they_work():
	var book := _book(
		[
			[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
			[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK, true],
		]
	)
	var first := book.get_rules()[0]
	var panel := _panel(book)
	assert_eq(panel._rows.find_children("*", "IconButton", true, false).size(), 0, "none yet")
	panel.tap_rule(1)
	assert_eq(panel.get_selected(), 1)
	var icons := []
	for button in panel._rows.find_children("*", "IconButton", true, false):
		icons.append(button.icon_key)
	assert_eq(icons, ["up", "down", "unjoin", "bin"], "unjoin only for an otherwise")
	_icon(panel, IconButton.ICON_UNJOIN).pressed.emit()
	assert_false(book.get_rules()[1].otherwise, "unjoined")
	assert_eq(panel.get_selected(), 1, "the rule stays selected after an edit")
	_icon(panel, IconButton.ICON_UP).pressed.emit()
	assert_eq(book.get_rules()[1], first, "moved up: the other rule is now second")
	assert_eq(panel.get_selected(), 0, "the selection follows the rule")
	_icon(panel, IconButton.ICON_BIN).pressed.emit()
	assert_eq(book.size(), 1)
	assert_eq(panel.get_selected(), -1)
	panel.tap_rule(0)
	panel.tap_rule(0)
	assert_eq(panel.get_selected(), -1, "a second tap lets it go")
	panel.free()


func _icon(panel: RulePanel, key: String) -> IconButton:
	for button in panel._rows.find_children("*", "IconButton", true, false):
		if button.icon_key == key:
			return button
	return null


# --- Undo (design section 2, U10) ---


func test_edit_history_keeps_at_most_its_limit_newest_last():
	var history := EditHistory.new(2)
	var book := RuleBook.new()
	for repeat in [2, 3, 4]:
		book.set_repeat(repeat)
		history.remember(book)
	assert_eq(history.size(), 2, "the oldest went")
	assert_eq(history.undo().get_repeat(), 4)
	assert_eq(history.undo().get_repeat(), 3)
	assert_null(history.undo(), "then nothing")


func test_undo_takes_back_each_kind_of_edit():
	var book := _book([[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY]])
	var panel := _panel(book)
	var start := book.copy()
	panel.put_piece(0, RulePiece.KIND_ACTION, Rule.ACTION_TURN_BACK)
	panel.add_rule_with(RulePiece.KIND_CONDITION, Rule.CONDITION_DEAD_END)
	panel.set_otherwise(1, true)
	panel.set_repeat(5)
	panel.set_until_stuck(true)
	panel.move_rule(1, -1)
	panel.toggle_rule(0)
	panel.remove_rule(0)
	for edit in 8:
		assert_true(panel.can_undo(), "edit %d can be undone" % (8 - edit))
		panel.undo()
	assert_true(book.same_as(start), "back to the start")
	assert_false(panel.can_undo())
	panel.free()


func test_an_edit_that_changes_nothing_is_not_kept():
	var panel := _panel(_book([[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY]]))
	panel.put_piece(0, RulePiece.KIND_ACTION, Rule.ACTION_TAKE_THAT_WAY)
	panel.move_rule(0, -1)
	assert_false(panel.can_undo())
	panel.free()


func test_undo_is_refused_during_a_go_and_ctrl_z_undoes():
	var book := _book([[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY]])
	var panel := _panel(book)
	add_child_autofree(panel)
	panel.set_repeat(4)
	panel.set_locked(true)
	panel.undo()
	assert_eq(book.get_repeat(), 4, "locked: nothing changes")
	panel.set_locked(false)
	var key := InputEventKey.new()
	key.keycode = KEY_Z
	key.ctrl_pressed = true
	key.pressed = true
	panel._unhandled_key_input(key)
	assert_eq(book.get_repeat(), 0, "Ctrl+Z took the loop away")
	assert_true(panel.get_undo_button().disabled, "nothing left: the button is dimmed")


# --- Esc's order (design section 1, U16) ---


func test_esc_puts_back_a_card_then_closes_the_drawer_in_column_only():
	var panel := _panel(RuleBook.starter())
	var box := panel.get_card_box()
	box.open(Card.ROLE_DO)
	panel.hold_card(Card.ROLE_DO, Rule.ACTION_TURN_BACK)
	assert_true(panel.handle_escape())
	assert_eq(panel.get_held(), [], "first the chosen card goes back")
	assert_true(box.is_drawer_open())
	assert_true(panel.handle_escape())
	assert_false(box.is_drawer_open(), "then the drawer closes")
	assert_false(panel.handle_escape(), "then Esc has nothing to do here")
	box.set_floating(false)
	assert_true(box.is_drawer_open(), "in Workshop the drawer is always open")
	assert_false(panel.handle_escape())
	assert_true(box.is_drawer_open(), "and Esc leaves it open")
	panel.free()


# --- New cards (design section 5, U12) ---


func test_a_new_card_marks_its_tab_until_the_drawer_opens_then_counts_as_seen():
	var panel := _panel(RuleBook.starter())
	var box := panel.get_card_box()
	watch_signals(panel)
	panel.set_new_cards([Rule.ACTION_CHALK_HERE] as Array[String])
	assert_true(box.tab_shows_new(Card.ROLE_DO), "the Do tab has the badge")
	assert_false(box.tab_shows_new(Card.ROLE_WHEN), "the others do not")
	box.open(Card.ROLE_WHEN)
	assert_signal_not_emitted(panel, "cards_seen", "nothing new in When")
	box.open(Card.ROLE_DO)
	assert_signal_emitted_with_parameters(
		panel, "cards_seen", [[Rule.ACTION_CHALK_HERE] as Array[String]]
	)
	assert_false(box.tab_shows_new(Card.ROLE_DO), "opened, the tab's badge goes")
	assert_true(box.shows_new(Rule.ACTION_CHALK_HERE), "the card keeps it while open")
	assert_false(box.shows_new(Rule.ACTION_TURN_BACK))
	box.close()
	box.open(Card.ROLE_DO)
	assert_false(box.shows_new(Rule.ACTION_CHALK_HERE), "and loses it the next time")
	panel.free()


# U7 for the drawer (play check, 2026-12-19): in the Code view no card cuts off its code.
func test_in_the_code_view_every_drawer_card_fits_its_code_line():
	var panel := _panel(RuleBook.starter())
	panel.set_view("code")
	for role in [Card.ROLE_WHEN, Card.ROLE_DO]:
		panel.get_card_box().open(role)
		for piece in panel.get_pieces():
			var line := "%s()" % piece.key
			var width := (
				ThemeDB
				. fallback_font
				. get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, RulePiece.CODE_FONT_SIZE)
				. x
			)
			assert_gt(piece.get_combined_minimum_size().x, width, line)
	panel.free()
