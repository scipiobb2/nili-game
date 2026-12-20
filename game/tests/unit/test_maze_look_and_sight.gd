extends MazeTest
## The style and sight dials (blocks 4.9 and 4.10, `ADR-0037`, `ADR-0038`) and the maze lab's
## keys: the lamp, what the player is shown, the painters and the style files.


func test_lamp_lights_floor_within_walking_reach_and_the_walls_around_it() -> void:
	var world := world_from(BRANCH_ROWS)
	var lit := Lamp.new(2).lit_tiles(world, Vector2i(1, 1))
	var lit_floor: Array = []
	for tile in lit:
		if world.is_walkable(tile):
			lit_floor.append(tile)
	assert_eq(lit_floor, [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)])
	assert_true(lit.has(Vector2i(0, 0)), "the corner wall shows")
	assert_true(lit.has(Vector2i(4, 2)), "the wall diagonal to (3, 1) shows")
	assert_false(lit.has(Vector2i(5, 2)), "a wall touching no lit floor stays dark")


func test_lamp_light_never_passes_through_a_wall() -> void:
	var world := world_from(BRANCH_ROWS)
	# (4, 3) is 2 straight steps from (4, 1) but 4 steps of walking.
	var lit := Lamp.new(2).lit_tiles(world, Vector2i(4, 1))
	assert_false(lit.has(Vector2i(4, 3)))
	assert_true(Lamp.new(4).lit_tiles(world, Vector2i(4, 1)).has(Vector2i(4, 3)))


func test_full_sight_hides_nothing() -> void:
	var sight := Sight.new(Sight.Mode.FULL, Lamp.new(1))
	assert_false(sight.is_hidden(Vector2i(7, 1)))
	assert_false(sight.is_dimmed(Vector2i(7, 1)))


func test_lamp_only_hides_what_the_lamp_left() -> void:
	var world := world_from(BRANCH_ROWS)
	var sight := Sight.new(Sight.Mode.LAMP_ONLY, Lamp.new(1))
	sight.look_from(world, Vector2i(1, 1))
	assert_false(sight.is_hidden(Vector2i(2, 1)))
	assert_true(sight.is_hidden(Vector2i(7, 1)))
	sight.look_from(world, Vector2i(5, 1))
	assert_true(sight.is_hidden(Vector2i(1, 1)), "forgotten once the lamp moves on")
	assert_false(sight.is_dimmed(Vector2i(1, 1)))


func test_remembered_sight_dims_what_was_seen_and_reset_forgets_it() -> void:
	var world := world_from(BRANCH_ROWS)
	var sight := Sight.new(Sight.Mode.LAMP_REMEMBERED, Lamp.new(1))
	sight.look_from(world, Vector2i(1, 1))
	# What stays is the hero's map, from the core (`ADR-0047`).
	sight.learn(_lit(world, Vector2i(1, 1)))
	sight.look_from(world, Vector2i(5, 1))
	assert_false(sight.is_hidden(Vector2i(1, 1)), "seen before stays on the map")
	assert_true(sight.is_dimmed(Vector2i(1, 1)), "dimmed while unlit")
	assert_false(sight.is_dimmed(Vector2i(5, 1)), "lit now")
	assert_true(sight.is_hidden(Vector2i(7, 1)), "never seen")
	sight.reveal_all()
	assert_false(sight.is_hidden(Vector2i(7, 1)))
	assert_false(sight.is_dimmed(Vector2i(1, 1)))
	sight.reset()
	assert_true(sight.is_hidden(Vector2i(1, 1)))


