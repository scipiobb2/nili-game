extends GutTest
## The editor screen's behaviour without a window (`ProgramEditor`, `design/rule-editor.md`,
## The editor screen): selection, tap shows then puts, drops, block edits, undo, Esc.

var _book: RuleBook
var _editor: ProgramEditor


func before_each() -> void:
	_book = RuleBook.new()
	_book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	_book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	_editor = ProgramEditor.new(_book, EditHistory.new(20), CardCatalogue.new())


func _keys(cards: Array[Card]) -> Array:
	var keys := []
	for card in cards:
		keys.append(card.key)
	return keys


# U18: a selected half shows only the cards that fit it.
func test_a_selected_half_offers_only_its_cards() -> void:
	assert_eq(_editor.choices(), [], "nothing selected, no cards")
	_editor.select(ProgramEditor.SELECT_WHEN, 0)
	for card in _editor.choices():
		assert_eq(card.role, Card.ROLE_WHEN)
	assert_true(_keys(_editor.choices()).has(Rule.CONDITION_BEEN_HERE))
	_editor.select(ProgramEditor.SELECT_DO, 1)
	for card in _editor.choices():
		assert_eq(card.role, Card.ROLE_DO)
	_editor.select(ProgramEditor.SELECT_SLOT, 0)
	assert_eq(_editor.choice_role(), Card.ROLE_WHEN, "a new rule starts with its When")
	_editor.select(ProgramEditor.SELECT_BLOCK, 0)
	assert_eq(_editor.choices(), [], "a block's head shows how it runs, no cards")


# U19: at most one thing is selected; tapping it again or Esc lets it go.
func test_one_selection_and_three_ways_to_let_it_go() -> void:
	_editor.select(ProgramEditor.SELECT_WHEN, 0)
	_editor.select(ProgramEditor.SELECT_RULE, 1)
	assert_true(_editor.is_selected(ProgramEditor.SELECT_RULE, 1))
	assert_false(_editor.is_selected(ProgramEditor.SELECT_WHEN, 0), "the other one went")
	_editor.select(ProgramEditor.SELECT_RULE, 1)
	assert_eq(_editor.get_selection_kind(), ProgramEditor.SELECT_NONE, "a second tap lets go")
	_editor.select(ProgramEditor.SELECT_DO, 0)
	_editor.let_go()
	assert_eq(_editor.get_selection_kind(), ProgramEditor.SELECT_NONE, "empty space lets go")
	_editor.select(ProgramEditor.SELECT_DO, 0)
	assert_true(_editor.escape())
	assert_eq(_editor.get_selection_kind(), ProgramEditor.SELECT_NONE, "Esc lets go")
	assert_false(_editor.escape(), "and then has nothing to do")


# U20: the first tap shows a card and places nothing; the second puts it in.
func test_tap_shows_then_tap_again_puts() -> void:
	_editor.select(ProgramEditor.SELECT_WHEN, 0)
	assert_false(_editor.tap_card(Rule.CONDITION_BEEN_HERE))
	assert_eq(_editor.get_looking_at(), Rule.CONDITION_BEEN_HERE)
	assert_eq(_book.get_rules()[0].condition, Rule.CONDITION_DEAD_END, "nothing placed yet")
	assert_false(_editor.tap_card(Rule.CONDITION_AT_CROSSROADS), "another card shows instead")
	assert_true(_editor.tap_card(Rule.CONDITION_AT_CROSSROADS), "the second tap puts it in")
	assert_eq(_book.get_rules()[0].condition, Rule.CONDITION_AT_CROSSROADS)
	assert_eq(_editor.get_looking_at(), "")
	assert_eq(_editor.get_selection_kind(), ProgramEditor.SELECT_NONE, "a full rule lets go")
	_editor.select(ProgramEditor.SELECT_WHEN, 0)
	assert_false(_editor.tap_card(Rule.ACTION_STEP), "a Do card does not fit a When half")
	assert_eq(_editor.get_looking_at(), "")


