extends GutTest


func _create_game_root() -> Node2D:
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var instance: Node2D = scene.instantiate()
	instance.level_data = load("res://src/data/levels/demo_level.tres")
	instance.telemetry_enabled = false
	instance.progress_directory = "user://test_progress"
	instance.run_log_directory = ""
	instance.program_directory = ""
	instance.bear_seconds_per_step = 0.0
	instance.rule_seconds_per_step = 0.0
	instance._ready()
	return instance


func test_successful_move_updates_hero_and_state():
	var game_root: Node2D = _create_game_root()

	var start: GridPos = game_root.get_current_grid_position()
	game_root._on_move_attempted(Vector2i.DOWN)
	var after_move: GridPos = game_root.get_current_grid_position()

	assert_true(
		Vector2i(after_move.x, after_move.y) != Vector2i(start.x, start.y),
		"hero moves on open tile"
	)

	var hero_view: HeroView = game_root.get_node("WorldView/HeroView")
	var hero_grid: GridPos = hero_view.get_grid_position()
	assert_eq(
		Vector2i(hero_grid.x, hero_grid.y),
		Vector2i(after_move.x, after_move.y),
		"view follows domain position"
	)
	game_root.free()


# Block 4.1q (`ADR-0030`): the board outlines the tile the hero came from.
func test_the_board_outlines_the_way_back_and_a_bump_leaves_it():
	var game_root: Node2D = _create_game_root()
	var world_view: WorldView = game_root._world_view
	assert_eq(world_view.get_way_back(), WorldView.NO_WAY_BACK, "none before the first move")
	# Demo level: start (1, 1); up is open, right is a wall.
	game_root._on_move_attempted(Vector2i.UP)
	assert_eq(world_view.get_way_back(), Vector2i(1, 1))
	game_root._on_move_attempted(Vector2i.UP)
	assert_eq(world_view.get_way_back(), Vector2i(1, 1), "a bump at the edge leaves it")
	game_root._on_restart_requested()
	assert_eq(world_view.get_way_back(), WorldView.NO_WAY_BACK, "a restart clears it")
	game_root.free()


func test_blocked_move_does_not_change_position():
	var game_root: Node2D = _create_game_root()

	var start: GridPos = game_root.get_current_grid_position()
	game_root._on_move_attempted(Vector2i.RIGHT)
	var after_move: GridPos = game_root.get_current_grid_position()

	assert_eq(
		Vector2i(after_move.x, after_move.y),
		Vector2i(start.x, start.y),
		"blocked move keeps hero in place"
	)
	game_root.free()


func test_cutting_a_bump_before_the_bear_walks_drops_it_from_the_bears_walk():
	var game_root: Node2D = _create_game_root()
	var start: GridPos = game_root.get_current_grid_position()
	game_root._on_move_attempted(Vector2i.RIGHT)
	var after_bump: GridPos = game_root.get_current_grid_position()
	assert_true(after_bump.equals(start), "the demo level blocks right at the start")
	# Demo level: start (1, 1), goal (4, 3), walls (2, 1), (2, 2), (3, 3).
	var path := [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.DOWN,
		Vector2i.RIGHT,
		Vector2i.DOWN
	]
	for direction in path:
		game_root._on_move_attempted(direction)
	assert_true(game_root._has_won, "reached the goal")
	game_root._on_cut_requested(0, 0)
	assert_eq(game_root._bear_route.bump_count(), 0, "the bump is cut")
	assert_eq(game_root._walked_route.bump_count(), 1, "the walked route keeps it")
	# Hand the cleaned map over: the bear must walk it, not the route as walked.
	var steps := [0]
	game_root._bear_view.acted.connect(func(_index: int): steps[0] += 1)
	var jars_before := ProgressStore.new(game_root.progress_directory).get_honey()
	game_root._give_map_to_bear()
	assert_eq(
		ProgressStore.new(game_root.progress_directory).get_honey(),
		jars_before + 2,
		"the jars land in the folder the game was given, never the real save"
	)
	assert_eq(steps[0], 7, "the bear takes the 7 moves of the cleaned map, not 8")
	var overlay: WinOverlay = game_root.get_node("HUD/WinOverlay")
	assert_true(overlay.visible, "the score shows when the bear is home")
	var subtitle: String = overlay.get_node("PanelContainer/MarginContainer/Content/Subtitle").text
	assert_true(
		subtitle.contains("Bear's walk: 7 moves + 0 bumps x 2 + 1 cuts x 1 = 8"),
		"no bump left to cost 2, and the Cut costs 1 (ADR-0033)"
	)
	assert_true(subtitle.contains("Honey: +2 jars"), "best 7, cost 8: two stars, two jars")
	game_root.free()


# Block 4.1o (`ADR-0033`): only a finished walk earns jars; Undo takes a Cut back.
func test_a_restart_during_the_bears_walk_earns_no_jars():
	# In the tree, and waiting past the walk's end, so a late reward would show (push review).
	var game_root := _timed_game_root()
	ProgressStore.new(game_root.progress_directory).reset()
	_walk_demo_with_a_bump(game_root)
	game_root.bear_seconds_per_step = 0.05
	game_root._give_map_to_bear()
	game_root._on_restart_requested()
	await wait_seconds(1.0)
	assert_eq(ProgressStore.new(game_root.progress_directory).get_honey(), 0, "no jars")


func test_undo_takes_back_a_cut_and_its_cost():
	var game_root: Node2D = _create_game_root()
	_walk_demo_with_a_bump(game_root)
	game_root._on_cut_requested(0, 0)
	game_root._on_undo_requested()
	game_root._give_map_to_bear()
	var overlay: WinOverlay = game_root.get_node("HUD/WinOverlay")
	var subtitle: String = overlay.get_node("PanelContainer/MarginContainer/Content/Subtitle").text
	assert_true(
		subtitle.contains("Bear's walk: 7 moves + 1 bumps x 2 + 0 cuts x 1 = 9"), "no Cut charged"
	)
	game_root.free()


## Demo level: a bump right at the start, then the 7 moves to the goal.
func _walk_demo_with_a_bump(game_root: Node2D) -> void:
	for direction in [
		Vector2i.RIGHT,
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.DOWN,
		Vector2i.RIGHT,
		Vector2i.DOWN
	]:
		game_root._on_move_attempted(direction)


func test_go_plays_one_pass_back_on_the_cards_and_in_the_log():
	# In the tree, so the action log's label exists and records lines.
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	game_root.rule_seconds_per_step = 0.0
	add_child_autofree(game_root)
	# Demo level: from the start (1, 1), up then left reaches the corner (0, 0).
	game_root._on_move_attempted(Vector2i.UP)
	game_root._on_move_attempted(Vector2i.LEFT)
	var panel: RulePanel = game_root._rule_panel
	panel.toggle_rule(1)
	game_root._on_go_requested()
	var at: GridPos = game_root.get_current_grid_position()
	assert_eq(Vector2i(at.x, at.y), Vector2i(0, 1), "rule 2 takes the one way on, down")
	assert_eq(panel.get_check(2), RuleCard.CHECK_YES, "rule 2 said yes")
	assert_eq(panel.get_check(1), RuleCard.CHECK_NONE, "rule 1 is off, never checked")
	assert_eq(panel.get_pointer(), 0, "the pointer leaves when the pass ends")
	var strip: LogStrip = game_root._log_strip
	assert_true(strip.describe().ends_with("rule 2: hero.move_down()"), "the strip names the rule")
	# Block 4.1p (`ADR-0027`): the cell carries the rule as it was when it fired.
	var fired: Dictionary = strip.details(strip.entry_count() - 1)
	var starter: Rule = RuleBook.starter().get_rules()[1]
	assert_eq(fired["cause"], LogStrip.CAUSE_RULE)
	var shown: Rule = fired["rule"]
	assert_not_null(shown, "the cell kept a copy of the rule")
	if shown != null:
		assert_eq([shown.condition, shown.action], [starter.condition, starter.action])
	assert_true(
		strip.cell_opened.is_connected(game_root._on_log_cell_opened), "taps reach telemetry"
	)
	var hero_grid: GridPos = game_root.get_node("WorldView/HeroView").get_grid_position()
	assert_eq(Vector2i(hero_grid.x, hero_grid.y), Vector2i(0, 1), "the view follows")
	# Block 4.1q (`ADR-0030`): the shown move's starting tile is the dashed way back.
	assert_eq(game_root._world_view.get_way_back(), Vector2i(0, 0))
	game_root._on_move_attempted(Vector2i.RIGHT)
	assert_eq(panel.get_check(2), RuleCard.CHECK_NONE, "a key press clears the marks")


## The scene in the tree, on a demo level copy that fits its tiles to the window.
func _fitted_game_root() -> Node2D:
	var game_root: Node2D = load("res://src/views/game_root.tscn").instantiate()
	var level: LevelData = load("res://src/data/levels/demo_level.tres").duplicate()
	level.tile_size = 0.0
	game_root.level_data = level
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	add_child_autofree(game_root)
	return game_root


