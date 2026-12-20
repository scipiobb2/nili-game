extends SceneTree
## Drives the real game window through the editor play check
## (`game/tests/visual/play-check-editor.md`): the card box and picture-card editing by
## drag and by tap (`ADR-0023`, `ADR-0041`), the selected rule, a new rule and undo, the
## loop and "otherwise" cards (`ADR-0021`), the Go queue and Esc (block 4.1t), the map
## editor's arrow keys (4.1s) and the win screen's keys (4.1r). Mouse and keys go through
## Godot's input pipeline, as a player's would; it saves a screenshot at each step and
## prints the program after each edit.
##
## Run from the repository root:
##     ~/.local/bin/godot --path game --resolution 1600x900 \
##         --script res://tests/visual/play_check_editor_driver.gd -- <output folder>

## Below this frame rate the steps' timing no longer holds (a hidden or covered window is
## throttled, once to 1 fps), so the check refuses rather than report a false result.
const MIN_FPS := 20.0
## How long it waits for the window to come forward before it refuses.
const FPS_WAIT_SECONDS := 30.0
const PROGRAMS := "user://play_check_programs"

var _out := ""
var _game: Node
## The last pointer position sent, so each motion event carries its distance: Godot starts
## a drag only once the summed distance passes its threshold.
var _pointer := Vector2.ZERO


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("play_check_editor")
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	var rules_driver = load("res://tests/visual/play_check_driver.gd").new()
	_game = load("res://src/views/game_root.tscn").instantiate()
	_game.level_data = rules_driver._check_level()
	_game.telemetry_enabled = false
	_game.progress_directory = "user://test_progress"
	_game.run_log_directory = ""
	# Saved programs go to a folder of the check's own, emptied first (`ADR-0044`).
	var saved := ProjectSettings.globalize_path(PROGRAMS.path_join(ProgramLibrary.SAVED_FOLDER))
	if DirAccess.dir_exists_absolute(saved):
		for file in DirAccess.get_files_at(saved):
			DirAccess.remove_absolute(saved.path_join(file))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRAMS.path_join("current.json")))
	_game.program_directory = PROGRAMS
	root.add_child(_game)
	await _settle(1.2)
	# A window that opened behind another is throttled until it is brought forward: wait
	# for it, then start, so nobody has to race the first second.
	var waited := 0.0
	if Engine.get_frames_per_second() < MIN_FPS:
		print("WAITING for the game window to be in front (up to %d s)" % FPS_WAIT_SECONDS)
	while Engine.get_frames_per_second() < MIN_FPS and waited < FPS_WAIT_SECONDS:
		await _settle(0.5)
		waited += 0.5
	await _settle(1.0)
	var fps := Engine.get_frames_per_second()
	if fps < MIN_FPS:
		print("PLAY CHECK REFUSED: %d fps; keep the game window visible and rerun" % fps)
		quit(1)
		return
	var panel: RulePanel = _game._rule_panel

	# A Go with no rule on still shows it ran (`ADR-0026`).
	await _key(KEY_SPACE)
	await _settle(0.2)
	print("NO RULES '%s' strip '%s'" % [panel.get_note(), _game._log_strip.describe()])
	await _shot("00-go-no-rules")
	_game._on_restart_requested()
	# The two-line hint would push rule 3 below the scrolling list's edge, where the later
	# drags cannot reach it; clear it so they start from the layout they were written for.
	panel.set_note("")

	# The editor screen (`ADR-0043`, `ADR-0044`): "Edit rules" opens it over everything.
	var screen: EditorScreen = _game._editor_screen
	screen.set_new_cards([Rule.ACTION_CHALK_HERE] as Array[String])
	await _click(panel._edit_button)
	await _settle(0.3)
	_print_rules("START")
	await _shot("01-editor-open")
	# The Test tab (`ADR-0045`): the maze she came from on a play of its own; the walker on.
	_game._rule_book.get_rules()[1].enabled = true
	screen._refresh()
	await _click(screen._test_button)
	await _settle(0.3)
	var test_start: GridPos = screen.get_test().get_hero_position()
	var real_before: GridPos = _game.get_current_grid_position()
	await _click(screen.get_test()._go_button)
	await _settle(0.5)
	await _shot("01b-test-running")
	while screen.get_test().is_running():
		await _settle(0.2)
	var real: GridPos = _game.get_current_grid_position()
	var tested: GridPos = screen.get_test().get_hero_position()
	print("TEST REAL HERO UNMOVED %s" % (real.x == real_before.x and real.y == real_before.y))
	print("TEST HERO MOVED %s" % (tested.x != test_start.x or tested.y != test_start.y))
	await _shot("01c-test-done")
	_game._rule_book.get_rules()[1].enabled = false
	screen._refresh()
	await _click(screen.get_settings_button("tab code"))
	# Block 4.33: tap rule 2's When half: the When cards by section, "exit known" under
	# Memory with its sentence.
	await _click_half(screen.get_rule_cards()[1], RuleCard.HALF_WHEN)
	var offered := screen.get_pieces().map(func(piece: RulePiece): return piece.key)
	print(
		(
			"WHEN CARDS %s exit_known=%s"
			% [_piece_kinds(screen), offered.has(Rule.CONDITION_EXIT_KNOWN)]
		)
	)
	await _shot("01d-when-half-selected")
	# Tap rule 2's Do half: only the Do cards show, by section; chalk carries "new".
	await _click_half(screen.get_rule_cards()[1], RuleCard.HALF_DO)
	print("DO CARDS %s new=%s" % [_piece_kinds(screen), screen.is_badged(Rule.ACTION_CHALK_HERE)])
	await _shot("02-do-half-selected")
	# A tap shows the card; a second tap puts it in (`ADR-0044` point 1).
	await _click(_screen_piece(screen, Rule.ACTION_TURN_BACK))
	print("LOOKING %s placed=%s" % [screen.get_put_in_button() != null, _rule_text(1)])
	await _shot("03-explanation")
	await _click(_screen_piece(screen, Rule.ACTION_TURN_BACK))
	_print_rules("TAPPED TWICE")
	# A drag skips the box: the "been here" card dropped on rule 3 fills its When half.
	await _click_half(screen.get_rule_cards()[0], RuleCard.HALF_WHEN)
	await _drag(_screen_piece(screen, Rule.CONDITION_BEEN_HERE), screen.get_rule_cards()[2])
	_print_rules("PIECE DRAGGED")
	await _drag(screen.get_rule_cards()[2], screen.get_rule_cards()[0])
	_print_rules("RULE DRAGGED")
	await _shot("04-rule-dragged")
	await _click(screen.get_numbers()[0])
	await _shot("05-rule-settings")
	await _click(screen.get_numbers()[0])
	# A new rule from the slot: When, then Do; then undo with Ctrl+Z.
	await _click(screen.get_slots()[0])
	await _click(_screen_piece(screen, Rule.CONDITION_LEADS_NOWHERE))
	await _click(_screen_piece(screen, Rule.CONDITION_LEADS_NOWHERE))
	_print_rules("NEW RULE")
	print("NEXT HALF %s" % screen.get_rule_cards()[3].get_selected_half())
	await _shot("06-new-rule-do-next")
	await _key(KEY_Z, false, true)
	_print_rules("UNDONE")
	await _key(KEY_ESCAPE)
	print("ESC LETS GO %s" % _editor_selection())

	# A known program for the rest: rule 3 is the walker, the only rule on.
	_game._rule_book.restore(RuleBook.starter())
	_game._rule_book.get_rules()[2].condition = Rule.CONDITION_ONE_WAY_ON
	_game._rule_book.get_rules()[2].action = Rule.ACTION_TAKE_THAT_WAY
	_game._rule_book.get_rules()[2].enabled = true
	screen._refresh()
	panel.refresh()
	# Block 1 repeats 4 times, with the real head, "Repeat N times" and 4 in its grid.
	await _click(screen.get_heads()[0])
	await _click(screen.get_settings_button(CardCatalogue.RUNS_WORDS[RuleBlock.RUNS_TIMES]))
	await _click(screen.get_settings_button("4"))
	await _settle(0.2)
	await _shot("07-block-count")
	await _click(screen.get_heads()[0])
	await _click(_done_button(screen))
	_game._on_restart_requested()
	await _settle(0.1)
	await _key(KEY_SPACE)
	# Each pass plays three steps of 0.35 s at 1x (its start, the check, the move): pass 2
	# runs from about 1.05 s to 2.1 s.
	await _settle(1.55)
	print("REPEAT MID '%s'" % panel.get_repeat_text())
	await _shot("08-repeat-pass-2")
	await _settle(4.0)
	panel.set_view("code")
	await _settle(0.1)
	await _shot("08b-repeat-code")
	panel.set_view(RuleCard.VIEW_PICTURES)

	# Two blocks: block 1 Repeat ×2, block 2 until stuck with the walker moved into it.
	await _click(panel._edit_button)
	await _settle(0.2)
	await _click(screen.get_heads()[0])
	await _click(screen.get_settings_button("2"))
	await _click(screen.get_new_block_button())
	await _click(screen.get_settings_button(CardCatalogue.RUNS_WORDS[RuleBlock.RUNS_UNTIL_STUCK]))
	await _click(screen.get_numbers()[2])
	await _click(screen.get_settings_button("Block 2: repeat until stuck"))
	await _settle(0.2)
	_print_blocks("TWO BLOCKS")
	await _shot("08c-two-blocks-edit")
	await _click(_done_button(screen))
	_game._on_restart_requested()
	await _settle(0.1)
	await _key(KEY_SPACE)
	# Wait for block 2's second round, not a fixed time: a block's start is a playback step
	# of its own since the push review of 2026-12-20. At most 6 seconds.
	var round_waited := 0.0
	while not panel.get_repeat_text().ends_with("round 2") and round_waited < 6.0:
		await _settle(0.05)
		round_waited += 0.05
	print("BLOCK 2 RUNNING '%s'" % panel.get_repeat_text())
	await _shot("08d-two-blocks-running")
	await _settle(6.0)
	var at: GridPos = _game.get_current_grid_position()
	print("UNTIL STUCK at %d,%d" % [at.x, at.y])

	# Saved programs: "Save as new" with a typed name, shown on top.
	await _click(panel._edit_button)
	await _settle(0.2)
	await _click(screen._programs_button)
	await _click(screen.get_settings_button("Save as new"))
	await _settle(0.1)
	await _shot("08e-programs-naming")
	await _click(screen.get_settings_button("Save name"))
	await _settle(0.2)
	await _click(screen.get_settings_button("Back"))
	await _click(_done_button(screen))
	print("SCREEN CLOSED %s" % (not screen.visible))
	# The program's name and "Switch" beside the maze (`ADR-0045` point 3).
	print("PANEL '%s'" % panel.get_program_name())
	await _click(panel._switch_button)
	await _settle(0.3)
	await _shot("08g-panel-switch-list")
	panel.get_switch_list().hide()

	# Back to one block for the rest.
	_game._rule_book.restore(RuleBook.starter())
	_game._rule_book.get_rules()[2].condition = Rule.CONDITION_ONE_WAY_ON
	_game._rule_book.get_rules()[2].action = Rule.ACTION_TAKE_THAT_WAY
	_game._rule_book.get_rules()[2].enabled = true
	panel.refresh()

	# An "otherwise" chain: the walker first, then "dead end: turn back" switched on and
	# joined to it with the real "otherwise" card. The walker holds, so rule 2 is skipped.
	panel.move_rule(2, -1)
	panel.move_rule(1, -1)
	panel.toggle_rule(1)
	panel.set_otherwise(1, true)
	_game._on_restart_requested()
	await _settle(0.1)
	await _key(KEY_SPACE)
	await _settle(2.0)
	print("CHAIN %s,%s" % [panel.get_check(1), panel.get_check(2)])
	await _shot("08f-otherwise-skipped")
	panel.set_otherwise(1, false)
	_game._on_restart_requested()
	await _settle(0.1)
	# Five quick presses: the first runs a pass, four wait. Held Space is timed by the clock,
	# so its count varies by frame; its pace is covered by an automated test.
	for press in 5:
		await _key(KEY_SPACE)
	print("QUEUE '%s'" % panel.get_queue_text())
	await _shot("09-queue-held")
	await _key(KEY_ESCAPE)
	await _settle(0.2)
	print("ESC '%s'" % panel.get_note())
	await _shot("10-queue-esc")
	await _settle(2.0)

	_game._on_restart_requested()
	for direction in [KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT]:
		await _key(direction)
	for direction in [KEY_RIGHT, KEY_RIGHT, KEY_DOWN, KEY_DOWN]:
		await _key(direction)
	await _settle(0.3)
	var list: ItemList = _game._map_editor._list
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_UP)
	await _key(KEY_DOWN, true)
	print("MAP SELECTED %s" % [Array(list.get_selected_items())])
	await _shot("11-map-list-stepped")
	_game._give_map_to_bear()
	await _settle(8.0)
	await _shot("12-win-screen")
	await _key(KEY_SPACE)
	await _settle(0.2)
	print("WIN AFTER SPACE visible=%s" % _game.get_node("HUD/WinOverlay").visible)
	await _key(KEY_ENTER)
	await _settle(0.3)
	var hero: GridPos = _game.get_current_grid_position()
	print(
		(
			"EDITOR CHECK DONE overlay=%s hero=%d,%d"
			% [_game.get_node("HUD/WinOverlay").visible, hero.x, hero.y]
		)
	)
	quit()