func test_put_it_in_and_esc_close_the_box_first() -> void:
	_editor.select(ProgramEditor.SELECT_DO, 1)
	_editor.tap_card(Rule.ACTION_STEP)
	assert_true(_editor.escape())
	assert_eq(_editor.get_looking_at(), "", "Esc closes the box")
	assert_true(_editor.is_selected(ProgramEditor.SELECT_DO, 1), "and keeps the selection")
	_editor.tap_card(Rule.ACTION_STEP)
	assert_true(_editor.put_in())
	assert_eq(_book.get_rules()[1].action, Rule.ACTION_STEP)


# The slot: a tap makes no rule; a card put there starts one, and its Do half is next.
func test_a_new_rule_is_when_then_do() -> void:
	_editor.select(ProgramEditor.SELECT_SLOT, 0)
	assert_eq(_book.size(), 2, "a tap on the slot makes no rule")
	_editor.tap_card(Rule.CONDITION_WALL_LEFT)
	_editor.tap_card(Rule.CONDITION_WALL_LEFT)
	assert_eq(_book.size(), 3)
	var rule := _book.get_rules()[2]
	assert_true(rule.enabled, "switched on")
	assert_eq(rule.action, Rule.EMPTY)
	assert_true(_editor.is_selected(ProgramEditor.SELECT_DO, 2), "its Do half is selected next")
	_editor.tap_card(Rule.ACTION_TURN_RIGHT)
	_editor.tap_card(Rule.ACTION_TURN_RIGHT)
	assert_true(rule.is_finished())


# Design review finding 6: a drop on the whole rule, the role picks the half; a Do card
# dropped on a slot starts a rule too.
func test_drops_skip_the_box_and_the_role_picks_the_half() -> void:
	assert_true(_editor.drop_on_rule(Rule.ACTION_STEP, 0))
	assert_eq(_book.get_rules()[0].action, Rule.ACTION_STEP)
	assert_eq(_book.get_rules()[0].condition, Rule.CONDITION_DEAD_END)
	var second := _book.add_block()
	assert_true(_editor.drop_on_slot(Rule.ACTION_TURN_LEFT, second))
	assert_eq(_book.block_of(2), second)
	assert_true(_editor.is_selected(ProgramEditor.SELECT_WHEN, 2), "the When half is next")
	assert_false(_editor.drop_on_rule(CardCatalogue.STRUCTURE_REPEAT, 0), "no structure cards")


func test_otherwise_never_joins_the_first_rule_of_a_block() -> void:
	assert_false(_editor.set_otherwise(0, true))
	assert_eq(_editor.get_note(), ProgramEditor.FIRST_IN_BLOCK_NOTE)
	assert_true(_editor.set_otherwise(1, true))
	assert_true(_book.continues_chain(1))


func test_the_selection_follows_a_moved_rule() -> void:
	_editor.select(ProgramEditor.SELECT_RULE, 0)
	assert_true(_editor.move_rule(0, 1))
	assert_true(_editor.is_selected(ProgramEditor.SELECT_RULE, 1))
	_editor.add_block()
	assert_true(_editor.move_rule_to_block(0, 1))
	assert_eq(_book.block_of(1), 1)


# U22: every block edit is undone by undo; removing a block says what went.
func test_block_edits_and_their_undo() -> void:
	assert_true(_editor.add_block())
	assert_true(_editor.is_selected(ProgramEditor.SELECT_BLOCK, 1), "its head is selected")
	assert_true(_editor.set_block_runs(1, RuleBlock.RUNS_TIMES))
	assert_eq(_book.get_blocks()[1].count, RuleBlock.REPEAT_MIN, "Repeat N times starts at 2")
	_editor.move_rule(1, 1)
	assert_true(_editor.remove_block(1))
	assert_eq(_editor.get_note(), ProgramEditor.BLOCK_REMOVED_NOTE % [2, 1])
	assert_eq(_book.size(), 1)
	assert_true(_editor.undo())
	assert_eq(_book.block_count(), 2)
	assert_eq(_book.size(), 2)
	assert_true(_editor.undo(), "the move")
	assert_true(_editor.undo(), "the count")
	assert_eq(_book.get_blocks()[1].runs, RuleBlock.RUNS_ONCE)
	assert_true(_editor.undo(), "the new block")
	assert_eq(_book.block_count(), 1)
	assert_true(_editor.remove_block(0))
	assert_eq(_editor.get_note(), ProgramEditor.BLOCK_EMPTIED_NOTE)
	assert_eq(_book.block_count(), 1)