## The scene in the tree, with a Go that plays back slowly enough to be caught midway.
func _timed_game_root() -> Node2D:
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	game_root.rule_seconds_per_step = 0.05
	add_child_autofree(game_root)
	game_root._on_move_attempted(Vector2i.UP)
	game_root._on_move_attempted(Vector2i.LEFT)
	game_root._rule_panel.toggle_rule(1)
	return game_root


func test_key_presses_wait_and_go_presses_queue_during_a_playback():
	var game_root := _timed_game_root()
	game_root._on_go_requested()
	assert_true(game_root._is_playing_pass, "the playback is running")
	assert_eq(game_root._rule_panel.get_pointer(), 2, "the pointer is on rule 2")
	game_root._on_move_attempted(Vector2i.RIGHT)
	game_root._on_go_requested()
	await wait_seconds(0.4)
	assert_false(game_root._is_playing_pass, "the playback ended")
	assert_eq(game_root._rule_panel.get_pointer(), 0)
	var at: GridPos = game_root.get_current_grid_position()
	assert_eq(Vector2i(at.x, at.y), Vector2i(0, 1), "the key press during the playback was ignored")
	assert_eq(
		game_root._rule_panel.get_check(2),
		RuleCard.CHECK_NO,
		"the queued Go ran a second pass: at (0, 1) there are two ways on, so rule 2 says no"
	)


# Block 4.32 (`ADR-0047`): the lamp's size is the hero's reach; it waits while a Go plays and
# changes the reach between Gos.
func test_the_lamp_size_waits_during_a_go_and_changes_the_reach_between_gos():
	var game_root := _timed_game_root()
	var lab: MazeLab = game_root._maze_lab
	assert_eq(game_root._manual_play.get_reach(), lab.get_lamp_radius(), "the lab's size")
	# Repeat ×3, so the core still has passes left while the first one plays.
	game_root._rule_book.set_repeat(3)
	game_root._on_go_requested()
	assert_true(game_root._manual_play.has_passes_left())
	assert_true(game_root._is_playing_pass)
	assert_true(lab.get_lamp_buttons()[3].disabled, "the sizes wait")
	lab.choose_lamp(3)
	game_root._unhandled_key_input(_key(KEY_L))
	assert_eq(lab.get_lamp_radius(), 2, "neither the button nor L changed it")
	assert_eq(game_root._manual_play.get_reach(), 2)
	# Should a change slip past the wait, the core refuses it, says so, and the lab and the
	# board go back to the hero's reach (push review 2026-12-20-d follow-up).
	lab._lamp_index = 3
	lab._refresh()
	assert_eq(lab.get_lamp_buttons()[3].text, MazeLab.CHOSEN_MARK + "5", "marked as it slipped")
	game_root._on_lab_sight_changed(lab.make_sight())
	assert_push_error("during a Go")
	assert_eq(game_root._manual_play.get_reach(), 2)
	assert_eq(lab.get_lamp_radius(), 2, "the lab is put back")
	assert_eq(game_root._world_view.get_sight()._lamp.radius, 2, "the board draws the hero's")
	var marked: Array[String] = []
	for button in lab.get_lamp_buttons():
		if button.text.begins_with(MazeLab.CHOSEN_MARK):
			marked.append(button.text)
	assert_eq(marked, [MazeLab.CHOSEN_MARK + "2"] as Array[String], "only 2 is marked again")
	for tick in 50:
		if not game_root._is_playing_pass:
			break
		await wait_seconds(0.1)
	assert_false(game_root._is_playing_pass)
	assert_false(lab.get_lamp_buttons()[3].disabled, "free again")
	lab.choose_lamp(3)
	assert_eq(game_root._manual_play.get_reach(), 5)
	var kinds: Array[String] = []
	for event in game_root._manual_play.get_events():
		kinds.append(event.kind)
	assert_true(kinds.has(RunEvent.KIND_REACH_CHANGED))


## Every tile of the board is shown exactly when the hero's map knows it (remembered lamp).
func _assert_board_is_the_map(game_root: Node2D, when: String) -> void:
	var world_view: WorldView = game_root._world_view
	world_view._process(0.0)
	var known: Dictionary = game_root._manual_play.get_known()
	var wrong: Array[Vector2i] = []
	for y in game_root._world.height:
		for x in game_root._world.width:
			var tile := Vector2i(x, y)
			if world_view.get_sight().is_hidden(tile) == known.has(tile):
				wrong.append(tile)
	assert_true(wrong.is_empty(), "%s: the board shows the hero's map: %s" % [when, wrong])
	# And what it remembers is the map itself, not only what the lamp lights now.
	var remembered: Array = world_view.get_sight()._seen.keys()
	var map_tiles: Array = known.keys()
	remembered.sort()
	map_tiles.sort()
	assert_eq(remembered, map_tiles, "%s: the board remembers the hero's map" % when)


# Block 4.32 (`ADR-0047`): what the board remembers is the core's map, after a key move, a Go,
# a new reach and a restart.
func test_the_board_draws_exactly_the_heros_map():
	var game_root: Node2D = _create_game_root()
	assert_eq(game_root._world_view.get_sight().mode, Sight.Mode.LAMP_REMEMBERED)
	_assert_board_is_the_map(game_root, "at the start")
	game_root._on_move_attempted(Vector2i.DOWN)
	_assert_board_is_the_map(game_root, "after a key move")
	# Demo level: at (1, 2) facing down, the wall (2, 2) is on the left, so the rule steps
	# down to (1, 3) and the lamp lights new tiles: the board must learn them as it plays.
	var stepper := Rule.new(Rule.CONDITION_WALL_LEFT, Rule.ACTION_STEP)
	stepper.enabled = true
	game_root._rule_book.add(stepper)
	var known_before: int = game_root._manual_play.get_known().size()
	game_root._on_go_requested()
	assert_gt(game_root._manual_play.get_known().size(), known_before, "the Go lit new tiles")
	_assert_board_is_the_map(game_root, "after a Go")
	game_root._maze_lab.choose_lamp(0)
	game_root._maze_lab.choose_lamp(3)
	_assert_board_is_the_map(game_root, "after a new reach")
	game_root._on_restart_requested()
	_assert_board_is_the_map(game_root, "after a restart")
	game_root.free()


# Push review 2026-12-20-d: a pass's tiles are not shown before the move that finds them.
# Demo level, reach 2: down by key to (1, 2), then one Go of two steps, to (1, 3) and (1, 4).
# (3, 4) is three steps of walking from (1, 3) but two from (1, 4): only the second step
# finds it.
func test_a_tile_stays_dark_until_the_step_that_finds_it_plays():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	game_root.rule_seconds_per_step = 0.4
	add_child_autofree(game_root)
	game_root._on_move_attempted(Vector2i.DOWN)
	for condition in [Rule.CONDITION_WALL_LEFT, Rule.CONDITION_AT_CROSSROADS]:
		var stepper := Rule.new(condition, Rule.ACTION_STEP)
		stepper.enabled = true
		game_root._rule_book.add(stepper)
	var found_late := Vector2i(3, 4)
	var sight: Sight = game_root._world_view.get_sight()
	assert_false(sight._seen.has(found_late), "dark before the Go")
	game_root._on_go_requested()
	assert_true(game_root._manual_play.get_known().has(found_late), "the core found it")
	# The first step plays from 0.4 s, its tiles join at 0.8 s; the second step from 1.2 s.
	await wait_seconds(1.0)
	assert_true(game_root._is_playing_pass)
	# Switching the sight now changes only the drawing, not what has been shown (second
	# follow-up of push review 2026-12-20-d).
	game_root._maze_lab.choose_sight(0)
	game_root._maze_lab.choose_sight(1)
	assert_false(game_root._world_view.get_sight()._seen.has(found_late), "not yet")
	# And not drawn either: the board could show it without remembering it (its follow-up).
	assert_true(game_root._world_view.get_sight().is_hidden(found_late), "dark on the board")
	assert_true(game_root._world_view.get_sight()._seen.has(Vector2i(0, 4)), "the first's")
	await wait_seconds(1.4)
	assert_false(game_root._is_playing_pass)
	assert_true(game_root._world_view.get_sight()._seen.has(found_late), "shown with its step")
	assert_false(game_root._world_view.get_sight().is_hidden(found_late), "drawn now")


func test_restart_stops_a_playback():
	var game_root := _timed_game_root()
	game_root._on_go_requested()
	game_root._on_restart_requested()
	assert_false(game_root._is_playing_pass, "restart stops it")
	await wait_seconds(0.4)
	assert_eq(game_root._rule_panel.get_check(2), RuleCard.CHECK_NONE, "no marks come back")
	var strip: LogStrip = game_root._log_strip
	assert_eq(strip.entry_count(), 0, "the stopped pass writes nothing into the new run's log")
	var hero_grid: GridPos = game_root.get_node("WorldView/HeroView").get_grid_position()
	assert_eq(Vector2i(hero_grid.x, hero_grid.y), Vector2i(1, 1), "the hero stays on the start")


