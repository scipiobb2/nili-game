extends SceneTree
## Drives the real game window through the rule-pass play check
## (`game/tests/visual/play-check-rules.md`) and saves a screenshot at each step, so the
## check can be repeated and looked at. Keys go through Godot's input pipeline, as a
## player's would; view switches and rule edits call the panel's public methods. The log
## strip's clicks and wheel notches go through the viewport's input (block 4.1p).
##
## Run from the repository root:
##     ~/.local/bin/godot --path game --resolution 1600x900 \
##         --script res://tests/visual/play_check_driver.gd -- <output folder>

## The check level, 9 by 5: a corridor with a dead-end branch (D above T above the junction
## J) and a corner down to the goal.
##   # # # D # # # # #
##   # # # T # # # # #
##   S . . J . . . . .
##   # # # # # # # # .
##   # # # # # # # # G
const OPEN_TILES: Array[Vector2i] = [
	Vector2i(3, 0),
	Vector2i(3, 1),
	Vector2i(0, 2),
	Vector2i(1, 2),
	Vector2i(2, 2),
	Vector2i(3, 2),
	Vector2i(4, 2),
	Vector2i(5, 2),
	Vector2i(6, 2),
	Vector2i(7, 2),
	Vector2i(8, 2),
	Vector2i(8, 3),
	Vector2i(8, 4),
]

var _out := ""
var _game: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("play_check")
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	_game = scene.instantiate()
	_game.level_data = _check_level()
	_game.telemetry_enabled = false
	_game.progress_directory = "user://test_progress"
	_game.run_log_directory = ""
	_game.program_directory = ""
	root.add_child(_game)
	await _settle(0.3)
	await _shot("01-start")

	# The starter rules, all on, with the hero on T facing up.
	await _keys([KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_UP, KEY_1, KEY_2, KEY_3])
	await _shot("02-on-T-starter-rules-on")
	await _key(KEY_SPACE)
	await _settle(0.15)
	await _shot("03-pass-rule-1-no")
	await _settle(0.35)
	await _shot("04-pass-rule-2-yes")
	await _pass_end()
	await _shot("05-pass-ended")
	_game._rule_panel.set_view("code")
	await _settle(0.1)
	await _shot("06-code-view")
	# Block 4.1m (`ADR-0031`): the hero's library at both levels, by clicking the pages.
	await _click_at(_code_page_button("child"))
	await _shot("06a-library-simple")
	await _click_at(_code_page_button("full"))
	await _shot("06b-library-full")
	print("CODE PAGE ", _game._rule_panel.get_code_page())
	await _click_at(_code_page_button("program"))
	_game._rule_panel.set_view("pictures")
	# Block 4.1n (`ADR-0032`): Workshop while editing: the tray beside the rules.
	await _click_at(_game._rule_panel._layout_buttons["workshop"].get_global_rect().get_center())
	_game._rule_panel.set_editing(true)
	await _settle(0.2)
	await _shot("06c-workshop-editing")
	print("LAYOUT ", _game._rule_panel.get_layout(), " SIDE ", _game._side_width)
	_game._rule_panel.set_editing(false)
	await _click_at(_game._rule_panel._layout_buttons["column"].get_global_rect().get_center())
	await _settle(0.2)
	# The owner's play, 2026-12-08: in Column editing the tray stays put while the rules
	# scroll, and the Code tab turns each card to its code.
	for count in 4:
		_game._rule_panel.add_rule()
	_game._rule_panel.set_editing(true)
	_game._rule_panel.set_view("code")
	await _settle(0.2)
	_game._rule_panel._scroll.scroll_vertical = 10000
	await _settle(0.2)
	await _shot("06d-column-editing-code-scrolled")
	_game._rule_panel.set_view("pictures")
	_game._rule_panel.set_editing(false)
	for count in 4:
		_game._rule_panel.remove_rule(3)
	await _settle(0.2)

	# The bug of 2026-12-04: Up onto the dead end must not bounce back.
	await _key(KEY_UP)
	await _settle(0.3)
	await _shot("07-hand-up-stays")
	# Block 4.1q (`ADR-0030`): a bump at the top edge leaves the way back on T.
	await _key(KEY_UP)
	await _settle(0.3)
	await _shot("07a-bump-keeps-way-back")
	print("WAY BACK ", _game._world_view.get_way_back())

	# The sealing order: chalk it, take it, chalk it, turn back.
	await _key(KEY_R)
	var panel = _game._rule_panel
	panel.add_rule()
	panel.set_condition(3, Rule.CONDITION_LEADS_NOWHERE)
	panel.set_action(3, Rule.ACTION_CHALK_HERE)
	panel.move_rule(3, -1)
	await _keys([KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_UP])
	await _key(KEY_SPACE)
	await _pass_end()
	await _shot("08-seal-go-1")
	await _key(KEY_SPACE)
	await _pass_end()
	await _shot("09-seal-go-2")

	# The walker alone at the junction: four Gos queued, the first changes nothing, so the
	# other three are dropped.
	await _keys([KEY_1, KEY_3, KEY_4])
	for press in 4:
		await _key(KEY_SPACE)
	await _shot("10-queue-shown")
	await _pass_end()
	await _shot("11-queue-dropped")

	# One tile per Go along the corridor; six queued Gos walk it to the goal.
	await _keys([KEY_RIGHT, KEY_SPACE])
	await _pass_end()
	await _shot("12-walker-one-tile")
	var at: GridPos = _game.get_current_grid_position()
	print("WALKER AT ", at.x, ",", at.y)

	# Block 4.1p (`ADR-0027`): two more Gos overflow the strip; it scrolls, and a tapped
	# cell opens its details. Clicks and the wheel go through the viewport's input.
	for press in 2:
		await _key(KEY_SPACE)
		await _pass_end()
	var strip: LogStrip = _game._log_strip
	print("STRIP HIDDEN BEFORE ", strip.layout()["before"])
	for notch in 5:
		await _wheel(_strip_slot(1), MOUSE_BUTTON_WHEEL_UP)
	await _shot("12a-strip-scrolled-back")
	print("STRIP SCROLLED ", strip.layout())
	await _click_at(_strip_slot(_slot_with_cause(LogStrip.CAUSE_RULE)))
	await _shot("12b-details-rule-card")
	for notch in 40:
		await _wheel(_strip_slot(1), MOUSE_BUTTON_WHEEL_UP)
	await _click_at(_strip_slot(_slot_with_cause(LogStrip.CAUSE_KEY)))
	await _shot("12c-details-key-cap")
	for tries in 20:
		if strip.is_following():
			break
		await _click_at(_strip_slot(strip.slot_count() - 1))
	await _click_at(strip.get_detail_card().get_global_rect().get_center())
	await _shot("12d-strip-follows-again")
	print("STRIP FOLLOWING ", strip.is_following(), " DETAILS OPEN ", strip.get_open_index())

	for press in 6:
		await _key(KEY_SPACE)
	await _pass_end()
	await _shot("13-goal-map-editor")
	_game._give_map_to_bear()
	await _settle(0.6)
	await _shot("14-bear-walking-strip-lit")
	_game._rule_panel.set_view("code")
	await _settle(0.1)
	await _shot("15-strip-in-code-view")
	# Block 4.1o (`ADR-0033`): the win screen after the bear's walk: cost lines and honey.
	var overlay: Control = _game.get_node("HUD/WinOverlay")
	for wait in 200:
		if overlay.visible:
			break
		await _settle(0.1)
	await _settle(0.3)
	await _shot("16-win-score")
	print("WIN SHOWN ", overlay.visible)
	at = _game.get_current_grid_position()
	print("PLAY CHECK DONE at ", at.x, ",", at.y)
	quit()