## Clicks the middle of `which` half of a rule card on the editor screen.
func _click_half(card: ScreenRuleCard, which: String) -> void:
	var rect := card.half_rect(which)
	var at := card.get_global_transform() * rect.get_center()
	await _motion(at, false)
	await _button(at, true)
	await _button(at, false)
	await _settle(0.1)


func _screen_piece(screen: EditorScreen, key: String) -> Control:
	for piece in screen.get_pieces():
		if piece.key == key:
			return piece
	return null


func _piece_kinds(screen: EditorScreen) -> String:
	var kinds := {}
	for piece in screen.get_pieces():
		kinds[piece.kind] = true
	return ",".join(kinds.keys())


func _done_button(screen: EditorScreen) -> Button:
	for button in screen.find_children("*", "Button", true, false):
		if (button as Button).text == "Done":
			return button
	return null


func _editor_selection() -> String:
	return _game._program_editor.get_selection_kind()


func _rule_text(index: int) -> String:
	var rule: Rule = _game._rule_book.get_rules()[index]
	return "%s:%s" % [rule.condition, rule.action]


func _print_blocks(label: String) -> void:
	var parts: Array[String] = []
	for block in _game._rule_book.get_blocks():
		parts.append("%s[%d]" % [block.describe(), block.rules.size()])
	print("%s %s" % [label, ", ".join(parts)])