func test_the_view_switch_governs_cards_and_log_strip():
	var game_root: Node2D = _create_game_root()
	game_root._rule_panel.set_view("code")
	assert_eq(game_root._log_strip.get_view(), "code", "one switch for both (ADR-0019)")
	game_root.free()


func test_the_speed_control_paces_the_go_playback_too():
	var game_root: Node2D = _create_game_root()
	game_root.rule_seconds_per_step = 0.4
	var at_one: float = game_root._step_seconds()
	game_root._change_speed(1)
	assert_almost_eq(game_root._step_seconds(), at_one / 2.0, 0.0001, "2x halves each step")
	assert_true(game_root._speed_panel.visible, "always on screen, not only for the bear")
	game_root.free()


# Arrow keys and Space belong to the hero during play. A control that can take keyboard
# focus (by a click) swallows them: an arrow moves the focus to the next button instead of
# the hero, and Space presses the focused button instead of Go (the owner, 2026-12-07).
func test_no_control_on_screen_during_play_can_take_keyboard_focus():
	var game_root: Node2D = _create_game_root()
	var focusable: Array[String] = []
	_collect_focusable(game_root.get_node("HUD"), focusable)
	assert_eq(focusable, [] as Array[String], "every visible control is FOCUS_NONE in play")
	game_root.free()


func _collect_focusable(node: Node, found: Array[String]) -> void:
	if node is CanvasItem and not node.visible:
		return
	if node is Control and node.focus_mode != Control.FOCUS_NONE:
		found.append("%s (%s)" % [node.name, node.get_class()])
	for child in node.get_children():
		_collect_focusable(child, found)


# Push review, 2026-12-19 (X1, `ADR-0042`): in the playback a turn counts as a change, so
# waiting Gos are kept, and a bump does not. (When the pass ends the board takes the core's
# facing, so the nose is checked by the hand-bump test and the play check.)
func test_the_playback_counts_a_turn_as_a_change_and_a_bump_as_none():
	var game_root := _timed_game_root()
	game_root.rule_seconds_per_step = 0.0
	game_root._go_changes = 0
	game_root._play_pass(
		[RunEvent.turned(1, Rule.ACTION_TURN_LEFT, Vector2i.UP)] as Array[RunEvent]
	)
	assert_eq(game_root._go_changes, 1, "a turn")
	game_root._go_changes = 0
	var at := GridPos.new(0, 0)
	var bump := RunEvent.move(
		0, Vector2i.LEFT, MoveResult.blocked(at, MoveResult.BlockReason.WALL), 1
	)
	game_root._play_pass([bump] as Array[RunEvent])
	assert_eq(game_root._go_changes, 0, "a bump changes nothing")


# Push review, 2026-12-19: a bump by hand turns the drawn hero at once, as the core does.
func test_a_hand_bump_turns_the_drawn_hero():
	var game_root := _timed_game_root()
	for way in [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]:
		game_root._on_move_attempted(way)
		assert_eq(game_root._hero_view.get_facing(), game_root._manual_play.get_facing())


# Push review, 2026-12-19: a restart hides a roll still showing.
func test_a_restart_hides_the_roll():
	var game_root := _timed_game_root()
	game_root._hero_view.chance_view.show_roll([Vector2i.UP, Vector2i.RIGHT] as Array[Vector2i], 1)
	game_root._on_restart_requested()
	assert_false(game_root._hero_view.chance_view.is_showing())


# Push review, 2026-12-19: the panel's undo keeps as many edits as the config says.
func test_the_undo_limit_comes_from_the_program_config():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	var config := ProgramConfig.new()
	config.undo_limit = 3
	game_root.program_config = config
	add_child_autofree(game_root)
	# The editor screen's undo (`ADR-0044`) keeps as many edits as the config says.
	var editor: ProgramEditor = game_root._program_editor
	for count in [2, 3, 4, 5, 6]:
		editor.set_block_runs(0, RuleBlock.RUNS_TIMES, count)
	for count in [5, 4, 3]:
		assert_true(editor.undo())
		assert_eq(game_root._rule_book.get_repeat(), count)
	assert_false(editor.undo(), "three edits kept, no more")


# Push review, 2026-12-19: the no-run hint follows the program: removing the unfinished
# rule it names leaves the plain no-rules note.
func test_the_no_run_hint_follows_edits():
	var game_root := _timed_game_root()
	var panel: RulePanel = game_root._rule_panel
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.EMPTY))
	game_root._rule_book.restore(book)
	panel.set_book(game_root._rule_book)
	game_root._on_go_requested()
	assert_eq(panel.get_note(), game_root.UNFINISHED_RULE_NOTE % 1)
	panel.remove_rule(0)
	assert_eq(panel.get_note(), game_root.NO_RULES_NOTE)


func test_a_pass_that_changes_nothing_drops_the_waiting_gos():
	var game_root := _timed_game_root()
	game_root._on_go_requested()
	for press in 3:
		game_root._on_go_requested()
	assert_eq(game_root._rule_panel.get_queued(), 3, "the Go button shows 3 waiting")
	await wait_seconds(0.6)
	var checks := 0
	for event in game_root._manual_play.get_events():
		if event.kind == RunEvent.KIND_RULE_CHECKED:
			checks += 1
	assert_eq(checks, 2, "pass 1 moved; pass 2 changed nothing, so passes 3 to 5 never ran")
	assert_eq(game_root._rule_panel.get_queued(), 0)
	assert_true(game_root._rule_panel.get_note().contains("2 waiting Go presses were dropped"))


func test_rules_cannot_change_while_a_go_plays_back():
	var game_root := _timed_game_root()
	game_root._on_go_requested()
	var panel: RulePanel = game_root._rule_panel
	assert_true(panel.is_locked(), "locked while the pass plays back")
	panel.toggle_rule(0)
	assert_false(game_root._rule_book.get_rules()[0].enabled, "the switch is refused")
	await wait_seconds(0.4)
	assert_false(panel.is_locked(), "unlocked when it ends")
	panel.toggle_rule(0)
	assert_true(game_root._rule_book.get_rules()[0].enabled, "now the switch works")


func test_the_strip_lights_the_bears_first_step_while_it_walks():
	# A real, animated walk: the first cell must be lit before the first step ends.
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.3
	game_root.rule_seconds_per_step = 0.0
	add_child_autofree(game_root)
	# Demo level: start (1, 1), goal (4, 3).
	for direction in [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.DOWN,
		Vector2i.RIGHT,
		Vector2i.DOWN
	]:
		game_root._on_move_attempted(direction)
	assert_true(game_root._has_won)
	game_root._give_map_to_bear()
	await wait_seconds(0.1)
	assert_eq(game_root._log_strip.get_highlight(), 0, "step 1 is lit while the bear takes it")


func _win_demo_level(game_root: Node2D) -> void:
	# Demo level: start (1, 1), goal (4, 3); the first Right is a bump, so the route has
	# eight lines.
	var path := [
		Vector2i.RIGHT,
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.DOWN,
		Vector2i.RIGHT,
		Vector2i.DOWN
	]
	for direction in path:
		game_root._on_move_attempted(direction)


func _key(keycode: Key, shift := false) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	event.shift_pressed = shift
	return event


# Space pressed by habit used to press the focused "Play again" and restart the same maze
# (block 4.1r). The win screen now waits: Space does nothing, Enter goes to the next maze.
func test_the_win_screen_waits_for_a_choice_and_enter_goes_on():
	var game_root: Node2D = _create_game_root()
	_win_demo_level(game_root)
	game_root._give_map_to_bear()
	var overlay: WinOverlay = game_root.get_node("HUD/WinOverlay")
	assert_true(overlay.visible, "the score shows")
	for button in overlay.find_children("*", "Button", true, false):
		assert_eq(button.focus_mode, Control.FOCUS_NONE, "%s cannot take focus" % button.name)
	game_root._unhandled_key_input(_key(KEY_SPACE))
	assert_true(overlay.visible, "Space leaves the score up")
	game_root._unhandled_key_input(_key(KEY_ENTER))
	assert_false(overlay.visible, "Enter closes it")
	var hero: GridPos = game_root.get_current_grid_position()
	assert_eq(Vector2i(hero.x, hero.y), Vector2i(1, 1), "the next run starts on the start tile")
	game_root.free()


