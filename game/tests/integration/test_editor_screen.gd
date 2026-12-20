extends GutTest
## The editor screen in the game (`EditorScreen`, `design/rule-editor.md`, The editor
## screen; `ADR-0043`, `ADR-0044`): it opens from "Edit rules", draws the program as blocks,
## offers only what fits the selection, and its checks U4, U6, U12 and U18 to U23.

const PROGRAMS := "user://test_editor_programs"
## The size the UX checklist measures at (`design/rule-editor.md`, UX checklist).
const SCREEN := Vector2(1600, 900)


func before_each() -> void:
	for folder in [ProgramLibrary.SAVED_FOLDER, ProgramLibrary.REMOVED_FOLDER, ""]:
		var absolute := ProjectSettings.globalize_path(PROGRAMS.path_join(folder))
		if DirAccess.dir_exists_absolute(absolute):
			for file in DirAccess.get_files_at(absolute):
				DirAccess.remove_absolute(absolute.path_join(file))


func _game_root(program_directory: String = "") -> Node2D:
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = program_directory
	add_child_autofree(game_root)
	return game_root


func _open(game_root: Node2D) -> EditorScreen:
	game_root._rule_panel.set_editing(true)
	var screen: EditorScreen = game_root._editor_screen
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.size = SCREEN
	return screen


func _key(keycode: Key, ctrl := false) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	event.ctrl_pressed = ctrl
	return event


func test_edit_rules_opens_the_screen_and_done_closes_it() -> void:
	var game_root := _game_root()
	var screen := _open(game_root)
	assert_true(screen.visible)
	# Play check, 2026-12-19: the strip, the hint and the lab button showed through it.
	assert_eq(screen.get_index(), screen.get_parent().get_child_count() - 1, "drawn over all")
	assert_eq(screen.get_rule_cards().size(), game_root._rule_book.size())
	assert_true(screen.get_choices_text().contains(EditorScreen.HELP), "help with nothing selected")
	assert_true(screen.get_choices_text().contains("# Go runs these once"), "and the code")
	assert_eq(screen.get_name_text(), EditorScreen.NOT_SAVED)
	screen.done_pressed.emit()
	assert_false(screen.visible)
	assert_false(game_root._rule_panel.is_editing())


# U18 and U20: a tapped half shows only its cards; a tap shows, a second puts in.
func test_tap_a_half_then_a_card_twice() -> void:
	var game_root := _game_root()
	game_root._rule_panel.toggle_rule(0)
	var screen := _open(game_root)
	screen.get_rule_cards()[0].half_tapped.emit(0, RuleCard.HALF_DO)
	for piece in screen.get_pieces():
		assert_eq(piece.kind, RulePiece.KIND_ACTION, "only Do cards")
	assert_true(screen.get_choices_text().contains("Move"), "under their section")
	assert_true(
		screen.get_choices_text().contains(CardCatalogue.SECTION_SENTENCES["move"]),
		"with its sentence"
	)
	var step: RulePiece = null
	for piece in screen.get_pieces():
		if piece.key == Rule.ACTION_STEP:
			step = piece
	step.tapped.emit()
	assert_not_null(screen.get_put_in_button(), "the explanation box is open")
	assert_true(screen.get_choices_text().contains(CardCatalogue.SENTENCES[Rule.ACTION_STEP]))
	assert_ne(game_root._rule_book.get_rules()[0].action, Rule.ACTION_STEP, "nothing placed")
	screen.get_put_in_button().pressed.emit()
	assert_eq(game_root._rule_book.get_rules()[0].action, Rule.ACTION_STEP, "Put it in placed it")
	assert_true(game_root._rule_panel.get_python().contains("hero.step()"), "the panel follows")


# U19 and Esc's order on the screen: the box, then the selection.
func test_esc_closes_the_box_then_lets_go() -> void:
	var game_root := _game_root()
	var screen := _open(game_root)
	screen.get_rule_cards()[1].half_tapped.emit(1, RuleCard.HALF_WHEN)
	screen.get_pieces()[0].tapped.emit()
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_null(screen.get_put_in_button(), "the box closed")
	assert_true(
		screen.get_rule_cards()[1].get_selected_half() == RuleCard.HALF_WHEN, "still selected"
	)
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_eq(screen.get_rule_cards()[1].get_selected_half(), "", "let go")
	assert_true(screen.visible, "Esc never leaves the screen")