## The rounds of the last loop run, from the core's events since the last restart.
func _pass_count() -> int:
	var count := 0
	for event in _game._manual_play.get_events():
		if event.kind == RunEvent.KIND_RUN_STARTED:
			count = 0
		elif event.kind == RunEvent.KIND_PASS_STARTED:
			count += 1
	return count


func _print_rules(label: String) -> void:
	var parts: Array[String] = []
	for rule in _game._rule_book.get_rules():
		parts.append("%s:%s" % [rule.condition, rule.action])
	print("%s %s" % [label, ", ".join(parts)])


func _drag(from: Control, to: Control) -> void:
	var start := from.get_global_rect().get_center()
	var end := to.get_global_rect().get_center()
	await _motion(start, false)
	await _button(start, true)
	for step in range(1, 11):
		await _motion(start.lerp(end, step / 10.0), true)
	await _button(end, false)
	await _settle(0.1)


func _click(target: Control) -> void:
	var at := target.get_global_rect().get_center()
	await _motion(at, false)
	await _button(at, true)
	await _button(at, false)
	await _settle(0.1)


func _button(at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.position = at
	event.global_position = at
	root.push_input(event, true)
	await process_frame


func _motion(at: Vector2, held: bool) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = at - _pointer
	_pointer = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	event.position = at
	event.global_position = at
	root.push_input(event, true)
	await process_frame


func _key(keycode: Key, shift := false, ctrl := false) -> void:
	await _send_key(keycode, true, shift, ctrl)
	await _send_key(keycode, false, shift, ctrl)


func _send_key(keycode: Key, pressed: bool, shift := false, ctrl := false) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.shift_pressed = shift
	event.ctrl_pressed = ctrl
	event.pressed = pressed
	root.push_input(event)
	await process_frame


func _settle(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(name: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png(_out.path_join(name + ".png"))