func test_a_new_sight_keeps_what_the_old_one_had_seen() -> void:
	var world := world_from(BRANCH_ROWS)
	var old := Sight.new(Sight.Mode.LAMP_REMEMBERED, Lamp.new(1))
	old.look_from(world, Vector2i(1, 1))
	old.learn(_lit(world, Vector2i(1, 1)))
	var bigger := Sight.new(Sight.Mode.LAMP_REMEMBERED, Lamp.new(3))
	bigger.carry_over(old)
	bigger.look_from(world, Vector2i(5, 1))
	assert_false(bigger.is_hidden(Vector2i(1, 1)), "seen with the small lamp, still on the map")
	old.reveal_all()
	var after_exit := Sight.new(Sight.Mode.LAMP_ONLY, Lamp.new(1))
	after_exit.carry_over(old)
	assert_false(after_exit.is_hidden(Vector2i(7, 1)), "the exit's light stays")


func test_each_style_file_loads_and_gets_its_painter() -> void:
	var names: Array[String] = []
	for path in MazeLab.STYLE_PATHS:
		var style: MazeStyle = load(path)
		assert_not_null(style, path)
		names.append(style.display_name)
		var painter := WallPainter.for_style(style)
		if style.painter == MazeStyle.Painter.LINES:
			assert_true(painter is LineWallPainter, path)
		else:
			assert_true(painter is BlockWallPainter, path)
	assert_eq(names, ["Blocks", "Lines", "Hedge", "Sketch"])


func test_wobble_is_fixed_by_position_and_bounded() -> void:
	var painter := LineWallPainter.new()
	assert_eq(painter._offset(Vector2i(4, 6), 0.0), Vector2.ZERO, "no wobble, no shift")
	assert_eq(painter._offset(Vector2i(4, 6), 5.0), painter._offset(Vector2i(4, 6), 5.0))
	assert_ne(painter._offset(Vector2i(4, 6), 5.0), painter._offset(Vector2i(6, 4), 5.0))
	for x in 20:
		for y in 20:
			var shift := painter._offset(Vector2i(x, y), 5.0)
			assert_true(
				absf(shift.x) <= 5.0 and absf(shift.y) <= 5.0, "within 5 at %d, %d" % [x, y]
			)


func test_lab_steps_the_difficulty_from_the_level_and_clamps_it() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.use_level(_maze_level(50))
	assert_eq(lab.get_difficulty_override(), LevelData.LEVEL_DIFFICULTY)
	assert_true(lab.handle_key(KEY_BRACKETRIGHT))
	assert_eq(lab.effective_difficulty(), 60)
	assert_signal_emitted_with_parameters(lab, "difficulty_changed", [60])
	lab.use_level(_maze_level(0))
	lab.handle_key(KEY_BRACKETLEFT)
	assert_eq(lab.effective_difficulty(), 0, "never below 0")
	lab.use_level(_maze_level(100))
	lab.handle_key(KEY_BRACKETRIGHT)
	assert_eq(lab.effective_difficulty(), 100, "never above 100")
	lab.use_level(_maze_level(LevelData.LEGACY))
	lab.handle_key(KEY_BRACKETRIGHT)
	assert_eq(lab.effective_difficulty(), 10, "an old maze starts the dial from 0")
	lab.use_level(_maze_level(30))
	assert_eq(lab.effective_difficulty(), 30, "a new level forgets the lab's change")
	lab.free()


func test_lab_cycles_looks_and_sight() -> void:
	var lab := _lab()
	watch_signals(lab)
	assert_eq(lab.get_style().display_name, "Blocks")
	lab.handle_key(KEY_M)
	assert_eq(lab.get_style().display_name, "Lines")
	assert_signal_emitted(lab, "style_changed")
	# The remembered lamp is the start (`ADR-0046`); V steps on and wraps round to it.
	assert_eq(lab.make_sight().mode, Sight.Mode.LAMP_REMEMBERED)
	assert_eq(lab.make_sight().describe(), "lamp, remembered, 2")
	lab.handle_key(KEY_L)
	assert_eq(lab.make_sight().describe(), "lamp, remembered, 3")
	lab.handle_key(KEY_V)
	assert_eq(lab.make_sight().mode, Sight.Mode.LAMP_ONLY)
	assert_signal_emit_count(lab, "sight_changed", 2)
	lab.handle_key(KEY_V)
	assert_eq(lab.make_sight().mode, Sight.Mode.FULL)
	lab.handle_key(KEY_V)
	assert_eq(lab.make_sight().mode, Sight.Mode.LAMP_REMEMBERED, "wraps round")
	assert_false(lab.handle_key(KEY_Q), "not a lab key")
	assert_false(lab.is_panel_open(), "the panel stays closed until opened")
	lab.handle_key(KEY_I)
	assert_true(lab.is_panel_open())
	lab.free()


