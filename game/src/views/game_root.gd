extends Node2D
## The entry scene: plays a level by hand and, at the exit, hands the route to the bear
## (experiment E1, `design/concept.md`). Rules switch with 1-9; Space or the Go button runs
## them once (`ADR-0013`), and the pass plays back step by step: the rule panel shows each
## check, then the hero does what the rule said (`ADR-0015`). Views only: the rules live in
## `ManualPlay` and `RuleRunner`, the scoring in `HandOverScore`.

## The E1 mazes, in order; "Next maze" moves along and wraps round.
const LEVEL_PATHS: Array[String] = [
	"res://src/data/levels/e1_maze_1.tres",
	"res://src/data/levels/e1_maze_2.tres",
	"res://src/data/levels/e1_maze_3.tres",
]
const SCORING_PATH := "res://src/config/scoring.tres"
const CONTROLS_PATH := "res://src/config/controls.tres"
const PROGRAM_PATH := "res://src/config/program.tres"
const MAZE_CONFIG_PATH := "res://src/config/maze.tres"
## How `_initialize_world` picks the maze's seed.
const SEED_NEW_LEVEL := 0
const SEED_KEEP := 1
const SEED_NEW_LAB := 2
## After a switch from the panel: undo lives on the editor screen, for this session only
## (design review 2026-12-20, finding 10).
## Where the Test tab's run logs go, inside the run log folder.
const TEST_RUNS_FOLDER := "editor_test"
const SWITCHED_NOTE := "Switched. To go back, open Edit rules and press undo."
const NO_RULES_NOTE := "No rule is switched on. Press 1-9 or Edit rules to switch one on."
## Some rules are switched on but none can run: the first one is unfinished (`ADR-0041`).
const UNFINISHED_RULE_NOTE := "Rule %d is not finished: fill its ?"
## Screen space kept free for the program column on the right (`ADR-0016`), and the margin
## round the maze.
const SIDE_PANEL_WIDTH := 376.0
const MARGIN := 16.0
## Below the maze: the log strip (`ADR-0019`) above the controls hint.
const STRIP_TOP := -116.0
const STRIP_BOTTOM := -52.0
const BOTTOM_RESERVED := 120.0
## The top of the right column: the speed row; the program and map editor sit below it.
const SPEED_ROW_BOTTOM := 64.0
const MIN_TILE_SIZE := 8.0
## Used before the scene is in a tree (some tests call `_ready` directly).
const FALLBACK_VIEWPORT := Vector2(1152, 648)

## The program limits (`config/program.tres`); tests may set their own before the scene
## starts.
@export var program_config: ProgramConfig
## A fixed level (tests set one); when empty, the scene plays `LEVEL_PATHS`.
@export var level_data: LevelData
## Off in tests, so scene tests write no telemetry files.
@export var telemetry_enabled := true
## Where the player's program is kept between launches; empty keeps none.
@export var program_directory := ProgramStore.DIRECTORY
## Where each run's log goes (block 4.29); empty writes none.
@export var run_log_directory := RunLog.DIRECTORY
## Where the honey jars' total is saved (`ADR-0033`); tests point it elsewhere so they never
## add jars to the player's real total.
@export var progress_directory := ProgressStore.DIRECTORY
## How long the bear takes per action at 1x; 0 finishes the walk at once (tests). Below 0
## means "from config/controls.tres".
@export var bear_seconds_per_step := -1.0
## How long each step of a Go's playback takes; 0 plays it at once (tests). Below 0 means
## "from config/controls.tres".
@export var rule_seconds_per_step := -1.0

var _manual_play: ManualPlay
var _level_config: LevelData
var _world: GridWorld
## The current maze's seed: kept for "Play again", new for "Next maze" (0: hand-made).
var _maze_seed := 0
## The hero's rules, kept across mazes and restarts; the panel switches them.
var _rule_book := RuleBook.starter()
var _rule_panel: RulePanel
var _map_editor: MapEditorPanel
## The route as walked (E3 B keeps it for the real key presses) and the undo history.
var _walked_route: Route
var _route_history: Array[Route] = []
var _level_index := 0
var _has_won := false
var _telemetry: TelemetrySink
## The honey jars' saved total, opened at the first scored walk (`ADR-0033`).
var _progress: ProgressStore
var _run_log: RunLog
var _program_store: ProgramStore
## The editor screen and what it edits with (`ADR-0044`).
var _program_editor: ProgramEditor
var _editor_screen: EditorScreen
var _program_library: ProgramLibrary
var _test_run_log: RunLog
## The maze of this run, for the run log's header; null for a hand-made level.
var _maze_spec: MazeSpec
var _bear_view: BearView
var _bear_route: Route
var _controls: ControlsConfig
var _speed_index := 1
var _speed_label: Label
var _speed_panel: PanelContainer
## The right-hand column's width (`ADR-0045`: one layout).
var _side_width := SIDE_PANEL_WIDTH
var _hint: Label
## True while a Go plays back; key presses are ignored until it ends.
var _is_playing_pass := false
## Go presses made during a playback; each runs as its own pass, in turn.
var _queued_gos := 0
## Holding Space adds Gos at the move keys' pace (block 4.1t).
var _go_hold := HoldRepeat.new()
## Moves and chalk marks made by the Go running now, over all its passes: a Go that changed
## nothing drops the waiting ones.
var _go_changes := 0
## Whether the Go running now hit the round limit (`ADR-0024`): it then drops the waiting
## Gos, so its note stays and the loop hands control back (push review, 2026-12-08).
var _go_hit_limit := false
## Bumped on restart and new mazes, so a playback in progress stops.
var _pass_generation := 0
## The chalk the maze shows, which a playback reveals mark by mark.
var _shown_chalk: Array[Vector2i] = []
## The owner's test keys for the maze's difficulty, look and sight (blocks 4.8 to 4.10).
var _maze_lab: MazeLab
var _maze_config: MazeConfig
## The angle the board is seen from (`ADR-0039`); the hero still moves along the grid.
var _view := ViewAngle.new(ViewAngle.Kind.TOP, Transform2D.IDENTITY, 0.0)
## The 3D sneak peek over the board (block 4.19), hidden until the lab shows it.
var _maze_3d: Maze3DPeek
## Where the scene places the board; a fixed-size level is drawn from here.
var _board_home := Vector2.ZERO