# The owner, 2026-12-07: Down goes to the next move, Up to the one before; Shift stretches.
func test_down_and_up_step_the_map_selection_and_shift_stretches_it():
	var game_root: Node2D = _create_game_root()
	_win_demo_level(game_root)
	var editor: MapEditorPanel = game_root._map_editor
	var list: ItemList = editor._list
	assert_true(editor.visible, "the map editor opens at the exit")
	editor.step_selection(1, false)
	assert_eq(Array(list.get_selected_items()), [0], "the first Down selects line 1")
	assert_true(editor._cut_button.disabled == false, "line 1 is the bump, so it can be cut")
	editor.step_selection(1, false)
	assert_eq(Array(list.get_selected_items()), [1], "Down moves to line 2")
	editor.step_selection(-1, false)
	assert_eq(Array(list.get_selected_items()), [0], "Up moves back to line 1")
	editor.step_selection(1, true)
	editor.step_selection(1, true)
	assert_eq(Array(list.get_selected_items()), [0, 1, 2], "Shift keeps line 1 and stretches")
	editor.step_selection(-1, false)
	assert_eq(Array(list.get_selected_items()), [1], "a plain Up drops the stretch")
	for step in 10:
		editor.step_selection(-1, false)
	assert_eq(Array(list.get_selected_items()), [0], "Up stops at the first line")
	game_root.free()


func _key_up(keycode: Key) -> InputEventKey:
	var event := _key(keycode)
	event.pressed = false
	return event


# Block 4.1t: the waiting Gos show in large type, and Esc drops them while the pass
# playing now finishes.
func test_esc_drops_the_waiting_gos_and_the_current_pass_finishes():
	var game_root := _timed_game_root()
	game_root._unhandled_key_input(_key(KEY_SPACE))
	game_root._unhandled_key_input(_key_up(KEY_SPACE))
	game_root._unhandled_key_input(_key(KEY_SPACE))
	game_root._unhandled_key_input(_key_up(KEY_SPACE))
	game_root._unhandled_key_input(_key(KEY_SPACE))
	game_root._unhandled_key_input(_key_up(KEY_SPACE))
	assert_eq(game_root._queued_gos, 2, "two presses wait behind the running pass")
	assert_eq(
		game_root._rule_panel.get_queue_text(),
		"2 more Gos waiting  (Esc stops)",
		"the large counter names the count and the way out"
	)
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_eq(game_root._queued_gos, 0, "Esc drops them")
	assert_eq(game_root._rule_panel.get_queue_text(), "", "the counter goes")
	assert_eq(game_root._rule_panel.get_note(), "Stopped: 2 waiting Go presses dropped.")
	assert_true(game_root._is_playing_pass, "the pass playing now goes on")
	await wait_seconds(0.4)
	assert_false(game_root._is_playing_pass, "and finishes, with no pass after it")


# Block 4.1t: holding Space adds Gos at the move keys' pace; releasing it stops them.
func test_holding_space_adds_gos_at_the_move_keys_pace():
	var game_root := _timed_game_root()
	var controls: ControlsConfig = game_root._controls
	game_root._unhandled_key_input(_key(KEY_SPACE))
	assert_true(game_root._is_playing_pass, "the press runs a pass")
	game_root.tick_go_hold(controls.move_repeat_delay - 0.01)
	assert_eq(game_root._queued_gos, 0, "no repeat before the delay")
	game_root.tick_go_hold(0.01 + controls.move_repeat_interval * 2)
	assert_eq(game_root._queued_gos, 3, "one at the delay, then one per interval")
	game_root._unhandled_key_input(_key_up(KEY_SPACE))
	game_root.tick_go_hold(1.0)
	assert_eq(game_root._queued_gos, 3, "releasing Space stops adding")


func _pass_events(game_root: Node2D) -> int:
	var count := 0
	for event in game_root._manual_play.get_events():
		if event.kind == RunEvent.KIND_PASS_STARTED:
			count += 1
	return count


# ADR-0021: one Go plays every pass of a Repeat card, and the pass line clears after.
func test_one_go_plays_every_pass_of_a_repeat():
	var game_root: Node2D = _create_game_root()
	game_root._rule_panel.toggle_rule(1)
	game_root._rule_book.set_repeat(3)
	game_root._on_go_requested()
	assert_eq(_pass_events(game_root), 3, "three passes from one Go")
	assert_false(game_root._is_playing_pass, "and the playback ended")
	assert_eq(game_root._rule_panel.get_repeat_text(), "Repeat ×3", "no pass shown after")
	game_root.free()


# ADR-0021: Esc during a Repeat ends the loop after the pass playing now.
func test_esc_ends_a_repeat_after_the_pass_playing_now():
	var game_root := _timed_game_root()
	game_root._rule_book.set_repeat(5)
	game_root._unhandled_key_input(_key(KEY_SPACE))
	game_root._unhandled_key_input(_key_up(KEY_SPACE))
	assert_eq(game_root._rule_panel.get_repeat_text(), "Repeat ×5   left: 4")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_eq(game_root._rule_panel.get_note(), "Stopped: the loop ends after this pass.")
	await wait_seconds(0.6)
	assert_false(game_root._is_playing_pass, "the loop ended")
	assert_eq(_pass_events(game_root), 1, "after pass 1")


# The program column is fixed; anything wider pushes Go and Done off the screen. A long
# Python header once did (2026-12-07), so the widest state, editing with a Repeat card,
# must still fit.
func test_the_rule_panel_fits_its_column_with_a_repeat():
	var game_root := _timed_game_root()
	game_root._rule_panel.set_repeat(RuleBook.REPEAT_MAX)
	await wait_process_frames(2)
	var panel: RulePanel = game_root._rule_panel
	var column := panel.offset_right - panel.offset_left
	assert_lte(panel.get_combined_minimum_size().x, column, "the panel fits its column")


# Block 4.1m (`ADR-0031`): the Code view's library pages show the files as they are, and
# fit the column.
func test_the_code_view_shows_each_library_file_as_it_is_and_fits():
	var game_root := _timed_game_root()
	var panel: RulePanel = game_root._rule_panel
	panel.set_view("code")
	assert_eq(panel.get_code_page(), RulePanel.CODE_PAGE_PROGRAM, "the program comes first")
	assert_true(panel.get_python().begins_with(RuleBook.PYTHON_HEADER))
	var column := panel.offset_right - panel.offset_left
	for level in HeroLibrarySource.LEVELS:
		panel.set_code_page(level)
		await wait_process_frames(2)
		var file := FileAccess.get_file_as_string("res://hero_library/%s.py" % level)
		assert_gt(file.length(), 0, "%s.py is readable" % level)
		assert_eq(panel.get_python(), file, "%s is shown as it is" % level)
		assert_lte(panel.get_combined_minimum_size().x, column, "%s fits the column" % level)
	panel.set_view(RuleCard.VIEW_PICTURES)
	assert_false(panel.is_code_page_row_visible(), "the page buttons belong to the Code view")


# Block 4.1n (`ADR-0032`): the Code view marks the line being read and scrolls to it.
func test_the_code_view_marks_and_scrolls_to_the_line_being_read():
	var game_root := _timed_game_root()
	var panel: RulePanel = game_root._rule_panel
	var book := RuleBook.new()
	for count in 30:
		book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK))
	panel.set_book(book)
	panel.set_view("code")
	await wait_process_frames(2)
	panel.show_check(30, false)
	await wait_process_frames(3)
	var lines := panel.get_python().split("\n")
	var marked := []
	for line in lines:
		if line.ends_with(RulePanel.POINTER_NOTE):
			marked.append(line)
	assert_eq(marked, ["if hero.dead_end():  # no  " + RulePanel.POINTER_NOTE], "rule 30 only")
	# The header is line 0; rule n's if line is 1 + 2 * (n - 1): rule 30 is line 59.
	assert_true(lines[59].ends_with(RulePanel.POINTER_NOTE), "the marked line is rule 30's")
	var line_height: float = (
		panel._python.get_line_height() + panel._python.get_theme_constant("line_spacing")
	)
	var line_top: float = (
		panel._python.position.y + 59 * line_height - panel._scroll.scroll_vertical
	)
	assert_between(line_top, 0.0, panel._scroll.size.y - line_height, "the line is in view")
	panel.end_checks()
	assert_false(panel.get_python().contains(RulePanel.POINTER_NOTE), "gone when the Go ends")


# Block 4.23: the board shows a crumb on every tile the hero walked, and a restart leaves
# only the start's.
func test_the_board_shows_crumbs_where_the_hero_walked_and_a_restart_clears_them():
	# The helper has already walked up and left from the start.
	var game_root := _timed_game_root()
	for way in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		game_root._on_move_attempted(way)
	var walked: Array[Vector2i] = game_root._manual_play.get_crumbs()
	assert_gt(walked.size(), 2, "several tiles walked")
	assert_eq(game_root._world_view.get_crumbs(), walked, "the board shows the core's crumbs")
	game_root._on_restart_requested()
	var start: GridPos = game_root.get_current_grid_position()
	assert_eq(
		game_root._world_view.get_crumbs(),
		[Vector2i(start.x, start.y)] as Array[Vector2i],
		"after a restart only the start's"
	)


## Every `RuleCard` under `node`.
func _rule_cards(node: Node) -> Array:
	var found := []
	for child in node.get_children():
		if child is RuleCard:
			found.append(child)
		found.append_array(_rule_cards(child))
	return found


