extends VBoxContainer
class_name TestMaze
## The editor screen's Test tab (`design/rule-editor.md`, The Test tab; `ADR-0045`): the maze
## the owner came from, on a play of its own, so the maze's attempt, hero, chalk and dice are
## left as they were. Go runs the current program block by block, pass by pass, at the game's
## speed; the screen shows each check on its cards through the signals below.

## A rule was checked, skipped or marked too late: its number from 1, and the card's check.
signal check_shown(rule_number: int, check: String)
## Block `number` (from 1) of a program of two or more blocks starts.
signal block_started(number: int)
## A pass of a looping block starts: pass `number` of `of` (0 for until stuck).
signal pass_started(number: int, of: int)
## A test Go starts (true) or has finished (false): the screen locks editing meanwhile.
signal running_changed(running: bool)
## The test started again: a restart or a new maze.
signal reset_done

const GO_TEXT := "Go"
const RESTART_TEXT := "Restart"
const NEW_MAZE_TEXT := "New maze"
const SLOWER_TEXT := "Slower -"
const FASTER_TEXT := "+ Faster"
const EXIT_NOTE := "The test hero reached the exit."
const NOTHING_NOTE := "Nothing changed."
const STOPPED_NOTE := "Stopped after this pass."
const BUTTON_HEIGHT := 44.0
## The board's margin inside the tab, in pixels.
const BOARD_MARGIN := 8.0

var _play: ManualPlay
var _world: GridWorld
var _book: RuleBook
var _round_limit := 0
var _seed := 0
## Seconds per playback step: the game's speed, read at each step.
var _step_seconds: Callable = func() -> float: return 0.0
## Builds a fresh random maze of the same size: returns {"world": GridWorld, "seed": int},
## or an empty Dictionary when the level is hand-made.
var _new_maze: Callable
var _running := false
var _stop_asked := false
## Bumped on every restart, so a playback still waiting stops.
var _generation := 0
var _chalk: Array[Vector2i] = []

var _go_button: Button
var _restart_button: Button
var _new_maze_button: Button
var _slower_button: Button
var _faster_button: Button
var _speed_label: Label
## Changes the game's speed by a step (-1 slower, +1 faster) and returns its words, such as
## "Speed 2x"; one speed for the maze and the test.
var _change_speed: Callable
var _note: Label
var _board: SubViewportContainer
var _viewport: SubViewport
var _world_view: WorldView
var _hero_view: HeroView


func _init() -> void:
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_go_button = _button(GO_TEXT, go)
	_restart_button = _button(RESTART_TEXT, restart)
	_new_maze_button = _button(NEW_MAZE_TEXT, new_maze)
	for button in [_go_button, _restart_button, _new_maze_button]:
		row.add_child(button)
	add_child(row)
	# The game's speed, here too (the owner, 2026-12-20: testing at one speed makes no sense).
	var speed_row := HBoxContainer.new()
	speed_row.add_theme_constant_override("separation", 8)
	_slower_button = _button(SLOWER_TEXT, func(): _step_speed(-1))
	_speed_label = Label.new()
	_speed_label.add_theme_font_size_override("font_size", EditorScreen.FONT_SIZE)
	_speed_label.add_theme_color_override("font_color", EditorScreen.INK)
	_speed_label.custom_minimum_size = Vector2(120, BUTTON_HEIGHT)
	_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speed_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_faster_button = _button(FASTER_TEXT, func(): _step_speed(1))
	for control in [_slower_button, _speed_label, _faster_button]:
		speed_row.add_child(control)
	add_child(speed_row)
	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 15)
	_note.add_theme_color_override("font_color", EditorScreen.INK)
	add_child(_note)
	_board = SubViewportContainer.new()
	_board.stretch = true
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport = SubViewport.new()
	_viewport.transparent_bg = true
	_board.add_child(_viewport)
	add_child(_board)
	_world_view = WorldView.new()
	_hero_view = HeroView.new()
	_world_view.add_child(_hero_view)
	_world_view.watch_hero(_hero_view)
	_viewport.add_child(_world_view)
	_board.resized.connect(_fit)


## Gives the test its maze and program.
##
## Args:
##     world: The maze she came from; never changed by the test.
##     seed: That maze's seed, which starts the test's dice.
##     book: The program, shared with the editor.
##     round_limit: The most rounds a "repeat until stuck" block runs.
##     step_seconds: Seconds per playback step, the game's speed.
##     new_maze: Builds a fresh maze of the same size (see `_new_maze`).
func setup(
	world: GridWorld,
	seed: int,
	book: RuleBook,
	round_limit: int,
	step_seconds: Callable,
	new_maze: Callable,
	change_speed: Callable = Callable()
) -> void:
	_change_speed = change_speed
	_book = book
	_round_limit = round_limit
	_step_seconds = step_seconds
	_new_maze = new_maze
	_use(world, seed)
	_new_maze_button.disabled = not _new_maze.is_valid()
	_slower_button.visible = _change_speed.is_valid()
	_faster_button.visible = _change_speed.is_valid()
	_speed_label.text = _change_speed.call(0) if _change_speed.is_valid() else ""