@onready var _input_adapter: ManualInputAdapter = $ManualInputAdapter
@onready var _world_view: WorldView = $WorldView
@onready var _hero_view: HeroView = $WorldView/HeroView
var _log_strip: LogStrip
@onready var _win_overlay: WinOverlay = $HUD/WinOverlay


func _ready() -> void:
	# The program kept from the last launch, if there is one (`ProgramStore`).
	if program_directory != "":
		_program_store = ProgramStore.new(program_directory)
		_program_store.load_into(_rule_book)
	_controls = load(CONTROLS_PATH)
	if bear_seconds_per_step < 0.0:
		bear_seconds_per_step = _controls.bear_seconds_per_action
	if rule_seconds_per_step < 0.0:
		rule_seconds_per_step = _controls.rule_seconds_per_step
	_bear_view = BearView.new()
	_bear_view.visible = false
	_world_view.add_child(_bear_view)
	_world_view.watch_hero(_hero_view)
	_board_home = _world_view.position
	_bear_view.step_started.connect(_on_bear_step_started)
	_bear_view.walk_finished.connect(_on_bear_finished)
	_build_speed_control()
	_build_rule_panel()
	_build_log_strip()
	_build_map_editor()
	_build_controls_hint()
	_build_maze_lab()
	# The editor screen covers everything while open, so it is drawn last (play check,
	# 2026-12-19: the strip, the hint and the lab button showed through it).
	$HUD.move_child(_editor_screen, -1)
	if is_inside_tree():
		get_viewport().size_changed.connect(_apply_layout)
	_connect_input()
	_initialize_world()
	_sync_hero_to_state()


func _connect_input() -> void:
	_input_adapter.move_attempted.connect(_on_move_attempted)
	_input_adapter.restart_requested.connect(_on_restart_requested)
	if _win_overlay != null:
		_win_overlay.replay_pressed.connect(_on_replay_requested)
		_win_overlay.next_pressed.connect(_on_next_requested)


## Builds the level's maze, in one of three ways:
## - `SEED_KEEP`: the same seed again, at the maze lab's new difficulty or size.
## - `SEED_NEW_LAB`: a fresh seed, keeping the lab's difficulty and size ("New maze").
## - `SEED_NEW_LEVEL` (the default): the level's next maze, a new seed when it is random,
##   and the lab back to the level's own settings.
func _initialize_world(seed_mode: int = SEED_NEW_LEVEL) -> void:
	_level_config = _load_level_data()
	if seed_mode == SEED_NEW_LAB and _level_config.wants_random_seed():
		_maze_seed = _new_seed()
	elif seed_mode == SEED_NEW_LEVEL:
		# The seed the maze is built from, also when the level fixes it, so telemetry can
		# rebuild it (design review, 2026-12-19); 0 for a hand-made level.
		_maze_seed = (_new_seed() if _level_config.wants_random_seed() else _level_config.maze_seed)
		_maze_lab.use_level(_level_config)
	var spec := _level_config.maze_spec(
		_maze_seed, _maze_lab.get_difficulty_override(), _maze_lab.get_size_override()
	)
	_world = _level_config.world_for(spec) if spec != null else _level_config.create_world()
	_maze_spec = spec
	# The lamp's size in the lab is the hero's reach (`ADR-0047`).
	_manual_play = ManualPlay.new(_world, MovementService.new(), _maze_lab.get_lamp_radius())
	_manual_play.set_random_seed(_maze_seed)
	_manual_play.set_rules(_rule_book)
	if program_config == null:
		program_config = load(PROGRAM_PATH)
	_manual_play.set_round_limit(program_config.round_limit)
	if telemetry_enabled:
		if _telemetry == null:
			_telemetry = TelemetrySink.for_this_build(_level_id())
		_telemetry.change_level(_level_id(), spec)
	_forward_events()

	_world_view.set_world(_world)
	_world_view.show_known(_manual_play.get_known())
	if spec != null:
		_maze_lab.show_maze(_world, spec.maze_seed)
	_stop_pass()
	_fit_to_screen()
	_show_peek_if_open()
	_bear_view.hide_bear()
	_log_strip.clear()


## Sizes the right-hand column (one layout since `ADR-0045`), moves the panels, the strip and
## the hint to match, then fits the maze. Runs at the start and on a window resize.
func _apply_layout() -> void:
	_side_width = SIDE_PANEL_WIDTH
	for panel in [_rule_panel, _map_editor]:
		if panel != null:
			panel.offset_left = -(_side_width - MARGIN)
	if _log_strip != null:
		_log_strip.offset_right = -_side_width
	if _hint != null:
		_hint.offset_right = -_side_width
	_fit_to_screen()


## Sizes the maze to the screen (levels with tile size 0), also after a window resize, and
## turns it to the lab's angle (`ADR-0039`): the turned maze, wall tops included, starts at
## the margin. The 3D peek takes the same area.
func _fit_to_screen() -> void:
	var tile := _level_config.tile_size
	var home := _board_home
	if tile <= 0.0:
		tile = _fitted_tile_size(_world)
		home = Vector2(MARGIN, MARGIN)
	# A turned board is shifted so its top-left corner, wall tops included, lands at home;
	# fixed-size levels too (push review, 2026-12-19). From above the shift is zero.
	var size := Vector2(_world.width, _world.height) * tile
	var origin := home - _view.screen_bounds(size, tile).position
	_world_view.transform = Transform2D(_view.basis.x, _view.basis.y, origin)
	if _maze_3d != null:
		_maze_3d.position = Vector2(MARGIN, MARGIN)
		_maze_3d.size = _available_area()
	_world_view.tile_size = tile
	_world_view.queue_redraw()
	_hero_view.tile_size = tile
	_hero_view.chance_view.tile_size = tile
	_bear_view.tile_size = tile
	_bear_view.queue_redraw()
	if _is_playing_pass:
		# The core has already finished the pass; the hero stays on the tile the playback
		# shows (push review, 2026-12-08).
		_hero_view.set_grid_position(_hero_view.get_grid_position())
	elif _manual_play != null:
		_sync_hero_to_state()