## Every `EditRuleCard` under `node`.
func _edit_cards(node: Node) -> Array:
	var found := []
	for child in node.get_children():
		if child is EditRuleCard:
			found.append(child)
		found.append_array(_edit_cards(child))
	return found


# The "missed" mark (`ADR-0035`), through the real screen: on the card and in the Code view.
func test_a_rule_checked_too_early_shows_too_late_on_its_card_and_in_code():
	var game_root: Node2D = load("res://src/views/game_root.tscn").instantiate()
	var level := LevelData.new()
	level.width = 4
	level.height = 4
	level.start = Vector2i(0, 0)
	level.goal = Vector2i(2, 3)
	level.tile_size = 0.0
	var walls: Array[Vector2i] = [
		Vector2i(3, 0),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Vector2i(3, 1),
		Vector2i(0, 3),
		Vector2i(1, 3),
		Vector2i(3, 3)
	]
	level.walls = walls
	game_root.level_data = level
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.rule_seconds_per_step = 0.0
	add_child_autofree(game_root)
	var panel: RulePanel = game_root._rule_panel
	for index in 3:
		panel.toggle_rule(index)
	for direction in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.LEFT]:
		game_root._on_move_attempted(direction)
	game_root._on_go_requested()
	assert_eq(panel.get_check(1), RuleCard.CHECK_MISSED, "rule 1: too late")
	var card: RuleCard = _rule_cards(panel._rows.get_child(0))[0]
	assert_eq(card.get_check(), RuleCard.CHECK_MISSED, "the card itself shows too late")
	assert_eq(panel.get_check(3), RuleCard.CHECK_YES, "rule 3 turned back")
	panel.set_view("code")
	assert_true(panel.get_python().contains("# " + RulePanel.MISSED_NOTE), "the Code view says it")


func test_a_missing_library_file_says_so_instead_of_showing_nothing():
	var source := HeroLibrarySource.new("res://no_such_folder")
	assert_eq(source.read(HeroLibrarySource.LEVEL_CHILD), HeroLibrarySource.MISSING_TEXT)
	assert_push_error("cannot read")


# Push review, 2026-12-07: Esc must also end a Space that is still held, or the next
# repeat refills the queue.
func test_esc_while_space_is_held_stops_adding_gos():
	var game_root := _timed_game_root()
	var controls: ControlsConfig = game_root._controls
	game_root._unhandled_key_input(_key(KEY_SPACE))
	game_root.tick_go_hold(controls.move_repeat_delay + controls.move_repeat_interval)
	assert_eq(game_root._queued_gos, 2, "the held Space has added two")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	game_root.tick_go_hold(1.0)
	assert_eq(game_root._queued_gos, 0, "Esc emptied the queue and Space adds no more")


# Push review, 2026-12-07: in the campaign (no fixed level), Enter on the win screen goes
# to the next maze, not the same one again.
func test_enter_on_the_win_screen_goes_to_the_next_campaign_maze():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	game_root._ready()
	assert_eq(game_root._level_index, 0, "the campaign starts on its first maze")
	game_root._has_won = true
	game_root._win_overlay.show_overlay()
	var first := Vector2i(game_root._world.width, game_root._world.height)
	game_root._unhandled_key_input(_key(KEY_ENTER))
	assert_eq(game_root._level_index, 1, "Enter moved to the second maze")
	assert_false(game_root._win_overlay.visible)
	# The index alone passes even if the old maze stays on screen: check the world built.
	var second: LevelData = load(game_root.LEVEL_PATHS[1])
	var expected: GridWorld = second.create_world(1)
	var shown := Vector2i(game_root._world.width, game_root._world.height)
	assert_eq(shown, Vector2i(expected.width, expected.height), "the second maze is built")
	assert_ne(shown, first, "and it is not the first one")
	game_root.free()


# Push review, 2026-12-07: the arrows reach the map list through real key events, not
# only through `step_selection`.
func test_arrow_keys_reach_the_focused_map_list():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	add_child_autofree(game_root)
	_win_demo_level(game_root)
	await wait_process_frames(2)
	var list: ItemList = game_root._map_editor._list
	assert_true(list.has_focus(), "the list takes the keys when it opens")
	# Checked after every key: Godot's own list also selects a range on Shift+Down, so only
	# the plain arrows prove the handler is there.
	var steps := [
		[_key(KEY_DOWN), [0]],
		[_key(KEY_DOWN), [1]],
		[_key(KEY_UP), [0]],
		[_key(KEY_DOWN, true), [0, 1]],
	]
	for step in steps:
		get_viewport().push_input(step[0])
		await wait_process_frames(1)
		assert_eq(Array(list.get_selected_items()), step[1], "after %s" % step[0].as_text())


# Push review follow-up, 2026-12-07: the Go button runs while editing, so Esc must stop
# that Repeat too.
func test_esc_stops_a_repeat_started_from_the_go_button_while_editing():
	var game_root := _timed_game_root()
	game_root._rule_panel.set_editing(true)
	game_root._rule_book.set_repeat(5)
	game_root._rule_panel.go_requested.emit()
	assert_true(game_root._is_playing_pass, "the Go button runs while editing")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	assert_eq(game_root._rule_panel.get_note(), "Stopped: the loop ends after this pass.")
	await wait_seconds(0.8)
	assert_false(game_root._is_playing_pass)
	assert_eq(_pass_events(game_root), 1, "only pass 1 ran")


# Push review follow-up: a pass with no rule on still takes a step, so it is seen and Esc
# can stop the loop.
func test_an_empty_repeat_plays_each_pass_and_can_be_stopped():
	var game_root := _timed_game_root()
	game_root._rule_panel.toggle_rule(1)
	game_root._rule_book.set_repeat(20)
	game_root._on_go_requested()
	assert_true(game_root._is_playing_pass, "pass 1 is still on screen")
	assert_eq(game_root._rule_panel.get_repeat_text(), "Repeat ×20   left: 19")
	game_root._unhandled_key_input(_key(KEY_ESCAPE))
	await wait_seconds(0.3)
	assert_false(game_root._is_playing_pass)
	assert_eq(_pass_events(game_root), 1, "Esc stopped it after pass 1")


# Push review follow-up: what she sees on each pass, not only the core's events. The count
# goes down one per pass, and the hero and the strip end where the core does.
func test_each_repeat_pass_shows_its_count_and_the_screen_follows_the_core():
	var game_root := _timed_game_root()
	game_root._rule_book.set_repeat(3)
	var seen: Array[String] = []
	game_root._on_go_requested()
	while game_root._is_playing_pass:
		var text: String = game_root._rule_panel.get_repeat_text()
		if seen.is_empty() or seen[-1] != text:
			seen.append(text)
		await wait_process_frames(1)
	assert_eq(
		seen,
		["Repeat ×3   left: 2", "Repeat ×3   left: 1", "Repeat ×3   left: 0"] as Array[String],
		"one line per pass, counting down"
	)
	var core: GridPos = game_root.get_current_grid_position()
	var hero: GridPos = game_root.get_node("WorldView/HeroView").get_grid_position()
	assert_true(hero.equals(core), "the hero stands where the core put it")
	var rule_moves := 0
	for event in game_root._manual_play.get_events():
		if event.kind == RunEvent.KIND_MOVE and event.get_fields().get("rule", 0) > 0:
			rule_moves += 1
	assert_gt(rule_moves, 0, "the walker moved")
	assert_eq(
		game_root._log_strip.entry_count(),
		rule_moves + 3,
		"two key presses, one Go cell (ADR-0026), then every rule move"
	)


# ADR-0024: one Go plays until stuck; the round limit comes from config/program.tres.
func test_one_go_repeats_until_stuck():
	var game_root: Node2D = _create_game_root()
	var program: ProgramConfig = load(game_root.PROGRAM_PATH)
	assert_gt(program.round_limit, 0, "the limit is configured")
	# Into the corridor first, as the timed tests do: the walker is stuck on the start tile.
	game_root._on_move_attempted(Vector2i.UP)
	game_root._on_move_attempted(Vector2i.LEFT)
	game_root._rule_panel.toggle_rule(1)
	game_root._rule_book.set_until_stuck(true)
	game_root._on_go_requested()
	assert_false(game_root._is_playing_pass, "the run ended")
	assert_true(
		game_root._manual_play.is_stuck() or game_root._has_won, "it ended stuck or at the goal"
	)
	assert_gt(_pass_events(game_root), 1, "more than one round from one Go")
	game_root.free()


func test_the_round_limit_shows_a_note():
	var game_root: Node2D = _create_game_root()
	var events: Array[RunEvent] = [RunEvent.loop_limit_reached(30)]
	game_root._play_pass(events)
	assert_eq(
		game_root._rule_panel.get_note(),
		"Stopped after 30 rounds: the hero never got stuck. Is it going back and forth?"
	)
	game_root.free()