# Block 4.13: every setting is a button that shows its state, so nothing must be remembered.
func test_lab_buttons_do_what_the_keys_do_and_show_the_choice() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.use_level(_maze_level(50))
	assert_true(lab.get_open_button().visible, "the Maze lab button shows")
	assert_eq(lab.get_open_button().text, MazeLab.OPEN_TEXT)
	lab.get_open_button().pressed.emit()
	assert_true(lab.is_panel_open())
	assert_eq(lab.get_open_button().text, MazeLab.CLOSE_TEXT)
	assert_true(lab.get_level_button().disabled, "already the level's own")
	lab.get_harder_button().pressed.emit()
	assert_eq(lab.effective_difficulty(), 60)
	assert_signal_emitted_with_parameters(lab, "difficulty_changed", [60])
	lab.get_easier_button().pressed.emit()
	lab.get_easier_button().pressed.emit()
	assert_eq(lab.effective_difficulty(), 40)
	assert_false(lab.get_level_button().disabled)
	lab.get_level_button().pressed.emit()
	assert_eq(lab.get_difficulty_override(), LevelData.LEVEL_DIFFICULTY, "back to the level's")
	assert_eq(lab.effective_difficulty(), 50)
	lab.get_style_buttons()[2].pressed.emit()
	assert_eq(lab.get_style().display_name, "Hedge")
	assert_eq(
		lab.get_style_buttons()[2].text, MazeLab.CHOSEN_MARK + "Hedge", "marked, not only coloured"
	)
	assert_eq(lab.get_style_buttons()[0].text, "Blocks")
	assert_false(lab.get_lamp_buttons()[0].disabled, "the lamp is on from the start")
	lab.get_sight_buttons()[0].pressed.emit()
	assert_true(lab.get_lamp_buttons()[0].disabled, "lamp sizes wait for a lamp")
	lab.get_sight_buttons()[2].pressed.emit()
	assert_eq(lab.make_sight().mode, Sight.Mode.LAMP_ONLY)
	assert_false(lab.get_lamp_buttons()[0].disabled)
	lab.get_lamp_buttons()[3].pressed.emit()
	assert_eq(lab.make_sight().describe(), "lamp only, 5")
	assert_eq(lab.get_lamp_buttons()[3].text, MazeLab.CHOSEN_MARK + "5")
	lab.free()


func test_no_lab_button_takes_keyboard_focus() -> void:
	var lab := _lab()
	for button in lab.find_children("*", "Button", true, false):
		assert_eq(button.focus_mode, Control.FOCUS_NONE, "%s keeps Space for Go" % button.text)
	lab.free()


func test_lab_cannot_remake_the_maze_while_she_must_choose() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.use_level(_maze_level(50))
	lab.set_can_remake(false)
	assert_true(lab.get_harder_button().disabled)
	assert_true(lab.get_easier_button().disabled)
	lab.get_harder_button().pressed.emit()
	assert_true(lab.handle_key(KEY_BRACKETRIGHT), "the key is taken")
	assert_eq(lab.effective_difficulty(), 50, "and does nothing")
	assert_signal_not_emitted(lab, "difficulty_changed")
	lab.set_can_remake(true)
	assert_false(lab.get_harder_button().disabled)
	lab.free()