## The largest whole tile size at which the maze, turned to the lab's angle, fits.
func _fitted_tile_size(world: GridWorld) -> float:
	var available := _available_area()
	var bounds := _view.screen_bounds(Vector2(world.width, world.height), 1.0).size
	return maxf(floorf(minf(available.x / bounds.x, available.y / bounds.y)), MIN_TILE_SIZE)


## The screen area left for the maze beside the program column and above the strip.
func _available_area() -> Vector2:
	var viewport := get_viewport_rect().size if is_inside_tree() else FALLBACK_VIEWPORT
	return viewport - Vector2(_side_width + 2 * MARGIN, BOTTOM_RESERVED + MARGIN)


func _load_level_data() -> LevelData:
	if level_data != null:
		return level_data
	var loaded_level: LevelData = load(LEVEL_PATHS[_level_index])
	if loaded_level == null:
		push_error("Unable to load level data at %s" % LEVEL_PATHS[_level_index])
		return LevelData.new()
	return loaded_level


## A key press: the hero moves one tile, and no rule runs (`ADR-0013`).
func _on_move_attempted(direction: Vector2i) -> void:
	# The maze waits while the editor screen is open (design review 2026-12-20, finding 1).
	if _manual_play == null or _has_won or _is_playing_pass or _rule_panel.is_editing():
		return
	_rule_panel.clear_checks()
	_rule_panel.set_note("")
	var from := _manual_play.get_current_position()
	var result := _manual_play.try_move(direction)
	_forward_events()
	# A key move is shown at once, so the hero's map is too (`ADR-0047`).
	_world_view.show_known(_manual_play.get_known())
	# A bump turns the hero too (`ADR-0010`), so the nose follows before either branch.
	_hero_view.set_facing(_manual_play.get_facing())
	_log_strip.add_move(direction, result.is_moved(), 0)
	if result.is_blocked():
		_hero_view.play_bonk(direction)
		return
	_world_view.set_way_back(Vector2i(from.x, from.y))
	_sync_hero_to_state()
	if _manual_play.is_at_goal():
		_log_strip.add_goal()
		_hand_over_to_bear()


## Go (Space): the hero runs its rules once from where it stands, then the pass plays back.
## A Go pressed during a playback waits its turn, so no press is lost; the Go button shows
## how many wait.
func _on_go_requested() -> void:
	if _manual_play == null or _has_won:
		return
	if _is_playing_pass:
		_set_queued(_queued_gos + 1)
		return
	_rule_panel.set_note("")
	_go_changes = 0
	_go_hit_limit = false
	_log_strip.add_go()
	if not _rule_book.has_enabled_rules():
		_rule_panel.set_note(_no_rules_note())
	_manual_play.run_rules()
	_play_pass(_forward_events())


## Why a Go found nothing to run (`design/rule-editor.md`, section 2): no switch on, or the
## first switched-on rule that is unfinished.
func _no_rules_note() -> String:
	var unfinished := _rule_book.first_unfinished()
	if _rule_book.has_switched_on_rules() and unfinished > 0:
		return UNFINISHED_RULE_NOTE % unfinished
	return NO_RULES_NOTE


## The rule numbered `number` (from 1), for the log's details card (`ADR-0027`). The panel
## is locked while a pass plays back, so this is the rule as it was when it fired; the
## strip keeps its own copy.
func _fired_rule(number: int) -> Rule:
	var rules := _rule_book.get_rules()
	if number < 1 or number > rules.size():
		return null
	return rules[number - 1]


func _fired_in_chain(number: int) -> bool:
	return number >= 1 and number <= _rule_book.size() and _rule_book.continues_chain(number - 1)


func _set_queued(count: int) -> void:
	_queued_gos = count
	if _rule_panel != null:
		_rule_panel.set_queued(count)


## Seconds per playback step at the chosen speed.
func _step_seconds() -> float:
	return rule_seconds_per_step / _controls.bear_speeds[_speed_index]


