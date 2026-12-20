extends SceneTree
## Drives the real game window through the maze lab's play check
## (`game/tests/visual/play-check-maze.md`, blocks 4.8 to 4.10) and saves a screenshot at
## each step. Keys go through Godot's input pipeline, as a player's would. A few shots also
## get a greyscale copy, to check that each look reads without colour.
##
## Run from the repository root:
##     ~/.local/bin/godot --path game --resolution 1600x900 \
##         --script res://tests/visual/play_check_maze_driver.gd -- <output folder>

## The third E1 maze's size, with a fixed seed so every run shows the same maze.
const COLS := 21
const ROWS := 12
const SEED := 4242
## A greyscale copy is made at this width, which keeps the per-pixel loop quick.
const GREY_WIDTH := 800

var _out := ""
var _game: Node
## Set when a write failed; the check then never reports done.
var _failed := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("play_check_maze")
	# A write that fails stops the check: a clean finish must mean every shot exists.
	_check(DirAccess.make_dir_recursive_absolute(_out), _out)
	_run.call_deferred()


func _run() -> void:
	var level := LevelData.new()
	level.maze_cols = COLS
	level.maze_rows = ROWS
	level.maze_seed = SEED
	level.tile_size = 0.0
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	_game = scene.instantiate()
	_game.level_data = level
	_game.telemetry_enabled = false
	_game.progress_directory = "user://test_progress"
	_game.run_log_directory = ""
	_game.program_directory = ""
	root.add_child(_game)
	await _settle(0.3)
	# Block 4.31 (`ADR-0046`): the game opens in the remembered lamp.
	print("START SIGHT ", _game._world_view.get_sight().describe())
	await _shot("m01-old-maze", true)
	var lab: MazeLab = _game._maze_lab
	await _click(lab.get_open_button())
	await _shot("m02-lab-old-maze")
	# The maze's shape needs the whole map: one click switches back to it.
	await _click(lab.get_sight_buttons()[0])
	print("SIGHT ", _game._world_view.get_sight().describe())

	# Block 4.13: the panel's buttons, clicked as the owner would. From the old maze, the
	# first "Harder" gives 10; eight clicks reach 80.
	for click in 8:
		await _click(lab.get_harder_button())
	await _settle(0.2)
	print("LAB DIFFICULTY ", lab.effective_difficulty())
	await _shot("m03-difficulty-80")
	for click in 6:
		await _click(lab.get_easier_button())
	await _settle(0.2)
	print("LAB DIFFICULTY ", lab.effective_difficulty())
	await _shot("m04-difficulty-20")
	for click in 6:
		await _click(lab.get_harder_button())

	# Each look: chosen on the panel, then the panel closed by its shortcut for the shot.
	var looks := {1: "m05-look-lines", 2: "m06-look-hedge", 3: "m07-look-sketch"}
	for index in looks:
		await _click(lab.get_style_buttons()[index])
		await _key(KEY_I)
		await _settle(0.1)
		await _shot(looks[index], true)
		await _key(KEY_I)
	print("STYLE ", _game._world_view.style.display_name)
	await _click(lab.get_style_buttons()[0])

	await _click(lab.get_sight_buttons()[1])
	await _click(lab.get_open_button())
	for direction in [KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_RIGHT, KEY_DOWN, KEY_DOWN]:
		await _key(direction)
		await _settle(0.12)
	await _settle(0.2)
	await _shot("m08-lamp-remembered-2", true)
	await _click(lab.get_open_button())
	await _click(lab.get_lamp_buttons()[2])
	await _settle(0.1)
	await _shot("m09-lamp-remembered-3-panel")
	await _click(lab.get_sight_buttons()[2])
	await _click(lab.get_open_button())
	await _settle(0.1)
	print("SIGHT ", _game._world_view.get_sight().describe())
	await _shot("m10-lamp-only-3")

	# Block 4.14: back to the full map, two sizes bigger. This level fixes its seed so every
	# run shows the same maze, so "New maze" must be greyed; the scene test
	# `test_lab_new_maze_keeps_the_lab_size_and_difficulty` covers a random-seed level.
	await _click(lab.get_open_button())
	await _click(lab.get_sight_buttons()[0])
	await _click(lab.get_bigger_button())
	await _click(lab.get_bigger_button())
	await _settle(0.3)
	var size := lab.effective_size()
	print("LAB SIZE %d x %d" % [size.x, size.y])
	await _shot("m11-size-35x20")
	var before: int = _game._maze_seed
	await _click(lab.get_new_maze_button())
	await _settle(0.3)
	print(
		"NEW MAZE GREYED ",
		lab.get_new_maze_button().disabled,
		" SEED KEPT ",
		_game._maze_seed == before
	)
	await _shot("m12-new-maze-greyed")

	# Blocks 4.18 and 4.19 (`ADR-0039`): back to the level's size, then each angle, walking
	# a few steps so the hero shows away from the corner, then the 3D peek.
	await _click(lab.get_level_size_button())
	for direction in [KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_RIGHT]:
		await _key(direction)
		await _settle(0.12)
	await _click(lab.get_view_buttons()[1])
	await _click(lab.get_open_button())
	await _settle(0.2)
	await _shot("m13-view-tilted", true)
	await _click(lab.get_open_button())
	await _click(lab.get_view_buttons()[2])
	await _click(lab.get_open_button())
	await _settle(0.2)
	print("COMPASS SHOWN ", lab.get_compass().visible)
	await _shot("m14-view-diamond")
	await _click(lab.get_open_button())
	await _click(lab.get_style_buttons()[2])
	await _click(lab.get_open_button())
	await _settle(0.2)
	print("DIAMOND STYLE ", _game._world_view.style.display_name)
	await _shot("m15-view-diamond-hedge")
	await _click(lab.get_open_button())
	await _click(lab.get_style_buttons()[0])
	await _click(lab.get_view_buttons()[3])
	await _click(lab.get_open_button())
	await _settle(1.5)
	print("PEEK WALLS ", _game._maze_3d.wall_count(), " OF ", _game._world.get_walls().size())
	await _shot("m16-3d-peek")
	await _settle(2.0)
	await _shot("m17-3d-peek-turned")
	await _click(lab.get_open_button())
	await _click(lab.get_view_buttons()[0])
	var hero: GridPos = _game.get_current_grid_position()
	if not _failed:
		print("PLAY CHECK DONE at %d,%d" % [hero.x, hero.y])
	quit()


## A left click on a button's centre, through the viewport's input, as a mouse would.
func _click(button: Button) -> void:
	await process_frame
	var at := button.get_global_rect().get_center()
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


## Saves the window; with `grey`, also a smaller greyscale copy.
func _shot(name: String, grey: bool = false) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := _out.path_join(name + ".png")
	_check(image.save_png(path), path)
	print("shot ", path)
	if grey:
		_save_grey(image, _out.path_join(name + "-grey.png"))


func _save_grey(image: Image, path: String) -> void:
	var copy := image.duplicate() as Image
	var height := roundi(copy.get_height() * float(GREY_WIDTH) / copy.get_width())
	copy.resize(GREY_WIDTH, height)
	for y in copy.get_height():
		for x in copy.get_width():
			var luminance := copy.get_pixel(x, y).get_luminance()
			copy.set_pixel(x, y, Color(luminance, luminance, luminance))
	_check(copy.save_png(path), path)
	print("shot ", path)


## Stops the check with a failing exit code when a write failed (push review, 2026-12-19).
func _check(result: Error, path: String) -> void:
	if result != OK:
		_failed = true
		printerr("PLAY CHECK FAILED: cannot write %s (%s)" % [path, error_string(result)])
		quit(1)