func test_lab_readout_shows_the_measures() -> void:
	var lab := _lab()
	lab.use_level(_maze_level(40))
	lab.show_maze(world_from(BRANCH_ROWS), 77)
	var text := lab.get_text()
	assert_string_contains(text, "Difficulty 40, level")
	assert_string_contains(text, "Score ")
	assert_string_contains(text, "Route 6 steps")
	assert_string_contains(text, "Deepest false path 4")
	assert_string_contains(text, "Maze seed 77")
	assert_string_contains(text, "Size 21 x 12, level")
	lab.free()


# Block 4.14: a new maze at the lab's settings, and sizes stepped through the presets.
func test_lab_new_maze_and_sizes() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.use_level(_maze_level(50, 21, 12))
	lab.get_new_maze_button().pressed.emit()
	assert_signal_emitted(lab, "new_maze_requested")
	assert_true(lab.get_level_size_button().disabled, "already the level's own size")
	lab.get_bigger_button().pressed.emit()
	assert_eq(lab.effective_size(), Vector2i(28, 16))
	assert_signal_emitted_with_parameters(lab, "size_changed", [Vector2i(28, 16)])
	lab.get_bigger_button().pressed.emit()
	assert_eq(lab.effective_size(), Vector2i(35, 20))
	assert_true(lab.get_bigger_button().disabled, "no preset is bigger")
	lab.get_bigger_button().pressed.emit()
	assert_eq(lab.effective_size(), Vector2i(35, 20), "and Bigger does nothing")
	assert_string_contains(lab.get_text(), "Size 35 x 20, lab")
	lab.get_level_size_button().pressed.emit()
	assert_eq(lab.get_size_override(), LevelData.LEVEL_SIZE)
	assert_eq(lab.effective_size(), Vector2i(21, 12))
	for step in 3:
		lab.get_smaller_button().pressed.emit()
	assert_eq(lab.effective_size(), Vector2i(6, 4))
	assert_true(lab.get_smaller_button().disabled, "no preset is smaller")
	lab.use_level(_maze_level(50, 21, 12))
	assert_eq(lab.get_size_override(), LevelData.LEVEL_SIZE, "a new level forgets the change")
	lab.free()


func test_a_level_size_between_presets_steps_to_the_next_one() -> void:
	var lab := _lab()
	lab.use_level(_maze_level(50, 12, 7))
	lab.step_size(1)
	assert_eq(lab.effective_size(), Vector2i(15, 9))
	lab.use_level(_maze_level(50, 12, 7))
	lab.step_size(-1)
	assert_eq(lab.effective_size(), Vector2i(10, 6))
	lab.free()


func test_lab_maze_buttons_wait_while_she_must_choose_and_on_hand_made_levels() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.use_level(_maze_level(50))
	lab.set_can_remake(false)
	for button in [lab.get_new_maze_button(), lab.get_smaller_button(), lab.get_bigger_button()]:
		assert_true(button.disabled, button.text)
		button.pressed.emit()
	assert_signal_not_emitted(lab, "new_maze_requested")
	assert_signal_not_emitted(lab, "size_changed")
	lab.set_can_remake(true)
	lab.use_level(LevelData.new())
	assert_true(lab.get_new_maze_button().disabled, "a hand-made level has no seed")
	assert_true(lab.get_harder_button().disabled)
	assert_string_contains(lab.get_text(), "Size fixed")
	lab.free()


# Block 4.29b: the run before this one keeps its id in the "Last run" row, so winning and
# going on to the next maze does not hide it; a run without a log passes on "no log".
func test_the_last_run_row_keeps_the_run_before() -> void:
	var lab := _lab()
	assert_true(lab._copy_run_button.disabled, "no run id yet, nothing to copy")
	lab.show_run_id("aaaaaaaa")
	assert_false(lab._copy_run_button.disabled)
	assert_eq(lab.get_previous_run_id(), "")
	assert_eq(lab._previous_run_label.text, MazeLab.NO_PREVIOUS_TEXT)
	assert_true(lab._copy_previous_button.disabled, "nothing to copy yet")
	lab.show_run_id("bbbbbbbb")
	assert_eq(lab.get_run_id(), "bbbbbbbb")
	assert_eq(lab.get_previous_run_id(), "aaaaaaaa")
	assert_eq(lab._previous_run_label.text, "aaaaaaaa")
	assert_false(lab._copy_previous_button.disabled)
	lab.show_run_id("")
	assert_eq(lab._run_label.text, MazeLab.NO_LOG_TEXT)
	assert_eq(lab._previous_run_label.text, "bbbbbbbb")
	lab.show_run_id("cccccccc")
	assert_eq(lab._previous_run_label.text, MazeLab.NO_LOG_TEXT, "the last run had no log")
	assert_true(lab._copy_previous_button.disabled)
	assert_string_contains(lab.get_text(), "Last run no log")
	lab.free()


