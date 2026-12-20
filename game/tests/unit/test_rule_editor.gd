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
					RuleBook.NO_RULE_CAN_RUN_NOTE,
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


# U13: the words on screen are the vocabulary's Word column, matched card by card through
# the Code column (push review, 2026-12-19: not just any word of the table).
func test_every_card_word_is_the_vocabularys_word():
	var text := FileAccess.get_file_as_string(ProjectSettings.globalize_path(VOCABULARY_PATH))
	assert_ne(text, "", "the vocabulary file is readable")
	var words_by_code := {}
	for line in text.split("\n"):
		var cells := line.split("|")
		# A table row: | concept | icon | shape | "word" | `code()` |
		if cells.size() >= 6 and cells[4].strip_edges().begins_with('"'):
			var word := cells[4].strip_edges().trim_prefix('"').trim_suffix('"')
			words_by_code[cells[5].strip_edges()] = word
	for card in CardCatalogue.new().all():
		if card.role == Card.ROLE_STRUCTURE:
			assert_true(words_by_code.values().has(card.words), card.key)
			continue
		var code := "`%s()`" % card.key
		assert_true(words_by_code.has(code), "%s has a vocabulary row" % card.key)
		assert_eq(words_by_code.get(code), card.words, "%s's word" % card.key)


# --- The card box (design section 1) ---

# --- Placing cards by tap (design section 2's table) ---

# --- Drops (the same table, by drag) ---

# --- The selected rule (design section 2) ---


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


# --- Esc's order (design section 1, U16) ---

# --- New cards (design section 5, U12) ---


# Push review, 2026-12-19: an unfinished rule says so in play mode too.
func test_an_unfinished_rule_says_so_out_of_edit_mode():
	var panel := _panel(_book([[Rule.CONDITION_DEAD_END, Rule.EMPTY]]))
	panel.set_editing(false)
	var cards := []
	for node in panel.find_children("*", "RuleCard", true, false):
		cards.append(node)
	assert_eq(cards.size(), 1)
	assert_eq(cards[0].get_check(), RuleCard.CHECK_UNFINISHED)
	assert_true(panel.get_python().contains(RuleBook.NO_RULE_CAN_RUN_NOTE))
	panel.free()