func _check_level() -> LevelData:
	var level := LevelData.new()
	level.width = 9
	level.height = 5
	level.start = Vector2i(0, 2)
	level.goal = Vector2i(8, 4)
	level.tile_size = 0.0
	var walls: Array[Vector2i] = []
	for y in level.height:
		for x in level.width:
			if not OPEN_TILES.has(Vector2i(x, y)):
				walls.append(Vector2i(x, y))
	level.walls = walls
	return level


func _keys(keycodes: Array) -> void:
	for keycode in keycodes:
		await _key(keycode)
		await _settle(0.12)


## One key press and release through the input pipeline.
func _key(keycode: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame


func _settle(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := _out.path_join(name + ".png")
	root.get_texture().get_image().save_png(path)
	print("shot ", path)


## The window position of a Code view page button: "program", "child" or "full".
func _code_page_button(page: String) -> Vector2:
	return _game._rule_panel._code_page_buttons[page].get_global_rect().get_center()


## The window position of slot `slot` in the log strip (slot 0 is the leftmost).
func _strip_slot(slot: int) -> Vector2:
	var strip: LogStrip = _game._log_strip
	var width := strip.cell_width()
	var x := LogStrip.PAD + maxi(slot, 0) * (width + LogStrip.GAP) + width * 0.5
	return strip.get_global_rect().position + Vector2(x, strip.size.y * 0.5)


## The slot of the first shown cell caused by `cause`, or 0 when none shows.
func _slot_with_cause(cause: String) -> int:
	var strip: LogStrip = _game._log_strip
	var shown := strip.layout()
	var offset := 1 if shown["before"] > 0 else 0
	for index in range(shown["first"], shown["first"] + shown["count"]):
		if strip.details(index)["cause"] == cause:
			return index - shown["first"] + offset
	print("NO SHOWN CELL CAUSED BY ", cause)
	return 0


## A left click at `at`, through the viewport's input, as a player's mouse would.
func _click_at(at: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.position = at
		event.global_position = at
		root.push_input(event, true)
		await process_frame
	await _settle(0.1)


## One notch of the mouse wheel at `at`.
func _wheel(at: Vector2, button: MouseButton) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = at
		event.global_position = at
		root.push_input(event, true)
		await process_frame


## Waits until the Go being played back, and any queued after it, has ended.
func _pass_end() -> void:
	while _game._is_playing_pass or _game._queued_gos > 0:
		await process_frame
	await _settle(0.2)