# ADR-0025: a Go shows a skipped rule on its card.
func test_a_go_shows_a_skipped_rule():
	var game_root: Node2D = _create_game_root()
	game_root._on_move_attempted(Vector2i.UP)
	game_root._on_move_attempted(Vector2i.LEFT)
	var rules: Array[Rule] = game_root._rule_book.get_rules()
	game_root._rule_panel.toggle_rule(1)
	game_root._rule_panel.toggle_rule(2)
	game_root._rule_panel.set_otherwise(2, true)
	game_root._on_go_requested()
	assert_eq(game_root._rule_panel.get_check(2), RuleCard.CHECK_YES, "the walker held")
	assert_eq(
		game_root._rule_panel.get_check(3), RuleCard.CHECK_SKIPPED, "so turn back was skipped"
	)
	assert_eq(rules.size(), 3)
	game_root.free()


func _strip_text(game_root: Node2D) -> String:
	return game_root._log_strip.describe()


# ADR-0026: a Go with no rule on still leaves a cell, marked "nothing happened", and a note.
func test_a_go_with_no_rule_on_says_nothing_happened():
	var game_root: Node2D = _create_game_root()
	game_root._on_go_requested()
	assert_eq(_strip_text(game_root), "# Go: nothing happened", "one Go cell, marked empty")
	assert_eq(
		game_root._rule_panel.get_note(),
		"No rule is switched on. Press 1-9 or Edit rules to switch one on."
	)
	game_root.free()


# ADR-0026: a Go that moves keeps a plain Go cell before its moves; a Repeat run is one Go.
func test_a_go_cell_starts_each_go_once_even_for_a_repeat():
	var game_root: Node2D = _create_game_root()
	game_root._on_move_attempted(Vector2i.UP)
	game_root._on_move_attempted(Vector2i.LEFT)
	game_root._rule_panel.toggle_rule(1)
	game_root._rule_book.set_repeat(3)
	game_root._on_go_requested()
	var text := _strip_text(game_root)
	assert_eq(text.count("# Go"), 1, "one Go cell for the whole Repeat run")
	assert_false(text.contains("nothing happened"), "this Go moved the hero")
	assert_true(text.find("# Go") < text.find("rule 2:"), "the Go cell comes before its moves")
	assert_eq(game_root._rule_panel.get_note(), "", "rules are on: no note")
	game_root.free()


## A 5x3 level: a 3x3 ring round one wall, where the walker always has one way on and never
## gets stuck; the goal sits apart behind a wall column.
func _ring_level() -> LevelData:
	var level := LevelData.new()
	level.width = 5
	level.height = 3
	level.start = Vector2i(0, 0)
	level.goal = Vector2i(4, 0)
	level.tile_size = 0.0
	level.walls = (
		[
			Vector2i(1, 1),
			Vector2i(3, 0),
			Vector2i(3, 1),
			Vector2i(3, 2),
			Vector2i(4, 1),
			Vector2i(4, 2)
		]
		as Array[Vector2i]
	)
	return level


func _ring_root(step_seconds: float, config: ProgramConfig = null) -> Node2D:
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = _ring_level()
	game_root.program_config = config
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	game_root.rule_seconds_per_step = step_seconds
	add_child_autofree(game_root)
	game_root._on_move_attempted(Vector2i.RIGHT)
	game_root._rule_panel.toggle_rule(1)
	game_root._rule_book.set_until_stuck(true)
	return game_root


# Push review, 2026-12-08: the round limit from the scene's program config, through the
# real Go button.
func test_the_go_button_stops_an_endless_loop_at_the_configured_round_limit():
	var config := ProgramConfig.new()
	config.round_limit = 5
	var game_root := _ring_root(0.0, config)
	game_root._rule_panel._go_button.pressed.emit()
	assert_eq(_pass_events(game_root), 5, "five rounds: the configured limit, never stuck")
	assert_eq(
		game_root._rule_panel.get_note(),
		"Stopped after 5 rounds: the hero never got stuck. Is it going back and forth?"
	)


# Push review, 2026-12-08: a waiting Go must not wipe the round-limit note; the limit drops
# the waiting Gos and hands control back.
func test_the_round_limit_note_survives_a_waiting_go():
	var config := ProgramConfig.new()
	config.round_limit = 3
	var game_root := _ring_root(0.01, config)
	game_root._on_go_requested()
	game_root._on_go_requested()
	assert_eq(game_root._queued_gos, 1, "one Go waits")
	while game_root._is_playing_pass:
		await wait_process_frames(1)
	assert_eq(game_root._queued_gos, 0, "the limit dropped it")
	assert_eq(_pass_events(game_root), 3, "the waiting Go did not run")
	assert_string_starts_with(game_root._rule_panel.get_note(), "Stopped after 3 rounds")


# Push review, 2026-12-08: a Go started from the editor shows what the play view shows: a
# skipped card with the pointer on it, `# skipped` and the round in the preview.
func test_a_go_shows_skips_and_rounds_in_the_panel():
	var game_root := _timed_game_root()
	var panel: RulePanel = game_root._rule_panel
	panel.toggle_rule(2)
	panel.set_otherwise(2, true)
	game_root._rule_book.set_until_stuck(true)
	panel._go_button.pressed.emit()
	var seen := false
	while game_root._is_playing_pass and not seen:
		seen = panel.get_check(3) == RuleCard.CHECK_SKIPPED
		if not seen:
			await wait_process_frames(1)
	assert_true(seen, "rule 3 was skipped: the walker held")
	assert_eq(panel.get_pointer(), 3, "the pointer is on it")
	var cards := panel.find_children("*", "RuleCard", true, false)
	assert_eq((cards[2] as RuleCard).get_check(), RuleCard.CHECK_SKIPPED, "its card shows it")
	assert_true(panel.get_python().contains("hero.dead_end():  # skipped"), "so does the preview")
	assert_true(panel.get_python().contains("while not hero.stuck():  # round "), "and the round")


# The owner, 2026-12-08: stepping down a long map list scrolls it with the selection.
func test_stepping_down_a_long_map_list_keeps_the_line_in_view():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	add_child_autofree(game_root)
	# About 90 lines at 27 px: taller than the list in any window this test runs in.
	for i in 40:
		game_root._on_move_attempted(Vector2i.UP)
		game_root._on_move_attempted(Vector2i.DOWN)
	_win_demo_level(game_root)
	await wait_process_frames(2)
	var editor: MapEditorPanel = game_root._map_editor
	var list: ItemList = editor._list
	assert_gt(list.item_count, 80, "a long route")
	for i in 80:
		editor.step_selection(1, false)
	await wait_process_frames(1)
	var line := list.get_item_rect(79)
	assert_gt(line.end.y, list.size.y, "line 80 starts below the list's bottom edge")
	var top: float = list.get_v_scroll_bar().value
	assert_true(line.position.y >= top and line.end.y <= top + list.size.y, "line 80 shows")
	for i in 70:
		editor.step_selection(-1, false)
	await wait_process_frames(1)
	var up := list.get_item_rect(9)
	var up_top: float = list.get_v_scroll_bar().value
	assert_true(up.position.y >= up_top and up.end.y <= up_top + list.size.y, "back up: 10 shows")


func _corridor_level() -> LevelData:
	var level := LevelData.new()
	level.width = 3
	level.height = 1
	level.start = Vector2i(0, 0)
	level.goal = Vector2i(2, 0)
	level.tile_size = 0.0
	level.walls = [] as Array[Vector2i]
	return level


# Push review follow-up: the Go cell's two forms with rules on: a rule that says no leaves
# "nothing happened"; a Go that only chalks is a change.
func test_a_go_cell_with_rules_on_marks_only_a_go_that_changed_nothing():
	var game_root: Node2D = _create_game_root()
	game_root._rule_panel.toggle_rule(2)
	game_root._on_go_requested()
	assert_eq(_strip_text(game_root), "# Go: nothing happened", "dead end said no")
	game_root.free()
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var chalker: Node2D = scene.instantiate()
	chalker.level_data = _corridor_level()
	chalker.telemetry_enabled = false
	chalker.progress_directory = "user://test_progress"
	chalker.run_log_directory = ""
	chalker.program_directory = ""
	chalker.bear_seconds_per_step = 0.0
	chalker.rule_seconds_per_step = 0.0
	chalker._ready()
	chalker._rule_panel.toggle_rule(0)
	chalker._on_go_requested()
	assert_eq(_strip_text(chalker), "# Go | rule 1: hero.chalk_here()", "chalk is a change")
	chalker.free()