# U21 and U22: on/off in words; a block's head says how it runs; block edits undo.
func test_blocks_and_on_off_in_words() -> void:
	var game_root := _game_root()
	var screen := _open(game_root)
	assert_eq(screen.get_toggles()[0].text, "off", "the starter rules start off")
	screen.get_toggles()[0].pressed.emit()
	assert_eq(screen.get_toggles()[0].text, "on")
	screen.get_new_block_button().pressed.emit()
	assert_eq(screen.get_heads().size(), 2)
	assert_eq(screen.get_heads()[1].text, "Block 2: once")
	screen.get_settings_button("Repeat until stuck").pressed.emit()
	assert_eq(screen.get_heads()[1].text, "Block 2: repeat until stuck")
	screen.get_heads()[0].pressed.emit()
	screen.get_settings_button(CardCatalogue.RUNS_WORDS[RuleBlock.RUNS_TIMES]).pressed.emit()
	screen.get_settings_button("7").pressed.emit()
	assert_eq(screen.get_heads()[0].text, "Block 1: repeat 7 times")
	screen._unhandled_key_input(_key(KEY_Z, true))
	assert_eq(screen.get_heads()[0].text, "Block 1: repeat 2 times", "Ctrl+Z undid the count")
	assert_true(game_root._rule_panel.get_repeat_text().begins_with("Block 1: Repeat ×2"))


# A new rule from the slot: When, then Do, in its block.
func test_the_slot_starts_a_rule_when_then_do() -> void:
	var game_root := _game_root()
	var screen := _open(game_root)
	var before: int = game_root._rule_book.size()
	screen.get_slots()[0].tapped.emit()
	assert_eq(game_root._rule_book.size(), before, "a tap makes no rule")
	var piece := screen.get_pieces()[0]
	piece.tapped.emit()
	screen.get_pieces()[0].tapped.emit()
	assert_eq(game_root._rule_book.size(), before + 1)
	assert_eq(screen.get_rule_cards()[before].get_selected_half(), RuleCard.HALF_DO, "Do is next")
	for shown in screen.get_pieces():
		assert_eq(shown.kind, RulePiece.KIND_ACTION)


# U4: targets of at least 44 by 44, cards at least 76 high.
func test_targets_are_big_enough() -> void:
	var game_root := _game_root(PROGRAMS)
	var screen := _open(game_root)
	await wait_process_frames(2)
	for control in screen.get_numbers() + screen.get_toggles() + screen.get_heads():
		assert_gte(control.size.y, 44.0)
		assert_gte(control.size.x, 44.0)
	for card in screen.get_rule_cards():
		assert_gte(card.size.y, RuleCard.HEIGHT)
	assert_gte(screen.get_new_block_button().size.y, 44.0)
	screen.get_heads()[0].pressed.emit()
	screen.get_settings_button(CardCatalogue.RUNS_WORDS[RuleBlock.RUNS_TIMES]).pressed.emit()
	await wait_process_frames(2)
	for count in range(RuleBlock.REPEAT_MIN, RuleBlock.REPEAT_MAX + 1):
		var button := screen.get_settings_button(str(count))
		assert_gte(button.size.x, 44.0, str(count))
		assert_gte(button.size.y, 44.0, str(count))
	# The slot, the explanation's button and the saved programs' controls too (push review).
	for slot in screen.get_slots():
		assert_gte(slot.size.y, 44.0, "the slot")
	screen.get_rule_cards()[0].half_tapped.emit(0, RuleCard.HALF_DO)
	screen.get_pieces()[0].tapped.emit()
	await wait_process_frames(2)
	assert_gte(screen.get_put_in_button().size.y, 44.0, "Put it in")
	screen.open_programs()
	await wait_process_frames(2)
	for label in ["Back", "Save as new"]:
		assert_gte(screen.get_settings_button(label).size.y, 44.0, label)