## Plays one Go back from its events: the pointer moves to each rule checked and shows
## "yes" or "no"; a rule's move or chalk mark follows its "yes". Each step waits
## `_step_seconds()`; with 0 the whole pass shows at once. A pass that changed nothing
## drops the queued Gos: the game is deterministic, so every one of them would change
## nothing too, and the hero waits for the player.
func _play_pass(events: Array[RunEvent]) -> void:
	_is_playing_pass = true
	_maze_lab.set_lamp_waiting(true)
	_rule_panel.set_locked(true)
	var generation := _pass_generation
	var changes := 0
	_rule_panel.clear_checks()
	for event in events:
		var fields := event.get_fields()
		if event.kind != RunEvent.KIND_WAY_PICKED and _hero_view.chance_view.is_showing():
			# The roll stays up for its step and the move it picked, then goes.
			if event.kind != RunEvent.KIND_MOVE:
				_hero_view.chance_view.hide_roll()
		match event.kind:
			RunEvent.KIND_WAY_PICKED:
				var ways: Array[Vector2i] = []
				for name in fields["ways"]:
					ways.append(RunEvent.direction_vector(name))
				_hero_view.chance_view.show_roll(ways, fields["roll"])
			RunEvent.KIND_LOOP_LIMIT_REACHED:
				_go_hit_limit = true
				(
					_rule_panel
					. set_note(
						(
							"Stopped after %d rounds: the hero never got stuck. Is it going back and forth?"
							% fields["rounds"]
						)
					)
				)
				continue
			RunEvent.KIND_BLOCK_STARTED:
				# A step of its own, so an empty block is seen and Esc can stop before the
				# next one (push review 2026-12-20).
				_rule_panel.show_block(fields["block"])
			RunEvent.KIND_PASS_STARTED:
				# A playback step of its own, so even a pass with no rule on is seen and can be
				# stopped with Esc (push review follow-up, 2026-12-07).
				_rule_panel.show_pass(fields["pass"], fields["of"])
			RunEvent.KIND_RULE_SKIPPED:
				_rule_panel.show_skip(fields["rule"])
			RunEvent.KIND_RULE_MISSED:
				_rule_panel.show_missed(fields["rule"])
			RunEvent.KIND_RULE_CHECKED:
				_rule_panel.show_check(fields["rule"], fields["held"])
			RunEvent.KIND_CHALK_MARKED:
				changes += 1
				_shown_chalk.append(Vector2i(fields["tile"]["x"], fields["tile"]["y"]))
				_world_view.set_chalk(_shown_chalk)
				_log_strip.add_chalk(
					fields["rule"], _fired_rule(fields["rule"]), _fired_in_chain(fields["rule"])
				)
			RunEvent.KIND_TURNED:
				# A turn is progress (X1, `ADR-0042`).
				changes += 1
				_hero_view.set_facing(RunEvent.direction_vector(fields["facing"]))
				_log_strip.add_turn(
					fields["side"],
					fields["rule"],
					_fired_rule(fields["rule"]),
					_fired_in_chain(fields["rule"])
				)
			RunEvent.KIND_MOVE:
				var direction := RunEvent.direction_vector(fields["direction"])
				var moved: bool = fields["outcome"] == "moved"
				# A bump changes nothing (X1, `ADR-0042`); the hero still faces the wall.
				if moved:
					changes += 1
				_hero_view.set_facing(direction)
				if moved:
					var to: Dictionary = fields["position_after"]
					var tiles: Array[GridPos] = [GridPos.new(to["x"], to["y"])]
					_hero_view.move_along(tiles, _step_seconds() * 0.6)
					# The way back follows what is shown, not the core's end state (`ADR-0030`).
					var before: Dictionary = fields["position_before"]
					_world_view.set_way_back(Vector2i(before["x"], before["y"]))
				else:
					_hero_view.play_bonk(direction)
				_log_strip.add_move(
					direction,
					moved,
					fields["rule"],
					_fired_rule(fields["rule"]),
					_fired_in_chain(fields["rule"])
				)
			RunEvent.KIND_GOAL_REACHED:
				_log_strip.add_goal()
			RunEvent.KIND_MAP_GREW:
				# The tiles join the map with the move that found them, not from the end of the
				# pass (`ADR-0047`, `ADR-0030`). Not a step of its own.
				var learned: Array[Vector2i] = []
				for tile in fields["tiles"]:
					learned.append(Vector2i(tile["x"], tile["y"]))
				_world_view.learn_tiles(learned)
				continue
			_:
				continue
		if _step_seconds() > 0.0 and is_inside_tree():
			await get_tree().create_timer(_step_seconds()).timeout
			if generation != _pass_generation:
				return
	_go_changes += changes
	_hero_view.chance_view.hide_roll()
	_sync_hero_to_state()
	# A Repeat run plays its passes one after another; the core runs each when it is due,
	# so Esc can end the loop between them (`ADR-0021`).
	if _manual_play.has_passes_left():
		_manual_play.run_next_pass()
		_play_pass(_forward_events())
		return
	_rule_panel.end_checks()
	_rule_panel.show_pass(0, 0)
	_is_playing_pass = false
	_maze_lab.set_lamp_waiting(false)
	_rule_panel.set_locked(false)
	if _go_changes == 0:
		_log_strip.mark_last_go_empty()
	if _manual_play.is_at_goal():
		_set_queued(0)
		_hand_over_to_bear()
	elif _go_hit_limit:
		# A held Space would start the loop again at its next repeat (push review follow-up).
		_go_hold.stop()
		_set_queued(0)
	elif _go_changes == 0:
		if _queued_gos > 0:
			var note := (
				"Nothing changed, so %d waiting Go presses were dropped. Your move." % _queued_gos
			)
			# Keep the way out when the cause is that no rule is on (push review follow-up).
			if not _rule_book.has_enabled_rules():
				note += " " + _no_rules_note()
			_rule_panel.set_note(note)
		_set_queued(0)
	elif _queued_gos > 0:
		_set_queued(_queued_gos - 1)
		_on_go_requested()


## Stops a playback in progress and clears what it showed: the checks and the chalk.
func _stop_pass() -> void:
	_pass_generation += 1
	_is_playing_pass = false
	if _maze_lab != null:
		_maze_lab.set_lamp_waiting(false)
	_set_queued(0)
	_shown_chalk.clear()
	_world_view.set_chalk(_shown_chalk)
	_hero_view.chance_view.hide_roll()
	if _rule_panel != null:
		_rule_panel.set_locked(false)
		_rule_panel.clear_checks()
		_rule_panel.show_pass(0, 0)


func _on_restart_requested() -> void:
	if _rule_panel.is_editing():
		return
	_reset_run()


func _on_replay_requested() -> void:
	_reset_run()


func _on_next_requested() -> void:
	_hide_win_overlay()
	_close_map_editor()
	if level_data == null:
		_level_index = (_level_index + 1) % LEVEL_PATHS.size()
		_initialize_world()
		_sync_hero_to_state()
	else:
		_reset_run()


func _reset_run() -> void:
	if _manual_play == null:
		return

	_hide_win_overlay()
	_bear_view.hide_bear()
	_close_map_editor()
	_manual_play.reset()
	_forward_events()
	_stop_pass()
	_log_strip.clear()
	_world_view.clear_way_back()
	# The new run's crumbs start with the start tile, which the sync below enters.
	_world_view.clear_crumbs()
	_sync_hero_to_state()
	_world_view.reset_sight()
	_world_view.show_known(_manual_play.get_known())


## The maze lab changed the difficulty: the same seed, made again at the new difficulty.
func _rebuild_maze() -> void:
	_remake_maze(SEED_KEEP)


## The maze lab's "New maze": a fresh seed at the lab's size and difficulty (block 4.14).
func _new_lab_maze() -> void:
	_remake_maze(SEED_NEW_LAB)


func _remake_maze(seed_mode: int) -> void:
	if _telemetry != null:
		_telemetry.abandon_attempt()
	_hide_win_overlay()
	_close_map_editor()
	_initialize_world(seed_mode)
	_sync_hero_to_state()