# Block 4.31 (`ADR-0046`): the start sight is a setting, so the full map is one line away,
# and a value that names no Sight row says so and shows the full map.
func test_the_start_sight_comes_from_the_config() -> void:
	var config: MazeConfig = load("res://src/config/maze.tres").duplicate()
	config.start_sight = 0
	var full := MazeLab.new(config, MazeAnalyzer.new(config))
	assert_eq(full.make_sight().mode, Sight.Mode.FULL)
	full.free()
	config.start_sight = 2
	var lamp_only := MazeLab.new(config, MazeAnalyzer.new(config))
	assert_eq(lamp_only.make_sight().mode, Sight.Mode.LAMP_ONLY)
	lamp_only.free()
	config.start_sight = 3
	var unknown := MazeLab.new(config, MazeAnalyzer.new(config))
	assert_push_error("start_sight 3 is not a Sight row")
	assert_eq(unknown.make_sight().mode, Sight.Mode.FULL)
	unknown.free()


## What a lamp of reach 1 lights from `tile`, as the hero's map would learn it.
func _lit(world: GridWorld, tile: Vector2i) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	tiles.assign(Lamp.new(1).lit_tiles(world, tile).keys())
	return tiles


func _lab() -> MazeLab:
	var config: MazeConfig = load("res://src/config/maze.tres")
	return MazeLab.new(config, MazeAnalyzer.new(config))


## A generated level for the lab, 21 x 12 unless given.
func _maze_level(difficulty: int, cols: int = 21, rows: int = 12) -> LevelData:
	var level := LevelData.new()
	level.maze_cols = cols
	level.maze_rows = rows
	level.difficulty = difficulty
	return level


# Push review, 2026-12-19: at 0 or 100 the difficulty keys and buttons do nothing, so the
# run is not thrown away; the view waits like the maze while she must choose.
func test_difficulty_at_its_limits_changes_nothing() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.use_level(_maze_level(100))
	assert_true(lab.get_harder_button().disabled, "nothing harder than 100")
	assert_false(lab.get_easier_button().disabled)
	lab.get_harder_button().pressed.emit()
	assert_true(lab.handle_key(KEY_BRACKETRIGHT), "the key is still taken")
	assert_signal_not_emitted(lab, "difficulty_changed")
	lab.use_level(_maze_level(0))
	assert_true(lab.get_easier_button().disabled, "nothing easier than 0")
	lab.handle_key(KEY_BRACKETLEFT)
	assert_signal_not_emitted(lab, "difficulty_changed")
	lab.use_level(_maze_level(LevelData.LEGACY))
	assert_false(lab.get_easier_button().disabled, "an old maze can still go to 0")
	lab.free()


func test_the_view_waits_while_she_must_choose() -> void:
	var lab := _lab()
	watch_signals(lab)
	lab.set_can_remake(false)
	for button in lab.get_view_buttons():
		assert_true(button.disabled, button.text)
	lab.get_view_buttons()[ViewAngle.Kind.DIAMOND].pressed.emit()
	assert_signal_not_emitted(lab, "view_changed")
	assert_eq(lab.get_view_index(), ViewAngle.Kind.TOP)
	lab.set_can_remake(true)
	assert_false(lab.get_view_buttons()[ViewAngle.Kind.DIAMOND].disabled)
	lab.free()