# Design review finding 3: undoing a load puts back where the program came from.
func test_a_load_is_undone_with_its_saved_id() -> void:
	_book.saved_id = "fox"
	var owl := RuleBook.new()
	owl.saved_id = "owl"
	assert_true(_editor.load_program(owl))
	assert_eq(_book.size(), 0)
	assert_eq(_editor.get_note(), ProgramEditor.LOADED_NOTE)
	assert_true(_editor.undo())
	assert_eq(_book.saved_id, "fox")
	assert_eq(_book.size(), 2)


func test_nothing_changes_while_a_go_plays_and_a_no_change_is_not_an_edit() -> void:
	var changes := []
	_editor.program_changed.connect(func(): changes.append(true))
	_editor.set_locked(true)
	assert_false(_editor.toggle(0))
	assert_false(_editor.undo())
	_editor.set_locked(false)
	assert_false(_editor.drop_on_rule(Rule.ACTION_TURN_BACK, 0), "the same card again")
	assert_false(_editor.can_undo())
	assert_true(_editor.toggle(0))
	assert_eq(changes.size(), 1)


# The design: every card has a sentence, every section and way to run one too.
func test_every_card_section_and_way_to_run_is_explained() -> void:
	var catalogue := CardCatalogue.new()
	for card in catalogue.all():
		assert_ne(catalogue.sentence(card.key), "", card.key)
		assert_true(CardCatalogue.SECTION_SENTENCES.has(card.section), card.section)
	for how in RuleBlock.RUNS:
		assert_true(CardCatalogue.RUNS_WORDS.has(how), how)
		assert_true(CardCatalogue.RUNS_SENTENCES.has(how), how)


# Push review, 2026-12-20: a move of another rule never redirects the edit in progress.
func test_moving_another_rule_keeps_the_selected_rule() -> void:
	var first := _book.get_rules()[0]
	_editor.select(ProgramEditor.SELECT_DO, 0)
	_editor.tap_card(Rule.ACTION_STEP)
	assert_true(_editor.drag_rule(1, 0))
	assert_true(_editor.is_selected(ProgramEditor.SELECT_DO, 1), "the frame moved with its rule")
	assert_true(_editor.put_in())
	assert_eq(first.action, Rule.ACTION_STEP, "the rule she chose got the card")
	assert_eq(_book.get_rules()[0].action, Rule.ACTION_TAKE_THAT_WAY, "the other did not")


# Push review, 2026-12-20: each undo gives back the whole program as it was before that
# edit, rule order, blocks and their moves included.
func test_each_undo_gives_back_the_whole_program() -> void:
	var edits: Array[Callable] = [
		func(): _editor.toggle(0),
		func(): _editor.set_otherwise(1, true),
		func(): _editor.add_block(),
		func(): _editor.set_block_runs(1, RuleBlock.RUNS_TIMES, 6),
		func(): _editor.move_rule(1, 1),
		func(): _editor.move_block(1, -1),
		func(): _editor.drag_rule(1, 0),
		func(): _editor.remove_rule(0),
		func(): _editor.remove_block(0),
		func(): _editor.drop_on_slot(Rule.CONDITION_BEEN_HERE, 0),
	]
	var before: Array[RuleBook] = []
	for edit in edits:
		before.append(_book.copy())
		edit.call()
		assert_false(_book.same_as(before[-1]), "edit %d changed the program" % before.size())
	for index in range(edits.size() - 1, -1, -1):
		assert_true(_editor.undo())
		assert_true(_book.same_as(before[index]), "undo %d gives back the program" % index)
	assert_false(_editor.undo(), "nothing more")


# Push review, 2026-12-20: two identical rules swapped change nothing in value, yet the
# selection still follows its own rule object.
func test_swapping_identical_rules_keeps_the_selected_rule() -> void:
	_book.restore(RuleBook.new())
	_book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	_book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	var first := _book.get_rules()[0]
	_editor.select(ProgramEditor.SELECT_DO, 0)
	_editor.drag_rule(1, 0)
	assert_true(_editor.is_selected(ProgramEditor.SELECT_DO, 1), "the frame went with its rule")
	_editor.tap_card(Rule.ACTION_STEP)
	_editor.put_in()
	assert_eq(first.action, Rule.ACTION_STEP, "the chosen rule got the card")