## The hero reached the exit: the bear walks the route the player took, and the log
## replays the bear's commands one by one.
## The hero reached the exit: the player cleans the route (E3 B), then gives it to the bear.
func _hand_over_to_bear() -> void:
	_has_won = true
	# The map editor and the win screen wait for her choice (requirement R10), so the lab
	# does not remake the maze under them.
	_maze_lab.set_can_remake(false)
	_walked_route = Route.from_events(_manual_play.get_events())
	_bear_route = _walked_route
	_route_history.clear()
	_rule_panel.visible = false
	_log_strip.visible = false
	_world_view.clear_way_back()
	_world_view.reveal_all()
	_show_route_for_editing()


func _show_route_for_editing() -> void:
	_map_editor.show_route(_bear_route, not _route_history.is_empty())
	_world_view.set_route(_bear_route.get_path_tiles())


func _on_route_selection(first: int, last: int) -> void:
	var stretch: Array[GridPos] = []
	if first >= 0:
		var actions := _bear_route.get_actions()
		stretch.append(actions[first].from)
		for index in range(first, last + 1):
			stretch.append(actions[index].to)
	_world_view.set_route(_bear_route.get_path_tiles(), stretch)


func _on_cut_requested(first: int, last: int) -> void:
	var shorter := _bear_route.cut(first, last)
	if shorter == null:
		return
	_route_history.append(_bear_route)
	_bear_route = shorter
	_show_route_for_editing()


func _on_undo_requested() -> void:
	if _route_history.is_empty():
		return
	_bear_route = _route_history.pop_back()
	_show_route_for_editing()


## The bear walks the cleaned route; the strip shows that route and lights each step as the
## bear takes it (`ADR-0019`).
func _give_map_to_bear() -> void:
	_map_editor.visible = false
	_log_strip.visible = true
	_log_strip.clear()
	for action in _bear_route.get_actions():
		_log_strip.add_move(action.direction, action.moved, LogStrip.NO_CAUSE)
	_bear_view.walk(_bear_route.get_start(), _bear_route.get_actions(), bear_seconds_per_step)


## The bear starts a step: its cell in the strip lights now, for the whole step.
func _on_bear_step_started(index: int) -> void:
	_log_strip.set_highlight(index)


func _on_bear_finished() -> void:
	var shortest := PathFinder.new().shortest_steps(_world, _world.start, _world.goal)
	var config: ScoringConfig = load(SCORING_PATH)
	# Each Cut still applied costs `cut_cost` (`ADR-0033`); Undo has already taken its own back.
	var cuts := _route_history.size()
	var score := HandOverScore.score(
		_bear_route,
		shortest,
		config.two_star_ratio,
		config.bump_cost,
		_walked_route.press_count(),
		cuts,
		config.cut_cost
	)
	var total := _progress_store([]).add_honey(score.stars)
	if _telemetry != null:
		_telemetry.record_bear_scored(score.stars, cuts, score.bear_cost, score.best_steps)
	var titles := {
		3: "The bear is delighted!", 2: "The bear is happy.", 1: "The bear is home, but tired."
	}
	_win_overlay.set_result(
		"%s  (%d of 3 stars)" % [titles[score.stars], score.stars],
		_score_lines(score, config, total)
	)
	_win_overlay.show_overlay()


## The win screen's lines (`ADR-0033`): the cost piece by piece against the best, then the
## honey jars.
func _score_lines(score: HandOverScore, config: ScoringConfig, total: int) -> String:
	var moves := score.bear_actions - score.bumps
	var lines: Array[String] = [
		"Your key presses: %d (+%d automatic)" % [score.presses, _walked_route.automatic_count()],
		(
			"Bear's walk: %d moves + %d bumps x %d + %d cuts x %d = %d   Best possible: %d"
			% [
				moves,
				score.bumps,
				config.bump_cost,
				score.cuts,
				config.cut_cost,
				score.bear_cost,
				score.best_steps
			]
		),
		"Honey: +%d jars   (%d in total)" % [score.stars, total],
	]
	return "\n".join(lines)


func _sync_hero_to_state() -> void:
	_hero_view.set_grid_position(_manual_play.get_current_position())
	_hero_view.set_facing(_manual_play.get_facing())


func get_current_grid_position() -> GridPos:
	if _manual_play == null:
		return GridPos.new()
	return _manual_play.get_current_position()


func _hide_win_overlay() -> void:
	_has_won = false
	_maze_lab.set_can_remake(true)
	if _win_overlay != null:
		_win_overlay.hide_overlay()


## Sends new core events to telemetry right away: the sink stamps time on arrival.
## Returns the events it forwarded, so the caller can log and animate them.
func _forward_events() -> Array[RunEvent]:
	var events := _manual_play.take_new_events()
	if _telemetry != null:
		_telemetry.record(events)
	_log_run(events)
	return events


## Writes the events to this run's log (block 4.29); a run's start opens a new file, named
## by the short id the maze lab shows.
func _log_run(events: Array[RunEvent]) -> void:
	if run_log_directory == "":
		return
	if _run_log == null:
		_run_log = RunLog.new(
			run_log_directory, program_config.run_logs_kept, program_config.run_log_max_lines
		)
	for event in events:
		if event.kind == RunEvent.KIND_RUN_STARTED:
			_maze_lab.show_run_id(_run_log.start(_run_header()))
			_run_log.record_program(_rule_book)
	_run_log.record(events)


## What names the maze of this run in its log.
func _run_header() -> Dictionary:
	return _maze_header(_maze_seed, _maze_spec)


## What names a maze in a run log: the level, the seed, the lamp's reach at the run's start
## (block 4.32; later changes are events in the log) and, for a generated maze, its size,
## difficulty and settings version. The Test tab's new mazes use it too, so no header lacks
## the reach (push review 2026-12-20-d).
func _maze_header(seed: int, spec: MazeSpec) -> Dictionary:
	var header := {"level_id": _level_id(), "maze_seed": seed}
	if _manual_play != null:
		header["reach"] = _manual_play.get_reach()
	if spec != null:
		header["maze_cols"] = spec.cols
		header["maze_rows"] = spec.rows
		header["maze_difficulty"] = spec.difficulty
		# The generator's settings version, as telemetry keeps it: one seed can make other
		# walls under other settings (push review, 2026-12-19).
		header["maze_version"] = spec.generator_version
	return header