## Uses `world` from its start: a new play, the board drawn again, the note cleared.
func _use(world: GridWorld, seed: int) -> void:
	_generation += 1
	_world = world
	_seed = seed
	_play = ManualPlay.new(world, MovementService.new())
	_play.set_random_seed(seed)
	_play.set_round_limit(_round_limit)
	_play.set_rules(_book)
	_world_view.set_world(world)
	_world_view.reveal_all()
	_chalk.clear()
	_world_view.set_chalk(_chalk)
	_set_running(false)
	_note.text = ""
	_sync_hero()
	_fit()
	reset_done.emit()


## A step slower (-1) or faster (+1); a test Go already playing takes the new speed at its
## next step.
func _step_speed(step: int) -> void:
	if _change_speed.is_valid():
		_speed_label.text = _change_speed.call(step)


func get_speed_text() -> String:
	return _speed_label.text


func is_running() -> bool:
	return _running


func get_note() -> String:
	return _note.text


func get_hero_position() -> GridPos:
	return _play.get_current_position()


func get_world() -> GridWorld:
	return _world


## Runs the program once from where the test hero stands, and plays it back.
func go() -> void:
	if _running or _play == null or _play.is_at_goal():
		return
	_note.text = ""
	_stop_asked = false
	_set_running(true)
	_play.take_new_events()
	_play.run_rules()
	_play_back(_generation)


## Esc during a test Go: it ends after the pass playing now (`ADR-0021`).
func stop() -> bool:
	if not _running:
		return false
	_stop_asked = true
	_play.stop_repeat()
	_note.text = STOPPED_NOTE
	return true


## The test hero back on the start; chalk and crumbs gone.
func restart() -> void:
	if _play == null:
		return
	_use(_world, _seed)


## A fresh random maze of the same size, for the test only.
func new_maze() -> void:
	if not _new_maze.is_valid():
		return
	var made: Dictionary = _new_maze.call()
	if made.is_empty():
		return
	_use(made["world"], made["seed"])


func _play_back(generation: int) -> void:
	var changes := 0
	while true:
		for event in _play.take_new_events():
			if generation != _generation:
				return
			changes += _show(event)
			var seconds: float = _step_seconds.call()
			if seconds > 0.0 and is_inside_tree():
				await get_tree().create_timer(seconds).timeout
				if generation != _generation:
					return
		if _stop_asked or not _play.has_passes_left():
			break
		_play.run_next_pass()
	_sync_hero()
	if _play.is_at_goal():
		_note.text = EXIT_NOTE
	elif changes == 0:
		_note.text = NOTHING_NOTE
	_set_running(false)


## Shows one event on the board or the cards; returns 1 when it changed something.
func _show(event: RunEvent) -> int:
	var fields := event.get_fields()
	match event.kind:
		RunEvent.KIND_RULE_CHECKED:
			check_shown.emit(
				fields["rule"], RuleCard.CHECK_YES if fields["held"] else RuleCard.CHECK_NO
			)
		RunEvent.KIND_RULE_SKIPPED:
			check_shown.emit(fields["rule"], RuleCard.CHECK_SKIPPED)
		RunEvent.KIND_RULE_MISSED:
			check_shown.emit(fields["rule"], RuleCard.CHECK_MISSED)
		RunEvent.KIND_BLOCK_STARTED:
			block_started.emit(fields["block"])
		RunEvent.KIND_PASS_STARTED:
			pass_started.emit(fields["pass"], fields["of"])
		RunEvent.KIND_CHALK_MARKED:
			_chalk.append(Vector2i(fields["tile"]["x"], fields["tile"]["y"]))
			_world_view.set_chalk(_chalk)
			return 1
		RunEvent.KIND_TURNED:
			_hero_view.set_facing(RunEvent.direction_vector(fields["facing"]))
			return 1
		RunEvent.KIND_MOVE:
			var direction := RunEvent.direction_vector(fields["direction"])
			_hero_view.set_facing(direction)
			if fields["outcome"] == "moved":
				var to: Dictionary = fields["position_after"]
				var seconds: float = _step_seconds.call()
				_hero_view.move_along(
					[GridPos.new(to["x"], to["y"])] as Array[GridPos], seconds * 0.6
				)
				return 1
			_hero_view.play_bonk(direction)
	return 0


func _sync_hero() -> void:
	if _play == null:
		return
	_hero_view.set_grid_position(_play.get_current_position())
	_hero_view.set_facing(_play.get_facing())


## Fits the maze to the tab: the largest whole tile size, from the top.
func _fit() -> void:
	if _world == null or _board.size.x <= 0.0:
		return
	var room := _board.size - Vector2(BOARD_MARGIN, BOARD_MARGIN) * 2.0
	var tile := floorf(minf(room.x / _world.width, room.y / _world.height))
	tile = maxf(tile, 4.0)
	_world_view.position = Vector2(BOARD_MARGIN, BOARD_MARGIN)
	_world_view.tile_size = tile
	_hero_view.tile_size = tile
	_hero_view.chance_view.tile_size = tile
	_world_view.queue_redraw()
	_sync_hero()


func _set_running(running: bool) -> void:
	if _running == running:
		return
	_running = running
	_restart_button.disabled = false
	_new_maze_button.disabled = running or not _new_maze.is_valid()
	_go_button.disabled = running
	running_changed.emit(running)


func _button(text: String, on_press: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(110, BUTTON_HEIGHT)
	button.add_theme_font_size_override("font_size", EditorScreen.FONT_SIZE)
	button.pressed.connect(on_press)
	return button
