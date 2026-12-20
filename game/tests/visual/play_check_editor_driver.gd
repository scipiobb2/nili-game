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
	_game.program_directory = ""
	root.add_child(_game)
	await _settle(1.2)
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

	# A card the owner has not seen yet carries "new" (`ADR-0041` section 5).
	panel.set_new_cards([Rule.ACTION_CHALK_HERE] as Array[String])
	await _click(panel._edit_button)
	await _settle(0.2)
	_print_rules("START")
	await _shot("00b-new-badge-on-tab")
	await _open(Card.ROLE_DO)
	print("NEW ON CARD %s" % panel.get_card_box().shows_new(Rule.ACTION_CHALK_HERE))
	await _shot("01-edit-card-box")
	await _drag(_piece(Rule.ACTION_TURN_BACK), _edit_cards()[1])
	_print_rules("PIECE DRAGGED")
	await _shot("02-piece-dragged")
	await _drag(_edit_cards()[2], _edit_cards()[0])
	_print_rules("RULE DRAGGED")
	await _shot("03-rule-dragged")
	await _open(Card.ROLE_WHEN)
	await _click(_piece(Rule.CONDITION_DEAD_END))
	await _shot("04-piece-chosen")
	await _click(_edit_cards()[1])
	_print_rules("PIECE TAPPED")
	await _shot("05-piece-placed")

	# The selected rule's icon buttons, then a new rule from the slot, then undo (`ADR-0041`).
	await _click(_edit_cards()[0])
	print("SELECTED %d icons %s" % [panel.get_selected(), _icons()])
	await _shot("05b-rule-selected")
	await _click(_edit_cards()[0])
	await _click(_piece(Rule.CONDITION_LEADS_NOWHERE))
	await _click(panel.get_new_rule_slot())
	_print_rules("NEW RULE")
	await _shot("05c-new-rule-unfinished")
	await _click(panel.get_undo_button())
	_print_rules("UNDONE")
	await _key(KEY_ESCAPE)
	print("ESC CLOSES DRAWER open=%s" % panel.get_card_box().is_drawer_open())

	# A known program for the rest: rule 3 is the walker, the only rule on.
	_game._on_restart_requested()
	panel.put_piece(2, RulePiece.KIND_CONDITION, Rule.CONDITION_ONE_WAY_ON)
	panel.put_piece(2, RulePiece.KIND_ACTION, Rule.ACTION_TAKE_THAT_WAY)
	panel.toggle_rule(2)
	await _settle(0.1)
	# The real cards and chip: the Repeat card tapped, then rule 1: ×2; then the count chip
	# and 4 in its picker.
	await _open(Card.ROLE_STRUCTURE)
	await _click(_piece(CardCatalogue.STRUCTURE_REPEAT))
	await _click(_edit_cards()[0])
	await _click(panel.get_count_chip())
	await _settle(0.1)
	await _shot("06a-count-picker")
	await _click(panel.get_count_chip().get_picker().get_button(4))
	await _settle(0.2)
	await _shot("06-repeat-edit")
	panel.set_editing(false)
	await _settle(0.1)
	await _key(KEY_SPACE)
	# Each pass plays three steps of 0.35 s at 1x (its start, the check, the move): pass 2
	# runs from about 1.05 s to 2.1 s.
	await _settle(1.55)
	print("REPEAT MID '%s'" % panel.get_repeat_text())
	await _shot("07-repeat-pass-2")
	await _settle(4.0)
	panel.set_view("code")
	await _settle(0.1)
	await _shot("08-repeat-code")
	panel.set_view(RuleCard.VIEW_PICTURES)

	# Repeat until stuck, with the real bin and card: the walker runs to the junction and
	# stops.
	panel.set_editing(true)
	await _settle(0.1)
	await _click(panel.get_loop_button(IconButton.ICON_BIN))
	await _open(Card.ROLE_STRUCTURE)
	await _click(_piece(CardCatalogue.STRUCTURE_UNTIL_STUCK))
	await _click(panel.get_new_rule_slot())
	panel.set_editing(false)
	_game._on_restart_requested()
	await _settle(0.1)
	await _key(KEY_SPACE)
	await _settle(6.0)
	var at: GridPos = _game.get_current_grid_position()
	print("UNTIL STUCK at %d,%d rounds %d" % [at.x, at.y, _pass_count()])
	await _shot("08b-until-stuck")

	panel.set_until_stuck(false)

	# An "otherwise" chain: the walker first, then "dead end: turn back" switched on and
	# joined to it with the real "otherwise" card. The walker holds, so rule 2 is skipped.
	panel.move_rule_to(2, 0)
	panel.toggle_rule(1)
	panel.set_editing(true)
	await _settle(0.1)
	await _open(Card.ROLE_STRUCTURE)
	await _click(_piece(CardCatalogue.STRUCTURE_OTHERWISE))
	await _click(_edit_cards()[1])
	panel.set_editing(false)
	_game._on_restart_requested()
	await _settle(0.1)
	await _key(KEY_SPACE)
	await _settle(2.0)
	print("CHAIN %s,%s" % [panel.get_check(1), panel.get_check(2)])
	await _shot("08c-otherwise-skipped")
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


## Opens the card box's drawer for `role` with a real click on its tab, unless it is open.
func _open(role: String) -> void:
	var box: CardBox = _game._rule_panel.get_card_box()
	if box.get_open_role() != role:
		await _click(box.get_tab(role))
	await _settle(0.1)


## The icon buttons under the selected rule, by icon.
func _icons() -> Array:
	var icons := []
	for button in _game._rule_panel._rows.find_children("*", "IconButton", true, false):
		icons.append(button.icon_key)
	return icons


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


func _edit_cards() -> Array[EditRuleCard]:
	var cards: Array[EditRuleCard] = []
	for node in _game._rule_panel.find_children("*", "", true, false):
		if node is EditRuleCard:
			cards.append(node)
	return cards


func _piece(key: String) -> Control:
	for piece in _game._rule_panel.get_pieces():
		if piece.key == key:
			return piece
	return null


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


func _key(keycode: Key, shift := false) -> void:
	await _send_key(keycode, true, shift)
	await _send_key(keycode, false, shift)


func _send_key(keycode: Key, pressed: bool, shift := false) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.shift_pressed = shift
	event.pressed = pressed
	root.push_input(event)
	await process_frame


func _settle(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(name: String) -> void:
	await process_frame
	root.get_texture().get_image().save_png(_out.path_join(name + ".png"))
