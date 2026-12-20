extends SceneTree
## Drives the real game window through the random-choice play check
## (`game/tests/visual/play-check-random.md`, block 4.22): the "crossroads" and "pick a way"
## cards in the drawers in every view, then a Go that rolls the spinner at a three-way
## junction and one that tosses the coin at a two-way one.
##
## Run from the repository root:
##     ~/.local/bin/godot --path game --resolution 1600x900 \
##         --script res://tests/visual/play_check_random_driver.gd -- <output folder>

## Below this frame rate the steps' timing no longer holds, so the check refuses.
const MIN_FPS := 20.0
## A plus-shaped junction at (3, 2); the hero comes in from the left, so three ways are on.
const PLUS_OPEN: Array[Vector2i] = [
	Vector2i(3, 0),
	Vector2i(3, 1),
	Vector2i(0, 2),
	Vector2i(1, 2),
	Vector2i(2, 2),
	Vector2i(3, 2),
	Vector2i(4, 2),
	Vector2i(5, 2),
	Vector2i(6, 2),
	Vector2i(3, 3),
	Vector2i(3, 4),
]
const PROGRESS := "user://test_progress_random"
## How long to wait for a roll to show, in frames, before calling it missing.
const ROLL_WAIT_FRAMES := 600

var _out := ""
var _game: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("play_check_random")
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	_clear_progress()
	await _start(_plus_level())
	# A window that opened behind another is throttled until it is brought forward: wait
	# for it (as the editor check does) rather than refuse at once.
	var waited := 0.0
	if Engine.get_frames_per_second() < MIN_FPS:
		print("WAITING for the game window to be in front (up to 30 s)")
	while Engine.get_frames_per_second() < MIN_FPS and waited < 30.0:
		await _settle(0.5)
		waited += 0.5
	await _settle(1.0)
	var fps := Engine.get_frames_per_second()
	if fps < MIN_FPS:
		print("PLAY CHECK REFUSED: %d fps; keep the game window visible and rerun" % fps)
		quit(1)
		return
	var panel: RulePanel = _game._rule_panel
	# The cards on the editor screen (`ADR-0044`): a selected half offers its own cards, in
	# each of the screen's views; Code shows on its right side instead.
	panel.set_editing(true)
	var screen: EditorScreen = _game._editor_screen
	var editor: ProgramEditor = _game._program_editor
	for view in [RuleCard.VIEW_PICTURES, RuleCard.VIEW_SYMBOLS, RuleCard.VIEW_WORDS]:
		screen.set_view(view)
		for kind in [ProgramEditor.SELECT_WHEN, ProgramEditor.SELECT_DO]:
			editor.select(kind, 0)
			screen._refresh()
			await _settle(0.15)
			await _shot("01-%s-%s" % [kind, view])
	screen.set_view(RuleCard.VIEW_PICTURES)
	editor.let_go()
	_use_random_walker()
	panel.set_editing(false)
	await _settle(0.1)
	await _shot("02-random-walker-cards")
	await _go_and_wait_for_roll("SPINNER", "03-spinner")
	panel.set_view("code")
	await _settle(0.1)
	await _shot("04-code-view")
	panel.set_view(RuleCard.VIEW_PICTURES)

	# The coin: the rules check's level, a T junction at (3, 2) reached from the left.
	_game.queue_free()
	await _settle(0.2)
	var rules_driver = load("res://tests/visual/play_check_driver.gd").new()
	await _start(rules_driver._check_level())
	_use_random_walker()
	# Real key presses, as a player's: the game takes hand moves through its input path.
	for step in 3:
		await _key(KEY_RIGHT)
		await _settle(0.15)
	await _go_and_wait_for_roll("COIN", "05-coin")

	# Facing (block 4.25): a restart faces the start's first open way; "wall ahead: turn
	# right" then "wall on my left: step" walks along the corridor's top wall.
	_game._on_restart_requested()
	await _settle(0.2)
	print("FACING AT START %s" % RunEvent.direction_name(_game._hero_view.get_facing()))
	await _shot("06-facing-at-start")
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_WALL_AHEAD, Rule.ACTION_TURN_RIGHT))
	book.add(Rule.new(Rule.CONDITION_WALL_LEFT, Rule.ACTION_STEP))
	_game._rule_book.restore(book)
	_game._rule_panel.set_book(_game._rule_book)
	for press in 4:
		_game._on_go_requested()
		await _settle(1.2)
	print(
		(
			"FACING AFTER %s at %s"
			% [
				RunEvent.direction_name(_game._hero_view.get_facing()),
				_tile_text(_game.get_current_grid_position())
			]
		)
	)
	await _shot("07-facing-walk")
	_game._rule_panel.set_view(RuleCard.VIEW_WORDS)
	await _settle(0.2)
	await _shot("08-facing-words")
	print("RANDOM CHECK DONE")
	quit()


func _start(level: LevelData) -> void:
	_game = load("res://src/views/game_root.tscn").instantiate()
	_game.level_data = level
	_game.telemetry_enabled = false
	_game.progress_directory = PROGRESS
	_game.run_log_directory = ""
	_game.program_directory = ""
	root.add_child(_game)
	await _settle(1.0)


## Crossroads: pick a way; one way on: take it; dead end: turn back. All switched on.
func _use_random_walker() -> void:
	var book := RuleBook.new()
	for spec in [
		[Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY],
		[Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY],
		[Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK],
	]:
		book.add(Rule.new(spec[0], spec[1]))
	_game._rule_book.restore(book)
	_game._rule_panel.set_book(_game._rule_book)


## Presses Go until the roll shows, then saves the shot and prints the device and the pick.
func _go_and_wait_for_roll(label: String, shot: String) -> void:
	var chance: ChanceView = _game._hero_view.chance_view
	for press in 6:
		_game._on_go_requested()
		for frame in ROLL_WAIT_FRAMES / 6:
			await process_frame
			if chance.is_showing():
				await _shot(shot)
				print(
					(
						"%s %s picked %s"
						% [
							label,
							chance.get_device(),
							RunEvent.direction_name(chance.get_picked_way())
						]
					)
				)
				await _settle(1.5)
				return
	print("%s NO ROLL SEEN" % label)


func _plus_level() -> LevelData:
	var level := LevelData.new()
	level.width = 7
	level.height = 5
	level.start = Vector2i(0, 2)
	level.goal = Vector2i(6, 2)
	level.tile_size = 0.0
	var walls: Array[Vector2i] = []
	for y in level.height:
		for x in level.width:
			if not PLUS_OPEN.has(Vector2i(x, y)):
				walls.append(Vector2i(x, y))
	level.walls = walls
	return level


## A fresh progress folder, so every card counts as seen and no badge varies by machine.
func _clear_progress() -> void:
	var folder := ProjectSettings.globalize_path(PROGRESS)
	if DirAccess.dir_exists_absolute(folder):
		for file in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(folder.path_join(file))


func _tile_text(at: GridPos) -> String:
	return "%d,%d" % [at.x, at.y]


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
	await process_frame
	root.get_texture().get_image().save_png(_out.path_join(name + ".png"))