# Push review follow-up: the no-rules hint goes once a rule is on, and stays beside a
# dropped-queue note while none is.
func test_the_no_rules_hint_follows_the_switches():
	var game_root: Node2D = _create_game_root()
	game_root._on_go_requested()
	assert_eq(game_root._rule_panel.get_note(), game_root.NO_RULES_NOTE)
	game_root._rule_panel.toggle_rule(0)
	assert_eq(game_root._rule_panel.get_note(), "", "a rule is on: the hint is gone")
	game_root.free()
	var timed := _timed_game_root()
	timed._rule_panel.toggle_rule(1)
	timed._rule_book.set_repeat(2)
	timed._on_go_requested()
	timed._on_go_requested()
	while timed._is_playing_pass:
		await wait_process_frames(1)
	var note: String = timed._rule_panel.get_note()
	assert_string_contains(note, "waiting Go presses were dropped")
	assert_string_contains(note, timed.NO_RULES_NOTE)


# Push review follow-up: held Space must not restart a loop the round limit stopped.
func test_held_space_does_not_restart_a_loop_stopped_at_the_limit():
	var config := ProgramConfig.new()
	config.round_limit = 3
	var game_root := _ring_root(0.01, config)
	game_root._unhandled_key_input(_key(KEY_SPACE))
	while game_root._is_playing_pass:
		await wait_process_frames(1)
	game_root.tick_go_hold(1.0)
	assert_false(game_root._is_playing_pass, "no new Go from the held key")
	assert_eq(_pass_events(game_root), 3, "still three rounds")


# Push review follow-up: Shift-click after stepping with the keys stretches from the keys'
# line.
func test_shift_click_stretches_from_the_line_the_keys_chose():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root.bear_seconds_per_step = 0.0
	add_child_autofree(game_root)
	_win_demo_level(game_root)
	await wait_process_frames(2)
	var editor: MapEditorPanel = game_root._map_editor
	var list: ItemList = editor._list
	for i in 3:
		editor.step_selection(1, false)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.shift_pressed = true
	click.position = list.get_item_rect(4).get_center()
	editor._on_list_input(click)
	assert_eq(Array(list.get_selected_items()), [2, 3, 4], "lines 3 to 5")


# Block 4.8 (`ADR-0036`): the maze lab's ] makes the same seed again, harder.
func test_lab_keys_remake_the_maze_harder_from_the_same_seed():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	var level := LevelData.new()
	level.maze_cols = 10
	level.maze_rows = 6
	level.maze_seed = 7
	level.difficulty = 50
	level.tile_size = 0.0
	game_root.level_data = level
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root._ready()
	assert_eq(game_root._world.get_walls(), level.create_world(0, 50).get_walls())
	assert_eq(game_root._maze_seed, 7, "a level's fixed seed is the one telemetry gets")
	game_root._unhandled_key_input(_key(KEY_BRACKETRIGHT))
	assert_eq(game_root._maze_lab.effective_difficulty(), 60)
	assert_eq(game_root._world.get_walls(), level.create_world(0, 60).get_walls(), "remade at 60")
	assert_true(game_root._maze_lab.is_panel_open(), "the readout opens to show the new number")
	var hero: GridPos = game_root.get_current_grid_position()
	assert_eq(Vector2i(hero.x, hero.y), Vector2i(1, 1), "the hero starts again")
	# Block 4.14: Bigger keeps the seed and the lab's 60.
	game_root._maze_lab.get_bigger_button().pressed.emit()
	assert_eq(game_root._world.width, 2 * 15 + 1, "15 cells across")
	assert_eq(game_root._world.get_walls(), level.create_world(7, 60, Vector2i(15, 9)).get_walls())
	assert_true(game_root._maze_lab.get_new_maze_button().disabled, "the level fixes its seed")
	game_root.free()


# Block 4.14: New maze draws a fresh seed and keeps the lab's size and difficulty.
func test_lab_new_maze_keeps_the_lab_size_and_difficulty():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	var level := LevelData.new()
	level.maze_cols = 10
	level.maze_rows = 6
	level.difficulty = 50
	level.tile_size = 0.0
	game_root.level_data = level
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root._ready()
	var lab: MazeLab = game_root._maze_lab
	lab.get_bigger_button().pressed.emit()
	lab.get_harder_button().pressed.emit()
	var first: int = game_root._maze_seed
	lab.get_new_maze_button().pressed.emit()
	var fresh: int = game_root._maze_seed
	assert_ne(fresh, first, "a fresh seed")
	assert_eq(lab.effective_size(), Vector2i(15, 9), "the lab's size stays")
	assert_eq(lab.effective_difficulty(), 60, "the lab's difficulty stays")
	assert_eq(
		game_root._world.get_walls(), level.create_world(fresh, 60, Vector2i(15, 9)).get_walls()
	)
	assert_string_contains(lab.get_text(), "seed %d" % fresh)
	game_root.free()


# Block 4.31 (`ADR-0046`): the game opens in the remembered lamp, the lab's Sight row says
# so, and V steps on to the lamp alone and then back to the full map.
func test_the_game_opens_in_the_remembered_lamp():
	var game_root: Node2D = _create_game_root()
	var world_view: WorldView = game_root._world_view
	world_view._process(0.0)
	# Demo level: start (1, 1), goal (4, 3); the lamp's 2 steps do not reach the goal.
	assert_eq(world_view.get_sight().mode, Sight.Mode.LAMP_REMEMBERED)
	assert_true(world_view.get_sight().is_hidden(Vector2i(4, 3)), "the goal starts dark")
	assert_eq(world_view.get_sight()._lamp.radius, 2, "the lab's default lamp size")
	var chosen: Array[String] = []
	for button in game_root._maze_lab.get_sight_buttons():
		if button.text.begins_with(MazeLab.CHOSEN_MARK):
			chosen.append(button.text)
	assert_eq(chosen, [MazeLab.CHOSEN_MARK + "Lamp, remembered"] as Array[String])
	game_root._unhandled_key_input(_key(KEY_V))
	assert_eq(world_view.get_sight().mode, Sight.Mode.LAMP_ONLY)
	game_root._unhandled_key_input(_key(KEY_V))
	assert_eq(world_view.get_sight().mode, Sight.Mode.FULL, "one switch back to the full map")
	game_root.free()


# Blocks 4.9 and 4.10 (`ADR-0037`, `ADR-0038`): M changes the look; the lamp is on from the
# start (`ADR-0046`), the exit lights the whole maze, and a restart forgets what it showed.
func test_lab_keys_change_the_look_and_the_sight():
	var game_root: Node2D = _create_game_root()
	var world_view: WorldView = game_root._world_view
	game_root._unhandled_key_input(_key(KEY_M))
	assert_eq(world_view.style.display_name, "Lines")
	assert_true(world_view._painter is LineWallPainter)
	world_view._process(0.0)
	# Demo level: start (1, 1), goal (4, 3); the lamp's 2 steps do not reach the goal.
	var goal := Vector2i(4, 3)
	assert_eq(world_view.get_sight().mode, Sight.Mode.LAMP_REMEMBERED)
	assert_false(world_view.get_sight().is_hidden(Vector2i(1, 2)), "lit next to the hero")
	assert_true(world_view.get_sight().is_hidden(goal), "the goal is out of the lamp's reach")
	_win_demo_level(game_root)
	assert_false(world_view.get_sight().is_hidden(goal), "the exit lights the whole maze")
	game_root._unhandled_key_input(_key(KEY_L))
	world_view._process(0.0)
	# The hero stands on the goal; the start is 7 steps away, beyond the new lamp's 3.
	assert_false(
		world_view.get_sight().is_hidden(Vector2i(1, 1)), "a new lamp size keeps the exit's light"
	)
	var walls_before: Array[Vector2i] = game_root._world.get_walls()
	game_root._unhandled_key_input(_key(KEY_BRACKETRIGHT))
	assert_true(game_root._has_won, "the win state stays: ] waits for her choice")
	assert_eq(game_root._maze_lab.effective_difficulty(), LevelData.LEGACY, "no change")
	assert_eq(game_root._world.get_walls(), walls_before)
	assert_false(game_root._maze_lab.can_remake(), "the lab waits meanwhile")
	game_root._on_replay_requested()
	assert_true(game_root._maze_lab.can_remake(), "and is free again on replay")
	world_view._process(0.0)
	assert_true(world_view.get_sight().is_hidden(goal), "a new run forgets it")
	game_root.free()