func _level_id() -> String:
	if _level_config != null and _level_config.resource_path != "":
		return _level_config.resource_path.get_file().get_basename()
	return "unsaved"


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _telemetry != null:
		_telemetry.close("quit")


## One speed for the whole game: "Slower" and "Faster", or the - and + keys. It paces a
## Go's playback (`ADR-0015`) and the bear's walk. Always on screen, at the top of the
## right column.
func _build_speed_control() -> void:
	_speed_panel = PanelContainer.new()
	_speed_panel.anchor_left = 1.0
	_speed_panel.anchor_right = 1.0
	_speed_panel.offset_left = -360
	_speed_panel.offset_right = -16
	_speed_panel.offset_top = MARGIN
	_speed_panel.offset_bottom = SPEED_ROW_BOTTOM
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	# FOCUS_NONE, as in the rule panel: a button that keeps focus after a click swallows
	# the arrow keys and Space the hero needs.
	var slower := Button.new()
	slower.text = "Slower -"
	slower.focus_mode = Control.FOCUS_NONE
	slower.pressed.connect(_change_speed.bind(-1))
	var faster := Button.new()
	faster.text = "+ Faster"
	faster.focus_mode = Control.FOCUS_NONE
	faster.pressed.connect(_change_speed.bind(1))
	_speed_label = Label.new()
	_speed_label.add_theme_font_size_override("font_size", 24)
	_speed_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for child in [slower, _speed_label, faster]:
		row.add_child(child)
	_speed_panel.add_child(row)
	$HUD.add_child(_speed_panel)
	_change_speed(0)


## A speed step for the editor's Test tab (`TestMaze`): changes the one game speed and
## returns its words.
func _speed_step(step: int) -> String:
	_change_speed(step)
	return _speed_label.text


func _change_speed(step: int) -> void:
	var speeds := _controls.bear_speeds
	_speed_index = clampi(_speed_index + step, 0, speeds.size() - 1)
	_bear_view.set_speed(speeds[_speed_index])
	_speed_label.text = "Speed %sx" % String.num(speeds[_speed_index], 1).trim_suffix(".0")


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or event.echo:
		return
	if not event.pressed:
		if event.keycode == KEY_SPACE:
			_go_hold.stop()
		return
	if _has_won:
		if (
			_win_overlay != null
			and _win_overlay.visible
			and event.keycode in [KEY_ENTER, KEY_KP_ENTER]
		):
			_on_next_requested()
			return
	elif event.keycode == KEY_ESCAPE:
		# Before the edit-mode check: the Go button still runs and queues while editing, so
		# Esc must reach that run too (push review follow-up, 2026-12-07). A playing Go comes
		# first; only when nothing plays does Esc put back a card or close the drawer
		# (`ADR-0041`).
		var looping := _manual_play != null and _manual_play.has_passes_left()
		if _is_playing_pass or _queued_gos > 0 or looping:
			_drop_waiting_gos()
		elif _rule_panel.is_editing():
			_editor_screen.handle_escape()
		return
	elif _rule_panel.is_editing():
		# Only the speed reaches past the editor, for its Test tab (the owner, 2026-12-20);
		# nothing reaches the maze or its lab (design review finding 1).
		if event.keycode in [KEY_MINUS, KEY_KP_SUBTRACT, KEY_EQUAL, KEY_PLUS, KEY_KP_ADD]:
			var step := -1 if event.keycode in [KEY_MINUS, KEY_KP_SUBTRACT] else 1
			_editor_screen.get_test()._step_speed(step)
		return
	elif event.keycode == KEY_SPACE:
		_on_go_requested()
		_go_hold.start()
		return
	elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
		_rule_panel.toggle_rule(event.keycode - KEY_1)
		return
	if _maze_lab.handle_key(event.keycode):
		return
	if event.keycode in [KEY_MINUS, KEY_KP_SUBTRACT]:
		_change_speed(-1)
	elif event.keycode in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD]:
		_change_speed(1)


func _process(delta: float) -> void:
	tick_go_hold(delta)


## Adds a Go for each repeat of a held Space that fell due. Public so tests drive time.
##
## Args:
##     delta: Seconds since the last tick.
func tick_go_hold(delta: float) -> void:
	if not _go_hold.is_held():
		return
	if _has_won or _rule_panel.is_editing():
		_go_hold.stop()
		return
	var repeats := _go_hold.tick(delta, _controls.move_repeat_delay, _controls.move_repeat_interval)
	for repeat in repeats:
		_on_go_requested()


## Esc: the waiting Gos are dropped, and a running Repeat ends after the pass playing now;
## that pass finishes, since the core has already run it (`ADR-0021`).
func _drop_waiting_gos() -> void:
	# A Space still held would refill the queue at the next repeat (push review, 2026-12-07).
	_go_hold.stop()
	var looping := _manual_play != null and _manual_play.has_passes_left()
	if _queued_gos == 0 and not looping:
		return
	var parts: Array[String] = []
	if _queued_gos > 0:
		parts.append(
			"%d waiting Go press%s dropped" % [_queued_gos, "" if _queued_gos == 1 else "es"]
		)
	if looping:
		_manual_play.stop_repeat()
		parts.append("the loop ends after this pass")
	_rule_panel.set_note("Stopped: %s." % ", ".join(parts))
	_set_queued(0)


## A fresh maze seed. Views may draw randomness; the core only receives the seed.
func _new_seed() -> int:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return rng.randi_range(1, 2_000_000_000)


## The program column (`ADR-0016`, Column layout): the rule panel fills the right column
## under the speed row, in play and edit mode alike. Keys 1-9 switch rules.
## The device's progress, opened once. `known_cards` count as seen on a first launch.
func _progress_store(known_cards: Array[String]) -> ProgressStore:
	if _progress == null:
		_progress = ProgressStore.new(progress_directory, known_cards)
	return _progress


