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


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else OS.get_user_data_dir().path_join("play_check_maze")
	DirAccess.make_dir_recursive_absolute(_out)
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
	root.add_child(_game)
	await _settle(0.3)
	await _shot("m01-old-maze", true)
	await _key(KEY_I)
	await _shot("m02-lab-old-maze")

	# From the old maze, the first ] gives 10; eight presses reach 80.
	for press in 8:
		await _key(KEY_BRACKETRIGHT)
	await _settle(0.2)
	print("LAB DIFFICULTY ", _game._maze_lab.effective_difficulty())
	await _shot("m03-difficulty-80")
	for press in 6:
		await _key(KEY_BRACKETLEFT)
	await _settle(0.2)
	print("LAB DIFFICULTY ", _game._maze_lab.effective_difficulty())
	await _shot("m04-difficulty-20")
	for press in 6:
		await _key(KEY_BRACKETRIGHT)
	await _key(KEY_I)

	for look in ["m05-look-lines", "m06-look-hedge", "m07-look-sketch"]:
		await _key(KEY_M)
		await _settle(0.1)
		await _shot(look, true)
	print("STYLE ", _game._world_view.style.display_name)
	await _key(KEY_M)

	await _key(KEY_V)
	for direction in [KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_RIGHT, KEY_DOWN, KEY_DOWN]:
		await _key(direction)
		await _settle(0.12)
	await _settle(0.2)
	await _shot("m08-lamp-remembered-2", true)
	await _key(KEY_L)
	await _settle(0.1)
	await _shot("m09-lamp-remembered-3")
	await _key(KEY_V)
	await _settle(0.1)
	print("SIGHT ", _game._world_view.get_sight().describe())
	await _shot("m10-lamp-only-3")
	var hero: GridPos = _game.get_current_grid_position()
	print("PLAY CHECK DONE at %d,%d" % [hero.x, hero.y])
	quit()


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
	image.save_png(path)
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
	copy.save_png(path)
	print("shot ", path)