# Blocks 4.18 and 4.19 (`ADR-0039`): each angle turns the board and keeps it, wall tops
# included, inside the area beside the program; the 3D peek covers that area instead.
func test_lab_views_turn_the_board_and_keep_it_on_screen():
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	var level := LevelData.new()
	level.maze_cols = 21
	level.maze_rows = 12
	level.maze_seed = 7
	level.tile_size = 0.0
	game_root.level_data = level
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root._ready()
	var lab: MazeLab = game_root._maze_lab
	var board: WorldView = game_root._world_view
	var area := Rect2(Vector2(game_root.MARGIN, game_root.MARGIN), game_root._available_area())
	for kind in [ViewAngle.Kind.TOP, ViewAngle.Kind.TILTED, ViewAngle.Kind.DIAMOND]:
		lab.get_view_buttons()[kind].pressed.emit()
		var size := Vector2(game_root._world.width, game_root._world.height) * board.tile_size
		var shown: Rect2 = game_root._view.screen_bounds(size, board.tile_size)
		shown.position += board.position
		# The angle each button asks for, worked out here, not read back from the game
		# (push review, 2026-12-19).
		var expected: Array = _expected_axes(kind, game_root._maze_config)
		assert_eq(game_root._view.kind, kind, "the angle asked for: %d" % kind)
		assert_almost_eq(board.transform.x, expected[0], Vector2(0.0001, 0.0001))
		assert_almost_eq(board.transform.y, expected[1], Vector2(0.0001, 0.0001))
		assert_true(area.grow(0.5).encloses(shown), "on screen: %d" % kind)
	lab.get_view_buttons()[MazeLab.VIEW_PEEK].pressed.emit()
	assert_true(game_root._maze_3d.visible)
	assert_false(board.visible, "the peek covers the board")
	assert_eq(game_root._maze_3d.wall_count(), game_root._world.get_walls().size())
	lab.get_view_buttons()[ViewAngle.Kind.TOP].pressed.emit()
	assert_false(game_root._maze_3d.visible)
	assert_true(board.visible)
	game_root.free()


# Push review, 2026-12-19: the 3D peek is drawn under the win screen and the panels.
func test_the_peek_is_drawn_under_the_win_screen():
	var game_root: Node2D = _create_game_root()
	var hud: Node = game_root.get_node("HUD")
	var peek_at: int = game_root._maze_3d.get_index()
	assert_eq(peek_at, 0, "first in the HUD")
	assert_lt(peek_at, hud.get_node("WinOverlay").get_index())
	assert_lt(peek_at, game_root._maze_lab.get_index())
	game_root.free()


# Push review, 2026-12-19: a fixed-size level turned to Diamond stays on its home side,
# wall tops included; from above it is where the scene puts it.
func test_a_fixed_size_level_turned_stays_in_place():
	var game_root: Node2D = _create_game_root()
	var board: WorldView = game_root._world_view
	var home: Vector2 = game_root._board_home
	assert_eq(board.position, home, "from above, unmoved")
	game_root._maze_lab.get_view_buttons()[ViewAngle.Kind.DIAMOND].pressed.emit()
	var size := Vector2(game_root._world.width, game_root._world.height) * board.tile_size
	var shown: Rect2 = game_root._view.screen_bounds(size, board.tile_size)
	shown.position += board.position
	assert_almost_eq(shown.position.x, home.x, 0.01, "the left corner at home, not off screen")
	assert_almost_eq(shown.position.y, home.y, 0.01)
	game_root.free()


# Push review, 2026-12-19: the seed, size, difficulty and settings' version reach telemetry.
func test_a_fixed_seed_maze_reaches_telemetry_whole():
	var directory := "user://test_scene_telemetry"
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	var level := LevelData.new()
	level.maze_cols = 10
	level.maze_rows = 6
	level.maze_seed = 7
	level.difficulty = 50
	level.tile_size = 0.0
	game_root.level_data = level
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = ""
	game_root.program_directory = ""
	game_root._telemetry = TelemetrySink.new(
		directory, "maze", SteadyClock.new(), UuidSource.new(), "test", "desktop"
	)
	game_root._ready()
	game_root._on_move_attempted(Vector2i.DOWN)
	var start := {}
	var path: String = game_root._telemetry.get_session_path()
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var record: Dictionary = JSON.parse_string(line)
		if record["event_name"] == "level_start":
			start = record
	assert_eq(int(start.get("maze_seed", -1)), 7)
	assert_eq(int(start.get("maze_cols", -1)), 10)
	assert_eq(int(start.get("maze_rows", -1)), 6)
	assert_eq(int(start.get("maze_difficulty", -1)), 50)
	# Version 2 since easy goals sit at a dead end (`ADR-0050`).
	assert_eq(int(start.get("maze_version", -1)), 2)
	# The lab remakes the maze under the unfinished attempt: it ends as a level_fail.
	game_root._maze_lab.get_bigger_button().pressed.emit()
	var names: Array = []
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var record: Dictionary = JSON.parse_string(line)
		if record["event_name"] in ["level_start", "level_fail"]:
			names.append("%s %s" % [record["event_name"], record.get("reason", "")])
	assert_eq(names, ["level_start ", "level_fail other", "level_start "])
	game_root.free()
	var absolute := ProjectSettings.globalize_path(directory)
	for file in DirAccess.get_files_at(absolute):
		DirAccess.remove_absolute(absolute.path_join(file))
	DirAccess.remove_absolute(absolute)


## The board's two axes on screen for a view: Top unchanged, Tilted squashed top to
## bottom, Diamond turned 45 degrees and then squashed.
func _expected_axes(kind: int, config: MazeConfig) -> Array:
	var half := sqrt(0.5)
	match kind:
		ViewAngle.Kind.TILTED:
			return [Vector2(1, 0), Vector2(0, config.tilted_squash)]
		ViewAngle.Kind.DIAMOND:
			var squash := config.diamond_squash
			return [Vector2(half, half * squash), Vector2(-half, half * squash)]
	return [Vector2(1, 0), Vector2(0, 1)]


# Block 4.29: each run gets a log named by the short id the maze lab shows; a restart
# starts a new one; the log holds the maze, the program and the run's events.
func test_each_run_writes_a_log_named_by_the_id_the_lab_shows():
	var folder := "user://test_runs"
	var absolute := ProjectSettings.globalize_path(folder)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute(absolute.path_join(file))
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var game_root: Node2D = scene.instantiate()
	game_root.level_data = load("res://src/data/levels/demo_level.tres")
	game_root.telemetry_enabled = false
	game_root.progress_directory = "user://test_progress"
	game_root.run_log_directory = folder
	game_root.program_directory = ""
	add_child_autofree(game_root)
	var first: String = game_root._maze_lab.get_run_id()
	assert_eq(first.length(), RunLog.SHORT_ID_LENGTH, "the lab shows a short id")
	game_root._on_move_attempted(Vector2i.UP)
	game_root._rule_panel.toggle_rule(1)
	# Every core event of the first run, in order, as the core holds them.
	var expected: Array[String] = []
	for event in game_root._manual_play.get_events():
		expected.append(event.to_json())
	game_root._on_restart_requested()
	var second: String = game_root._maze_lab.get_run_id()
	assert_ne(second, first, "a restart is a new run")
	assert_eq(game_root._maze_lab.get_previous_run_id(), first, "the Last run row keeps it")
	var lines := FileAccess.get_file_as_string(folder.path_join("run-%s.jsonl" % first)).split(
		"\n", false
	)
	var header: Dictionary = JSON.parse_string(lines[0])
	assert_eq(header["kind"], "run")
	assert_eq(header["run_id"], first)
	assert_eq(header["level_id"], "demo_level")
	assert_eq(int(header["maze_seed"]), game_root._maze_seed)
	# The reach at the run's start, from the lab's starting size, and nothing unnamed (push
	# review 2026-12-20-d).
	assert_eq(int(header.get("reach", -1)), 2)
	var keys := header.keys()
	keys.sort()
	assert_eq(
		keys, ["kind", "level_id", "maze_seed", "reach", "run_id"], "a hand-made level's header"
	)
	var programs: Array[String] = []
	var events: Array[String] = []
	for line in lines.slice(1):
		var record: Dictionary = JSON.parse_string(line)
		if record["kind"] == "program":
			programs.append(record["code"])
		else:
			events.append(line)
	assert_eq(events, expected, "every event of the run, in order")
	assert_eq(programs.size(), 2, "the program at the start and after the switch")
	assert_eq(programs[1], game_root._rule_book.to_python(), "the program as it was edited")
	assert_true(FileAccess.file_exists(folder.path_join("run-%s.jsonl" % second)))


# The owner, 2026-12-19: the program is kept between launches. A game that starts finds
# the program the last one saved.
func test_the_program_is_kept_between_launches():
	var folder := "user://test_programs"
	var absolute := ProjectSettings.globalize_path(folder)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute(absolute.path_join(file))
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var first: Node2D = scene.instantiate()
	first.level_data = load("res://src/data/levels/demo_level.tres")
	first.telemetry_enabled = false
	first.progress_directory = "user://test_progress"
	first.run_log_directory = ""
	first.program_directory = folder
	add_child_autofree(first)
	first._rule_book.add(Rule.new(Rule.CONDITION_AT_CROSSROADS, Rule.EMPTY))
	first._rule_panel.set_repeat(6)
	var saved: RuleBook = first._rule_book.copy()
	var second: Node2D = scene.instantiate()
	second.level_data = load("res://src/data/levels/demo_level.tres")
	second.telemetry_enabled = false
	second.progress_directory = "user://test_progress"
	second.run_log_directory = ""
	second.program_directory = folder
	add_child_autofree(second)
	assert_true(second._rule_book.same_as(saved), "the second launch has the first's program")