func _build_rule_panel() -> void:
	# The panel's undo limit comes from the config, so it is loaded first (push review,
	# 2026-12-19).
	if program_config == null:
		program_config = load(PROGRAM_PATH)
	_rule_panel = RulePanel.new()
	_rule_panel.anchor_left = 1.0
	_rule_panel.anchor_right = 1.0
	_rule_panel.anchor_bottom = 1.0
	_rule_panel.offset_left = -360
	_rule_panel.offset_right = -16
	_rule_panel.offset_top = SPEED_ROW_BOTTOM + 8
	_rule_panel.offset_bottom = -MARGIN
	_rule_panel.set_book(_rule_book)
	_rule_panel.rules_changed.connect(_on_rules_changed)
	_rule_panel.go_requested.connect(_on_go_requested)
	_rule_panel.edit_mode_changed.connect(_on_edit_mode_changed)
	$HUD.add_child(_rule_panel)
	_build_editor_screen()


## The editor screen (`ADR-0043`, `ADR-0044`), over everything while it is open. It edits the
## same book as the panel and the hero, with its own undo.
func _build_editor_screen() -> void:
	var undo_limit := program_config.undo_limit if program_config != null else 20
	_program_editor = ProgramEditor.new(
		_rule_book, EditHistory.new(undo_limit), CardCatalogue.new()
	)
	_program_editor.program_changed.connect(
		func():
			_rule_panel.refresh()
			_on_rules_changed()
	)
	_program_library = ProgramLibrary.new(program_directory) if program_directory != "" else null
	_editor_screen = EditorScreen.new()
	_editor_screen.setup(_program_editor, _program_library, _rule_panel.get_view())
	# Keys 1-9 and the panel's switches go through the editor's undo (finding 2).
	_rule_panel.set_program_editor(_program_editor)
	# The program's name and the saved programs beside the maze (`ADR-0045`).
	_rule_panel.program_chosen.connect(_on_program_chosen)
	_editor_screen.programs_changed.connect(_refresh_program_row)
	_refresh_program_row()
	# "New" badges for cards the owner has not seen in an earlier build (`ADR-0041`).
	var keys: Array[String] = []
	for card in CardCatalogue.new().all():
		keys.append(card.key)
	_editor_screen.set_new_cards(_progress_store(keys).unseen_cards(keys))
	_editor_screen.cards_seen.connect(func(seen: Array[String]): _progress.mark_cards_seen(seen))
	_editor_screen.done_pressed.connect(func(): _rule_panel.set_editing(false))
	$HUD.add_child(_editor_screen)


## A fresh random maze of the maze's size for the Test tab only, or {} on a hand-made level.
func _new_test_maze() -> Dictionary:
	if _maze_spec == null:
		return {}
	var seed := _new_seed()
	var spec := _level_config.maze_spec(
		seed, _maze_lab.get_difficulty_override(), _maze_lab.get_size_override()
	)
	if spec == null:
		return {}
	var header := _maze_header(seed, spec)
	return {"world": _level_config.world_for(spec), "seed": seed, "header": header}


## The Test tab's run log (the owner, 2026-12-20: a run id to point at): the same folder as
## the maze's logs, its own runs, never sent. None when the game keeps no logs.
func _test_log() -> RunLog:
	if run_log_directory == "":
		return null
	if _test_run_log == null:
		# A folder of its own, so neither writer's pruning removes the other's active file
		# (push review, 2026-12-20).
		_test_run_log = RunLog.new(
			run_log_directory.path_join(TEST_RUNS_FOLDER),
			program_config.run_logs_kept,
			program_config.run_log_max_lines
		)
	return _test_run_log


## The panel's "Program: …" row and its "Switch" list, after any change (`ADR-0045`).
func _refresh_program_row() -> void:
	if _program_library == null:
		_rule_panel.set_program_name(ProgramLibrary.NOT_SAVED)
		_rule_panel.set_saved_programs([] as Array[Array])
		return
	_rule_panel.set_program_name(_program_library.describe(_rule_book))
	_rule_panel.set_saved_programs(_program_library.list())


## A saved program chosen from the panel's "Switch": loaded through the editor's undo, with
## nothing asked (`ADR-0045` point 3). Refused while a Go plays.
func _on_program_chosen(id: String) -> void:
	if _rule_panel.is_locked() or _program_library == null:
		return
	var loaded := _program_library.load_program(id)
	if loaded != null:
		_program_editor.load_program(loaded)
		_rule_panel.set_note(SWITCHED_NOTE)


func _on_edit_mode_changed(editing: bool) -> void:
	if editing:
		_editor_screen.set_view(_rule_panel.get_view())
		# The Test tab starts fresh on the maze she came from (`ADR-0045` point 2).
		# "New maze" only where the maze lab can make one: a generated maze whose level
		# does not fix its seed (finding 8).
		var can_make := _maze_spec != null and _level_config.wants_random_seed()
		_editor_screen.setup_test(
			_world,
			_maze_seed,
			program_config.round_limit,
			_step_seconds,
			_new_test_maze if can_make else Callable(),
			_speed_step,
			_test_log(),
			_run_header()
		)
		_editor_screen.open()
	else:
		_editor_screen.close()


## The log strip under the maze (`ADR-0019`), following the program's view switch.
func _build_log_strip() -> void:
	_log_strip = LogStrip.new()
	_log_strip.anchor_top = 1.0
	_log_strip.anchor_bottom = 1.0
	_log_strip.anchor_right = 1.0
	_log_strip.offset_left = MARGIN
	_log_strip.offset_right = -_side_width
	_log_strip.offset_top = STRIP_TOP
	_log_strip.offset_bottom = STRIP_BOTTOM
	_log_strip.set_view(_rule_panel.get_view())
	_rule_panel.view_changed.connect(_log_strip.set_view)
	_log_strip.cell_opened.connect(_on_log_cell_opened)
	$HUD.add_child(_log_strip)


func _on_log_cell_opened(kind: String, cause: String) -> void:
	if _telemetry != null:
		_telemetry.record_log_cell(kind, cause)