# U6: two blocks, seven plain rules: both heads, all seven and block 1's slot show.
func test_seven_rules_in_two_blocks_show_without_scrolling() -> void:
	var game_root := _game_root()
	var book: RuleBook = game_root._rule_book
	book.restore(RuleBook.new())
	for count in 4:
		book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	var second := book.add_block()
	for count in 3:
		book.add_to_block(second, Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	var screen := _open(game_root)
	await wait_process_frames(3)
	var visible_area := screen._program_scroll.get_global_rect()
	for control in screen.get_heads() + screen.get_rule_cards():
		assert_lte(control.get_global_rect().end.y, visible_area.end.y + 0.5, control.name)
	assert_lte(screen.get_slots()[0].get_global_rect().end.y, visible_area.end.y + 0.5, "slot 1")
	# With five of them joined, their cards are taller: at least six rules still show.
	for index in [1, 2, 3, 5, 6]:
		book.get_rules()[index].otherwise = true
	screen._refresh()
	await wait_process_frames(3)
	for card in screen.get_rule_cards().slice(0, 6):
		assert_lte(card.get_global_rect().end.y, visible_area.end.y + 0.5, "joined %d" % card.index)


# U12: the owner's "new" badge shows the first time its cards are offered, then goes.
func test_a_new_card_is_badged_until_its_half_is_offered() -> void:
	var game_root := _game_root()
	var screen := _open(game_root)
	var seen := []
	screen.cards_seen.connect(func(keys: Array[String]): seen.append_array(keys))
	screen.set_new_cards([Rule.CONDITION_BEEN_HERE] as Array[String])
	screen.get_rule_cards()[0].half_tapped.emit(0, RuleCard.HALF_DO)
	assert_false(screen.is_badged(Rule.CONDITION_BEEN_HERE), "not among the Do cards")
	screen.get_rule_cards()[0].half_tapped.emit(0, RuleCard.HALF_WHEN)
	assert_true(screen.is_badged(Rule.CONDITION_BEEN_HERE))
	assert_eq(seen, [Rule.CONDITION_BEEN_HERE], "and now counts as seen")
	screen.get_rule_cards()[1].half_tapped.emit(1, RuleCard.HALF_DO)
	screen.get_rule_cards()[1].half_tapped.emit(1, RuleCard.HALF_WHEN)
	assert_false(screen.is_badged(Rule.CONDITION_BEEN_HERE), "gone the next time")


# U23: save as new, change, load back by name; the name shows on top.
func test_a_saved_program_loads_back_by_name() -> void:
	var game_root := _game_root(PROGRAMS)
	var screen := _open(game_root)
	screen.open_programs()
	screen.get_settings_button("Save as new").pressed.emit()
	assert_eq(screen.get_name_field().text, "Program 1", "the default name")
	screen.get_name_field().text = "Fox"
	screen._finish_naming()
	assert_eq(screen.get_name_text(), "Fox")
	var saved: RuleBook = game_root._rule_book.copy()
	screen.get_toggles()[0].pressed.emit()
	assert_eq(screen.get_name_text(), "Fox · changed")
	screen.open_programs()
	screen.get_settings_button("Load Fox").pressed.emit()
	assert_true(game_root._rule_book.same_as(saved), "the saved program came back")
	assert_eq(screen.get_name_text(), "Fox")
	screen.undo()
	assert_eq(screen.get_name_text(), "Fox · changed", "undo brings back the changed one")


func test_a_taken_name_is_refused_and_esc_cancels_typing() -> void:
	var game_root := _game_root(PROGRAMS)
	var screen := _open(game_root)
	screen.open_programs()
	screen.get_settings_button("Save as new").pressed.emit()
	screen._finish_naming()
	screen.get_settings_button("Save as new").pressed.emit()
	screen.get_name_field().text = "program 1"
	screen._finish_naming()
	assert_not_null(screen.get_name_field(), "still typing")
	assert_true(screen.get_choices_text().contains(ProgramLibrary.NAME_TAKEN % "program 1"))
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_null(screen.get_name_field(), "Esc cancelled the name")
	assert_true(screen.is_programs_open(), "and kept the list open")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_false(screen.is_programs_open(), "the next Esc closes it")


# U25 (`ADR-0045`): the panel names the program as the editor does, and "Switch" loads a
# saved program that undo can take back.
func test_the_panel_names_the_program_and_switches_it() -> void:
	var game_root := _game_root(PROGRAMS)
	var panel: RulePanel = game_root._rule_panel
	assert_eq(panel.get_program_name(), "Program: not saved")
	assert_true(panel._switch_button.disabled, "nothing saved yet")
	var screen := _open(game_root)
	screen.open_programs()
	screen.get_settings_button("Save as new").pressed.emit()
	screen.get_name_field().text = "Fox"
	screen._finish_naming()
	var fox: RuleBook = game_root._rule_book.copy()
	assert_eq(panel.get_program_name(), "Program: Fox", "the panel follows a save")
	screen.get_toggles()[0].pressed.emit()
	assert_eq(panel.get_program_name(), "Program: Fox · changed", "and an edit")
	screen.open_programs()
	screen.get_settings_button("Save as new").pressed.emit()
	screen.get_name_field().text = "Owl"
	screen._finish_naming()
	screen.done_pressed.emit()
	assert_false(panel._switch_button.disabled)
	assert_eq(panel._saved_programs.size(), 2)
	panel.open_switch_list()
	assert_eq(panel.get_switch_list().item_count, 2, "Fox and Owl")
	panel.get_switch_list().id_pressed.emit(0)
	assert_true(game_root._rule_book.same_as(fox), "Fox is loaded")
	assert_eq(panel.get_program_name(), "Program: Fox")
	assert_eq(panel.get_note(), game_root.SWITCHED_NOTE)
	# Key 1 is an edit like any other (design review 2026-12-20, finding 2).
	game_root._unhandled_key_input(_key(KEY_1))
	assert_eq(panel.get_program_name(), "Program: Fox · changed")
	game_root._rule_panel.set_editing(true)
	screen._undo_button.pressed.emit()
	assert_eq(panel.get_program_name(), "Program: Fox", "the first undo takes back key 1")
	screen._undo_button.pressed.emit()
	assert_eq(panel.get_program_name(), "Program: Owl", "the second takes back the switch")


func test_a_switch_is_refused_while_a_go_plays() -> void:
	var game_root := _game_root(PROGRAMS)
	var library: ProgramLibrary = game_root._program_library
	var other := RuleBook.new()
	other.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	var id := library.save_new("Owl", other)
	game_root._refresh_program_row()
	game_root._rule_panel.set_locked(true)
	game_root._rule_panel.program_chosen.emit(id)
	assert_false(game_root._rule_book.same_as(library.load_program(id)), "not loaded")
	game_root._rule_panel.set_locked(false)


## A program that moves from any start and keeps rolling the dice: until stuck, pick a way at
## a crossroads, take the one way on.
func _rolling_walker(game_root: Node2D) -> RuleBook:
	var book: RuleBook = game_root._rule_book
	book.restore(RuleBook.new())
	book.set_block_runs(0, RuleBlock.RUNS_UNTIL_STUCK)
	book.add(Rule.new(Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY))
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	return book


## The real play's state, to compare before and after a test.
func _real_state(game_root: Node2D) -> String:
	var play: ManualPlay = game_root._manual_play
	var at := play.get_current_position()
	return JSON.stringify(
		[
			at.x,
			at.y,
			play.get_facing(),
			play.get_chalk(),
			play.get_crumbs(),
			play.get_events().size()
		]
	)


# Esc during a test Go: the Go ends after the pass playing now, exactly one pass for a
# Repeat ×20 that would otherwise run twenty; editing waits meanwhile; R and the arrows
# never reach the maze while the editor is open.
func test_a_test_go_locks_editing_and_esc_stops_it_first() -> void:
	var game_root := _game_root()
	game_root.rule_seconds_per_step = 0.05
	game_root._rule_book.set_repeat(20)
	var screen := _open(game_root)
	screen.open_test()
	var test := screen.get_test()
	test.go()
	assert_true(test.is_running())
	assert_false(game_root._program_editor.toggle(0), "editing is locked")
	screen.get_rule_cards()[0].half_tapped.emit(0, RuleCard.HALF_WHEN)
	assert_true(screen.is_test_shown(), "a tap cannot hide the running test")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_eq(test.get_note(), TestMaze.STOPPED_NOTE)
	assert_true(screen.visible, "Esc stopped the test, not the screen")
	assert_true(screen._done_button.disabled, "Done waits for the test")
	var real_state := _real_state(game_root)
	game_root._on_restart_requested()
	game_root._on_move_attempted(Vector2i.RIGHT)
	assert_eq(_real_state(game_root), real_state, "R and arrows wait")
	while test.is_running():
		await wait_process_frames(1)
	var passes := test._play.get_events().filter(
		func(event: RunEvent) -> bool: return event.kind == RunEvent.KIND_PASS_STARTED
	)
	assert_eq(passes.size(), 1, "one pass of twenty")
	assert_true(game_root._program_editor.toggle(0), "unlocked after it")


# The push review of 2026-12-20: a finished Go is not running, so a block added after it is
# not "left", and Esc reaches the editor instead of the maze.
func test_after_a_finished_go_esc_reaches_the_editor() -> void:
	var game_root := _game_root()
	game_root.rule_seconds_per_step = 0.0
	game_root._on_go_requested()
	await wait_process_frames(2)
	var screen := _open(game_root)
	screen.get_new_block_button().pressed.emit()
	assert_false(game_root._manual_play.has_passes_left())
	assert_true(game_root._program_editor.get_selection_kind() == ProgramEditor.SELECT_BLOCK)
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_eq(
		game_root._program_editor.get_selection_kind(), ProgramEditor.SELECT_NONE, "Esc let go"
	)


func test_a_failed_save_says_so_and_keeps_the_name() -> void:
	var game_root := _game_root(PROGRAMS)
	var screen := _open(game_root)
	screen.open_programs()
	screen.get_settings_button("Save as new").pressed.emit()
	screen.get_name_field().text = "Fox"
	# A file where the saved folder should be makes every save fail.
	var saved := ProjectSettings.globalize_path(PROGRAMS.path_join(ProgramLibrary.SAVED_FOLDER))
	DirAccess.remove_absolute(saved)
	var blocker := FileAccess.open(
		PROGRAMS.path_join(ProgramLibrary.SAVED_FOLDER), FileAccess.WRITE
	)
	blocker.close()
	screen._finish_naming()
	assert_push_error("cannot write")
	assert_true(screen.get_choices_text().contains(EditorScreen.SAVE_FAILED_NOTE))
	assert_eq(screen.get_name_field().text, "Fox", "what she typed stays")
	DirAccess.remove_absolute(saved)


# The owner, 2026-12-20: name and save from the top bar, next to "Done". An unsaved program
# is saved under the name typed; a saved one is renamed; "Save" saves changes at once and
# reads "Saved" when there is nothing to save; a taken name is refused; Esc cancels.
func test_name_and_save_from_the_top_bar() -> void:
	var game_root := _game_root(PROGRAMS)
	var screen := _open(game_root)
	var library: ProgramLibrary = game_root._program_library
	assert_eq(screen.get_save_button().text, EditorScreen.SAVE_TEXT)
	screen.get_save_button().pressed.emit()
	assert_true(screen.is_top_naming(), "Save on an unsaved program asks for its name")
	assert_eq(screen.get_top_field().text, "Program 1", "the default name")
	screen.get_top_field().text = "Fox"
	screen.get_top_field().text_submitted.emit("Fox")
	assert_false(screen.is_top_naming())
	assert_eq(screen.get_name_text(), "Fox")
	assert_eq(library.list().size(), 1)
	assert_eq(game_root._rule_panel.get_program_name(), "Program: Fox", "the panel follows")
	assert_eq(screen.get_save_button().text, EditorScreen.SAVED_TEXT)
	assert_true(screen.get_save_button().disabled, "nothing to save")
	screen.get_toggles()[0].pressed.emit()
	assert_eq(screen.get_name_text(), "Fox · changed")
	assert_false(screen.get_save_button().disabled)
	screen.get_save_button().pressed.emit()
	assert_eq(screen.get_name_text(), "Fox", "saved at once")
	assert_true(library.load_program(game_root._rule_book.saved_id).same_as(game_root._rule_book))
	screen.get_name_button().pressed.emit()
	assert_eq(screen.get_top_field().text, "Fox", "a saved program's name to change")
	screen.get_top_field().text = "Owl"
	screen.finish_top_naming()
	assert_eq(screen.get_name_text(), "Owl")
	assert_eq(library.list().size(), 1, "renamed, not copied")
	library.save_new("Bee", RuleBook.new())
	screen.get_name_button().pressed.emit()
	screen.get_top_field().text = "bee"
	screen.finish_top_naming()
	assert_true(screen.is_top_naming(), "a taken name keeps the field open")
	assert_eq(screen.get_note(), ProgramLibrary.NAME_TAKEN % "bee")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_false(screen.is_top_naming(), "Esc cancels")
	assert_eq(screen.get_name_text(), "Owl")


# The owner, 2026-12-20: the Test tab sets the speed too; it is the game's one speed, and
# - and + work on the editor screen.
func test_the_test_tab_sets_the_speed() -> void:
	var game_root := _game_root()
	var screen := _open(game_root)
	screen.open_test()
	var test := screen.get_test()
	var start: int = game_root._speed_index
	assert_eq(test.get_speed_text(), game_root._speed_label.text)
	test._faster_button.pressed.emit()
	assert_eq(game_root._speed_index, start + 1, "faster")
	assert_eq(test.get_speed_text(), game_root._speed_label.text, "the same words")
	game_root._unhandled_key_input(_key(KEY_MINUS))
	assert_eq(game_root._speed_index, start, "the - key, on the editor screen")
	assert_eq(test.get_speed_text(), game_root._speed_label.text)


## The pass starts of the test's current run, from its last start or restart.
func _passes_run(test: TestMaze) -> int:
	var count := 0
	for event in test._play.get_events():
		if event.kind == RunEvent.KIND_RUN_STARTED:
			count = 0
		elif event.kind == RunEvent.KIND_PASS_STARTED:
			count += 1
	return count


## What the cards should show after the last round: each rule's check in that round's events.
func _round_checks(test: TestMaze, screen: EditorScreen) -> Array[String]:
	var checks: Array[String] = []
	for card in screen.get_rule_cards():
		checks.append(RuleCard.CHECK_NONE)
	for event in test._play.get_events():
		if event.kind == RunEvent.KIND_PASS_STARTED:
			for index in checks.size():
				checks[index] = RuleCard.CHECK_NONE
		elif event.kind == RunEvent.KIND_RULE_CHECKED:
			var fields := event.get_fields()
			checks[fields["rule"] - 1] = RuleCard.CHECK_YES if fields["held"] else RuleCard.CHECK_NO
		elif event.kind == RunEvent.KIND_RULE_SKIPPED:
			checks[event.get_fields()["rule"] - 1] = RuleCard.CHECK_SKIPPED
	return checks


## The cards' checks on the editor screen, in order.
func _shown(screen: EditorScreen) -> Array[String]:
	var checks: Array[String] = []
	for card in screen.get_rule_cards():
		checks.append(card.get_check())
	return checks


## The lines of every telemetry file in `directory` that tell of play: starts, moves, ends.
func _play_telemetry(directory: String) -> Array[String]:
	var lines: Array[String] = []
	var absolute := ProjectSettings.globalize_path(directory)
	if not DirAccess.dir_exists_absolute(absolute):
		return lines
	for file in DirAccess.get_files_at(absolute):
		for line in FileAccess.get_file_as_string(directory.path_join(file)).split("\n"):
			for name in ["level_start", "manual_move", "auto_move", "level_win", "level_fail"]:
				if line.contains('"event_name":"%s"' % name):
					lines.append(line)
	return lines


# U24 (`ADR-0045`): the Test tab runs the program on its own copy of the maze. The maze's
# hero, facing, chalk, crumbs, events, dice and telemetry are as they were: its next Go
# matches a twin that never tested. Seed 1 rolls 0, then 1, so one stolen roll would show;
# the real maze starts with chalk, so clearing it would show (push reviews, 2026-12-20).
func test_the_test_tab_runs_on_its_own_copy() -> void:
	var telemetry := "user://test_editor_telemetry"
	var absolute := ProjectSettings.globalize_path(telemetry)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute(absolute.path_join(file))
	var roots: Array[Node2D] = [_game_root(), _game_root()]
	for root in roots:
		root.rule_seconds_per_step = 0.0
		root._maze_seed = 1
		root._manual_play.set_random_seed(1)
		# Chalk on the start (a crossroads), made by a real Go, then the rolling walker.
		var book: RuleBook = root._rule_book
		book.restore(RuleBook.new())
		book.add(Rule.new(Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_CHALK_HERE))
		root._manual_play.run_rules()
		_rolling_walker(root)
	var game_root := roots[0]
	assert_eq(game_root._manual_play.get_chalk().size(), 1, "the real maze has chalk")
	game_root._telemetry = TelemetrySink.new(
		telemetry, "demo", SteadyClock.new(), UuidSource.new(), "0.1.0", "desktop"
	)
	# The sink records play: a real move, made in the twin as well (follow-up review).
	for root in roots:
		root._on_move_attempted(Vector2i.RIGHT)
		root._on_move_attempted(Vector2i.LEFT)
	var telemetry_before := _play_telemetry(telemetry)
	assert_gt(telemetry_before.size(), 0, "the isolated sink records the maze's play")
	var state_before := _real_state(game_root)
	var screen := _open(game_root)
	screen.open_test()
	assert_true(screen.is_test_shown())
	var test := screen.get_test()
	assert_true(test.get_world() == game_root._world, "the maze she came from")
	var start := test.get_hero_position()
	test.go()
	await wait_process_frames(2)
	assert_false(test.is_running())
	var moved := test.get_hero_position()
	assert_ne([moved.x, moved.y], [start.x, start.y], "the test hero moved")
	assert_true(_shown(screen).has(RuleCard.CHECK_YES), "a card shows its yes")
	assert_eq(_real_state(game_root), state_before, "the maze's play is as it was")
	assert_eq(_play_telemetry(telemetry), telemetry_before, "no play telemetry from the test")
	# After an edit lets go, the right side comes back to the Test tab, its hero where it was.
	screen.get_rule_cards()[1].half_tapped.emit(1, RuleCard.HALF_DO)
	assert_false(screen.is_test_shown())
	screen.get_pieces()[2].tapped.emit()
	screen.get_pieces()[2].tapped.emit()
	assert_true(screen.is_test_shown(), "back to the tab last shown")
	var still := test.get_hero_position()
	assert_eq([still.x, still.y], [moved.x, moved.y], "the test kept its hero")
	game_root._program_editor.undo()
	screen.done_pressed.emit()
	var runs: Array[Array] = []
	for root in roots:
		var play: ManualPlay = root._manual_play
		play.take_new_events()
		play.run_rules()
		while play.has_passes_left():
			play.run_next_pass()
		var lines: Array[String] = []
		for event in play.take_new_events():
			lines.append(event.kind + JSON.stringify(event.get_fields(), "", true))
		runs.append(lines)
	var rolls: Array = runs[0].filter(
		func(line: String) -> bool: return line.begins_with("way_picked")
	)
	assert_gt(rolls.size(), 1, "several rolls")
	assert_eq(runs[0], runs[1], "the same next Go as an untested twin")


# The last test's yes and no go with an edit and a restart, so no card shows a result it did
# not earn. The walker stops on a junction, before the exit, so results stand before each.
func test_test_results_go_with_a_change() -> void:
	var game_root := _game_root()
	game_root.rule_seconds_per_step = 0.0
	var book: RuleBook = game_root._rule_book
	book.restore(RuleBook.new())
	book.add(Rule.new(Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY))
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	var none: Array[String] = [RuleCard.CHECK_NONE, RuleCard.CHECK_NONE]
	var screen := _open(game_root)
	screen.open_test()
	var test := screen.get_test()
	test.go()
	await wait_process_frames(2)
	assert_false(test.get_note() == TestMaze.EXIT_NOTE, "it stops before the exit")
	assert_ne(_shown(screen), none, "results shown")
	game_root._program_editor.toggle(1)
	assert_eq(_shown(screen), none, "an edit clears them")
	game_root._program_editor.undo()
	test.go()
	await wait_process_frames(2)
	assert_ne(_shown(screen), none, "results shown again")
	test.restart()
	assert_eq(_shown(screen), none, "a restart clears them")


# The owner, 2026-12-20: the Step button runs one round and pauses, with the walker moving
# and its card checked each round; Go plays on; Stop ends a paused Go at once; editing waits.
func test_step_runs_one_round_at_a_time() -> void:
	var game_root := _game_root()
	game_root.rule_seconds_per_step = 0.0
	_rolling_walker(game_root)
	game_root._rule_book.set_block_runs(0, RuleBlock.RUNS_TIMES, 6)
	var screen := _open(game_root)
	screen.open_test()
	var test := screen.get_test()
	var at := test.get_hero_position()
	for round in [1, 2]:
		assert_false(test._step_button.disabled, "Step is there to press")
		test._step_button.pressed.emit()
		await wait_process_frames(2)
		assert_true(test.is_paused(), "paused after round %d" % round)
		assert_eq(_passes_run(test), round)
		var now := test.get_hero_position()
		assert_ne([now.x, now.y], [at.x, at.y], "the hero moved in round %d" % round)
		at = now
		assert_eq(_shown(screen), _round_checks(test, screen), "this round's checks, exactly")
	assert_eq(test.get_note(), TestMaze.PAUSED_NOTE)
	assert_false(game_root._program_editor.toggle(0), "editing waits while paused")
	assert_false(test._go_button.disabled)
	test._go_button.pressed.emit()
	await wait_process_frames(2)
	assert_false(test.is_running(), "Go played on to the end")
	assert_eq(_passes_run(test), 6)
	test._restart_button.pressed.emit()
	test._step_button.pressed.emit()
	await wait_process_frames(2)
	assert_false(test._stop_button.disabled)
	test._stop_button.pressed.emit()
	assert_false(test.is_running(), "Stop ends a paused Go at once")
	assert_eq(_passes_run(test), 1)
	assert_true(game_root._program_editor.toggle(0), "editing again")


# The owner, 2026-12-20: the test's run has an id and a log of its own, in a folder of its
# own; it starts with the first Go, says it is a test, names the maze, holds the program as
# the Code view prints it and every event; the maze's log is untouched; a restart is a new
# run that says "restart".
func test_the_test_run_has_its_own_log_and_id() -> void:
	var logs := "user://test_editor_runs"
	for folder in ["", "editor_test"]:
		var absolute := ProjectSettings.globalize_path(logs.path_join(folder))
		if DirAccess.dir_exists_absolute(absolute):
			for file in DirAccess.get_files_at(absolute):
				DirAccess.remove_absolute(absolute.path_join(file))
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	# A generated maze, so the header carries its seed, size, difficulty and settings version.
	game_root.level_data = load("res://src/data/levels/e1_maze_1.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = logs
	game_root.program_directory = ""
	game_root.rule_seconds_per_step = 0.0
	add_child_autofree(game_root)
	_rolling_walker(game_root)
	# A reach she chose, not the default, so the header must carry it (push review
	# 2026-12-20-d).
	game_root._maze_lab.choose_lamp(3)
	assert_eq(game_root._manual_play.get_reach(), 5)
	var maze_path: String = game_root._run_log.get_path()
	var maze_before := FileAccess.get_file_as_string(maze_path)
	var screen := _open(game_root)
	screen.open_test()
	var test := screen.get_test()
	assert_eq(test.get_run_id(), "", "opening writes nothing")
	assert_eq(test._run_label.text, TestMaze.NOT_STARTED_TEXT)
	test.go()
	await wait_process_frames(2)
	var id := test.get_run_id()
	assert_ne(id, "")
	assert_eq(test._run_label.text, TestMaze.RUN_TEXT % id)
	var path := test._run_log.get_path()
	assert_true(path.contains("/editor_test/"), "in a folder of its own")
	var lines := FileAccess.get_file_as_string(path).strip_edges().split("\n")
	var header: Dictionary = JSON.parse_string(lines[0])
	assert_eq(header["context"], TestMaze.LOG_CONTEXT)
	assert_eq(header["run_id"], id)
	assert_eq(int(header.get("reach", -1)), 5, "the reach she chose")
	assert_eq(test._play.get_reach(), 5, "and the test hero has it")
	_assert_test_header(header, "the first test run")
	var maze: Dictionary = header.duplicate()
	for key in ["context", "run_id", "kind"]:
		maze.erase(key)
	assert_true(maze.has("maze_cols"), "a generated maze's size")
	assert_eq(
		JSON.stringify(maze, "", true),
		# Through JSON both ways, so whole numbers compare as the file reads them.
		JSON.stringify(JSON.parse_string(JSON.stringify(game_root._run_header())), "", true),
		"every field that replays the maze"
	)
	# The run's start and the lamp's first light (block 4.32), the program as the Code view
	# prints it, then every other event.
	var events := test._play.get_events()
	assert_eq(events[1].kind, RunEvent.KIND_MAP_GREW)
	var expected: Array[String] = [events[0].to_json(), events[1].to_json()]
	expected.append(
		JSON.stringify({"kind": "program", "code": game_root._rule_book.to_python()}, "", true)
	)
	for event in events.slice(2):
		expected.append(event.to_json())
	assert_eq(Array(lines.slice(1)), expected, "the program, then every event of the run")
	assert_eq(FileAccess.get_file_as_string(maze_path), maze_before, "the maze's log is untouched")
	test.restart()
	test.go()
	await wait_process_frames(2)
	assert_ne(test.get_run_id(), id, "a restart is a new run")
	var restart_lines := FileAccess.get_file_as_string(test._run_log.get_path()).split("\n")
	assert_true(restart_lines[1].contains('"entry":"restart"'), "and says restart")
	_assert_test_header(JSON.parse_string(restart_lines[0]), "the restart")
	# A new test maze keeps the reach, in the hero and in its log (push review 2026-12-20-d).
	test.new_maze()
	assert_eq(test._play.get_reach(), 5, "New maze keeps the reach")
	test.go()
	await wait_process_frames(2)
	var fresh: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(test._run_log.get_path()).split("\n")[0]
	)
	assert_eq(int(fresh.get("reach", -1)), 5, "and its log says so")
	_assert_test_header(fresh, "the new maze")


## The keys every Test-tab log header on a generated maze has, written out here rather than
## taken from the game's own header code (push review 2026-12-20-d follow-up).
const TEST_HEADER_KEYS := [
	"context",
	"kind",
	"level_id",
	"maze_cols",
	"maze_difficulty",
	"maze_rows",
	"maze_seed",
	"maze_version",
	"reach",
	"run_id",
]


func _assert_test_header(header: Dictionary, which: String) -> void:
	var keys := header.keys()
	keys.sort()
	assert_eq(keys, TEST_HEADER_KEYS, "%s: the header's keys" % which)
	assert_eq(int(header.get("reach", -1)), 5, "%s: the reach she chose" % which)


# Push review, 2026-12-20: the name field belongs to the program it was opened for; a load
# meanwhile cancels it, and a test Go holds it.
func test_the_name_field_keeps_to_its_program() -> void:
	var game_root := _game_root(PROGRAMS)
	var library: ProgramLibrary = game_root._program_library
	var fox := RuleBook.new()
	fox.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	var fox_id := library.save_new("Fox", fox)
	var owl_id := library.save_new("Owl", RuleBook.new())
	var screen := _open(game_root)
	game_root._program_editor.load_program(library.load_program(fox_id))
	screen.start_top_naming()
	screen.get_top_field().text = "Bee"
	game_root._program_editor.load_program(library.load_program(owl_id))
	assert_false(screen.is_top_naming(), "the load cancelled the field")
	screen.finish_top_naming()
	assert_eq(library.name_of(owl_id), "Owl", "Owl kept its name")
	assert_eq(library.name_of(fox_id), "Fox")
	game_root.rule_seconds_per_step = 0.05
	game_root._rule_book.set_repeat(5)
	screen.start_top_naming()
	screen.open_test()
	screen.get_test().step()
	screen.get_top_field().text = "Bee"
	screen.finish_top_naming()
	assert_eq(library.name_of(owl_id), "Owl", "Enter waits for the test")
	assert_false(screen.get_top_field().editable)
	screen.get_test().stop()
	while screen.get_test().is_running():
		await wait_process_frames(1)
	# Done drops a name being typed; reopening shows the name, not the field.
	screen.start_top_naming()
	screen.get_top_field().text = "Bee"
	screen.done_pressed.emit()
	game_root._rule_panel.set_editing(true)
	assert_false(screen.is_top_naming(), "the field closed with the screen")
	assert_eq(library.name_of(owl_id), "Owl")
	# Undo brings back another program, saved or not: the field goes too.
	screen.start_top_naming()
	game_root._program_editor.undo()
	assert_false(screen.is_top_naming(), "an undo cancels it")
	# "Save as new" makes it another program: the field goes too (push review 2026-12-20-d).
	screen.start_top_naming()
	screen.get_top_field().text = "Bee"
	screen.open_programs()
	screen._start_naming(EditorScreen.NAMING_NEW)
	screen.get_name_field().text = "Ant"
	screen._finish_naming()
	assert_ne(game_root._rule_book.saved_id, owl_id, "saved as a new program")
	assert_false(screen.is_top_naming(), "Save as new cancels it")
	screen.finish_top_naming()
	assert_eq(library.name_of(game_root._rule_book.saved_id), "Ant", "Bee never lands")