func _on_rules_changed() -> void:
	# The no-rules hint is wrong once a rule is on (push review follow-up, 2026-12-08).
	var note := _rule_panel.get_note()
	var no_run_note := (
		note.contains(NO_RULES_NOTE) or note.contains(UNFINISHED_RULE_NOTE.split("%d")[1])
	)
	# An edit can also change which rule the hint names, or remove it (push review,
	# 2026-12-19), so the hint is worked out again.
	if no_run_note:
		_rule_panel.set_note("" if _rule_book.has_enabled_rules() else _no_rules_note())
	if _telemetry != null:
		_telemetry.record_rules(_rule_book)
	if _run_log != null:
		_run_log.record_program(_rule_book)
	if _program_store != null:
		_program_store.save(_rule_book)
	if _program_library != null or _editor_screen != null:
		_refresh_program_row()


## The map editor of E3 B, filling the right-hand column while the player cleans a route.
func _build_map_editor() -> void:
	_map_editor = MapEditorPanel.new()
	_map_editor.visible = false
	_map_editor.anchor_left = 1.0
	_map_editor.anchor_right = 1.0
	_map_editor.anchor_bottom = 1.0
	_map_editor.offset_left = -360
	_map_editor.offset_right = -16
	_map_editor.offset_top = SPEED_ROW_BOTTOM + 8
	_map_editor.offset_bottom = -MARGIN
	_map_editor.selection_changed.connect(_on_route_selection)
	_map_editor.cut_requested.connect(_on_cut_requested)
	_map_editor.undo_requested.connect(_on_undo_requested)
	_map_editor.give_requested.connect(_give_map_to_bear)
	$HUD.add_child(_map_editor)


func _close_map_editor() -> void:
	_map_editor.visible = false
	_rule_panel.visible = true
	_log_strip.visible = true
	_world_view.set_route([])


## The maze lab (blocks 4.8 to 4.10, 4.13): the owner's tool, so the hint leaves it out.
## Its "Maze lab" button sits bottom-left just above the log strip, away from the start in
## the top-left corner, and the panel opens upward from it.
func _build_maze_lab() -> void:
	var config: MazeConfig = load(MAZE_CONFIG_PATH)
	_maze_lab = MazeLab.new(config, MazeAnalyzer.new(config))
	_maze_lab.set_button_visible(config.lab_button_visible)
	_maze_lab.anchor_top = 1.0
	_maze_lab.anchor_bottom = 1.0
	_maze_lab.offset_left = MARGIN
	_maze_lab.offset_bottom = STRIP_TOP - 8.0
	_maze_lab.offset_top = STRIP_TOP - 8.0
	_maze_lab.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_maze_lab.difficulty_changed.connect(_rebuild_maze.unbind(1))
	_maze_lab.size_changed.connect(_rebuild_maze.unbind(1))
	_maze_lab.new_maze_requested.connect(_new_lab_maze)
	_maze_lab.style_changed.connect(_on_lab_style_changed)
	_maze_lab.sight_changed.connect(_on_lab_sight_changed)
	# The game opens in the lab's start sight, the remembered lamp (`ADR-0046`).
	_world_view.set_sight(_maze_lab.make_sight())
	_maze_lab.view_changed.connect(_on_lab_view_changed)
	_maze_config = config
	# The 3D peek is drawn first in the HUD, under the win screen and every panel; the lab
	# comes last, on top (push review, 2026-12-19: the peek covered the score).
	_maze_3d = Maze3DPeek.new()
	$HUD.add_child(_maze_3d)
	$HUD.move_child(_maze_3d, 0)
	$HUD.add_child(_maze_lab)


## A new sight from the lab. Its mode only changes the drawing; its lamp size is the hero's
## reach (`ADR-0047`), changed in the core between Gos (the lab waits during a Go).
func _on_lab_sight_changed(sight: Sight) -> void:
	if _manual_play == null:
		_world_view.set_sight(sight)
		return
	var reach := _maze_lab.get_lamp_radius()
	if reach == _manual_play.get_reach():
		# Only the drawing changes. The map shown stays as the playback has shown it: copying
		# the core's map here would show a pass's later tiles early (second follow-up).
		_world_view.set_sight(sight)
		return
	if not _manual_play.set_reach(reach):
		# The lab waits during a Go, so this is a bug: say so, and put the lab and the board
		# back to the hero's reach rather than draw a lamp it does not have (push review
		# 2026-12-20-d and its follow-up).
		push_error(
			(
				"The lamp changed to %d during a Go; the hero keeps %d"
				% [reach, _manual_play.get_reach()]
			)
		)
		_maze_lab.show_lamp_radius(_manual_play.get_reach())
		_world_view.set_sight(_maze_lab.make_sight())
		return
	_world_view.set_sight(sight)
	_forward_events()
	_world_view.show_known(_manual_play.get_known())


func _on_lab_style_changed(style: MazeStyle) -> void:
	_world_view.set_style(style)
	_show_peek_if_open()


## Another angle (`ADR-0039`), or the 3D peek in place of the board (block 4.19).
func _on_lab_view_changed(index: int) -> void:
	var peek := index == MazeLab.VIEW_PEEK
	_maze_3d.visible = peek
	_world_view.visible = not peek
	if not peek:
		_view = ViewAngle.of(index, _maze_config)
		_world_view.set_view(_view)
	_fit_to_screen()
	_show_peek_if_open()


func _show_peek_if_open() -> void:
	if _maze_3d.visible and _world != null:
		_maze_3d.show_world(_world, _world_view.style, _hero_view, _world_view)


## The controls, always on screen under the maze.
func _build_controls_hint() -> void:
	var hint := Label.new()
	hint.text = (
		"Arrows or WASD: move    Space: Go (runs the rules once)    "
		+ "Esc: stop Gos    1-9: switch a rule    - +: speed    R: restart"
	)
	hint.add_theme_font_size_override("font_size", 16)
	# Stops at the program column, so it never runs under its buttons.
	hint.anchor_right = 1.0
	hint.offset_right = -_side_width
	hint.clip_text = true
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = MARGIN
	hint.offset_top = -40
	hint.offset_bottom = -12
	_hint = hint
	$HUD.add_child(hint)
