extends VBoxContainer
class_name MazeLab
## The owner's maze lab (blocks 4.8 to 4.10, 4.13, 4.14): a panel of buttons that draw a new
## maze and change its size, its difficulty, its look and what the player sees, and a readout of what the maze
## measures. A tool for trying the three dials (`ADR-0036` to `ADR-0038`), not part of her
## game. A "Maze lab" button opens it, so nothing has to be remembered; the keys `I`, `[`,
## `]`, `M`, `V` and `L` are shortcuts for the same buttons, listed in the panel. No button
## takes keyboard focus, so Space stays her Go key.

signal difficulty_changed(difficulty: int)
## The same seed at another size (block 4.14).
signal size_changed(size: Vector2i)
## A fresh seed, keeping the lab's size and difficulty (block 4.14).
signal new_maze_requested
signal style_changed(style: MazeStyle)
signal sight_changed(sight: Sight)
## Another angle, or the 3D peek (`ADR-0039`, blocks 4.18 and 4.19): an index into
## `VIEW_LABELS`; `VIEW_PEEK` is the 3D peek, the others are `ViewAngle.Kind` values.
signal view_changed(index: int)

## The looks, in order (`ADR-0037`).
const STYLE_PATHS: Array[String] = [
	"res://src/data/styles/blocks.tres",
	"res://src/data/styles/lines.tres",
	"res://src/data/styles/hedge.tres",
	"res://src/data/styles/sketch.tres",
]
const KEY_PANEL := KEY_I
const KEY_EASIER := KEY_BRACKETLEFT
const KEY_HARDER := KEY_BRACKETRIGHT
const KEY_STYLE := KEY_M
const KEY_SIGHT := KEY_V
const KEY_LAMP := KEY_L
const SIGHT_ORDER: Array[Sight.Mode] = [
	Sight.Mode.FULL, Sight.Mode.LAMP_REMEMBERED, Sight.Mode.LAMP_ONLY
]
const SIGHT_LABELS: Array[String] = ["Full map", "Lamp, remembered", "Lamp only"]
## The View row: the three angles in `ViewAngle.Kind` order, then the 3D peek.
const VIEW_LABELS: Array[String] = ["Top", "Tilted", "Diamond", "3D peek"]
const VIEW_PEEK := 3
## Marks the chosen button in each row, so the choice reads without colour.
const CHOSEN_MARK := "▶ "
const FONT_SIZE := 15
const PANEL_COLOR := Color(0.13, 0.13, 0.16)
const OPEN_TEXT := "Maze lab ▲"
const CLOSE_TEXT := "Maze lab ▼"
const SHORTCUTS := "Shortcuts: I panel   [ ] difficulty   M look   V sight   L lamp size"

var _config: MazeConfig
var _analyzer: MazeAnalyzer
var _level_difficulty := LevelData.LEGACY
var _override := LevelData.LEVEL_DIFFICULTY
var _is_maze := false
## A level that fixes its seed keeps it, so "New maze" waits (`LevelData.maze_spec`).
var _fixed_seed := false
var _level_size := LevelData.LEVEL_SIZE
var _size_override := LevelData.LEVEL_SIZE
var _maze_seed := 0
var _style_index := 0
var _sight_index := 0
var _lamp_index := 1
## Whether a Go is playing, so the lamp's size waits (block 4.32).
var _lamp_waiting := false
var _view_index := 0
var _view_buttons: Array[Button] = []
var _compass: ViewCompass
var _can_remake := true
var _metrics: MazeMetrics

var _panel: PanelContainer
var _open_button: Button
var _new_maze_button: Button
var _seed_label: Label
var _run_label: Label
var _copy_run_button: Button
var _run_id := ""
## Shown in the Run row when this run could not be logged.
const NO_LOG_TEXT := "no log"
## The run before this one (block 4.29b), and whether there was one.
var _previous_run_label: Label
var _copy_previous_button: Button
var _previous_run_id := ""
var _has_previous := false
var _has_run := false
## Shown in the Last run row before a second run has started.
const NO_PREVIOUS_TEXT := "none yet"
var _smaller_button: Button
var _bigger_button: Button
var _level_size_button: Button
var _size_label: Label
var _difficulty_label: Label
var _easier_button: Button
var _harder_button: Button
var _level_button: Button
var _style_buttons: Array[Button] = []
var _sight_buttons: Array[Button] = []
var _lamp_buttons: Array[Button] = []
var _measures: Label


func _init(config: MazeConfig, analyzer: MazeAnalyzer):
	assert(config != null and analyzer != null, "MazeLab requires a config and an analyzer")
	assert(not config.lamp_radii.is_empty(), "MazeLab needs at least one lamp size")
	_config = config
	_analyzer = analyzer
	_lamp_index = mini(_lamp_index, config.lamp_radii.size() - 1)
	_sight_index = config.start_sight
	if _sight_index < 0 or _sight_index >= SIGHT_ORDER.size():
		push_error(
			"MazeConfig.start_sight %d is not a Sight row; showing the full map" % _sight_index
		)
		_sight_index = 0
	_build()
	_refresh()


## A new level: its own difficulty and size again, and the lab's changes forgotten.
func use_level(level: LevelData) -> void:
	_is_maze = level.is_maze()
	_fixed_seed = _is_maze and not level.wants_random_seed()
	_level_difficulty = level.difficulty
	_level_size = level.get_size()
	_override = LevelData.LEVEL_DIFFICULTY
	_size_override = LevelData.LEVEL_SIZE
	_refresh()


## The size `LevelData.maze_spec` should use: the lab's, or `LEVEL_SIZE` for the level's.
func get_size_override() -> Vector2i:
	return _size_override


## The size the maze is made at, in cells.
func effective_size() -> Vector2i:
	return _level_size if _size_override == LevelData.LEVEL_SIZE else _size_override


## The difficulty `LevelData.create_world` should use: the lab's, or the level's.
func get_difficulty_override() -> int:
	return _override


## The difficulty the maze was made at; `LevelData.LEGACY` for an old-style maze.
func effective_difficulty() -> int:
	return _level_difficulty if _override == LevelData.LEVEL_DIFFICULTY else _override


## Whether the maze may be remade now. False on the win screen and in the map editor,
## which wait for her choice (requirement R10): the difficulty buttons grey out and their
## keys do nothing.
func set_can_remake(can_remake: bool) -> void:
	_can_remake = can_remake
	_refresh()


func can_remake() -> bool:
	return _can_remake


## Measures the maze shown now, for the readout, and shows its seed.
func show_maze(world: GridWorld, maze_seed: int) -> void:
	_metrics = _analyzer.measure(world)
	_maze_seed = maze_seed
	_refresh()


## A fresh random maze at the lab's size and difficulty.
func new_maze() -> void:
	if not _can_remake or not _is_maze or _fixed_seed:
		return
	new_maze_requested.emit()


## The same seed one preset size smaller (-1) or bigger (+1) (`MazeConfig.lab_sizes`);
## nothing when no preset lies that way.
func step_size(direction: int) -> void:
	var next := _next_size(direction)
	if not _can_remake or not _is_maze or next == LevelData.LEVEL_SIZE:
		return
	_size_override = next
	_panel.visible = true
	_refresh()
	size_changed.emit(next)


## Back to the level's own size, from the same seed.
func use_level_size() -> void:
	if not _can_remake or _size_override == LevelData.LEVEL_SIZE:
		return
	_size_override = LevelData.LEVEL_SIZE
	_refresh()
	size_changed.emit(_level_size)


## The next preset by cell count that way from the size in use, or `LEVEL_SIZE` for none.
func _next_size(direction: int) -> Vector2i:
	var area := effective_size().x * effective_size().y
	var sizes := _config.lab_sizes.duplicate()
	if direction < 0:
		sizes.reverse()
	for size: Vector2i in sizes:
		var other := size.x * size.y
		if (direction > 0 and other > area) or (direction < 0 and other < area):
			return size
	return LevelData.LEVEL_SIZE


## What the player sees, as the lab is set.
func make_sight() -> Sight:
	var radius: int = _config.lamp_radii[_lamp_index]
	return Sight.new(SIGHT_ORDER[_sight_index], Lamp.new(radius))


func get_style() -> MazeStyle:
	return load(STYLE_PATHS[_style_index])


func is_panel_open() -> bool:
	return _panel.visible


## Shows or hides the "Maze lab" button; the panel and the keys work either way
## (`MazeConfig.lab_button_visible`).
func set_button_visible(shown: bool) -> void:
	_open_button.visible = shown


func toggle_panel() -> void:
	_panel.visible = not _panel.visible
	_refresh()


## Makes the maze 10 easier (-1) or harder (+1) from the same seed.
func step_difficulty(direction: int) -> void:
	var next := _next_difficulty(direction)
	# At 0 or 100 there is nothing to change, so the run is not thrown away (push review,
	# 2026-12-19).
	if not _can_remake or not _is_maze or next == effective_difficulty():
		return
	_override = next
	_panel.visible = true
	_refresh()
	difficulty_changed.emit(_override)


## The difficulty one step that way; an old maze starts the dial from 0.
func _next_difficulty(direction: int) -> int:
	var base := maxi(effective_difficulty(), MazeMaker.EASIEST)
	var step := _config.lab_difficulty_step * signi(direction)
	return clampi(base + step, MazeMaker.EASIEST, MazeMaker.HARDEST)


## Back to the level's own difficulty, from the same seed.
func use_level_difficulty() -> void:
	if not _can_remake or _override == LevelData.LEVEL_DIFFICULTY:
		return
	_override = LevelData.LEVEL_DIFFICULTY
	_refresh()
	difficulty_changed.emit(effective_difficulty())


func choose_style(index: int) -> void:
	_style_index = posmod(index, STYLE_PATHS.size())
	_refresh()
	style_changed.emit(get_style())


func choose_sight(index: int) -> void:
	_sight_index = posmod(index, SIGHT_ORDER.size())
	_refresh()
	sight_changed.emit(make_sight())


## A new lamp size, which is the hero's reach too (`ADR-0047`): it waits while a Go plays.
func choose_lamp(index: int) -> void:
	if _lamp_waiting:
		return
	_lamp_index = posmod(index, _config.lamp_radii.size())
	_refresh()
	sight_changed.emit(make_sight())


## Marks the lamp size `radius` as chosen, without telling anyone: for putting the lab back
## to the hero's reach after a refused change. A size not in the list changes nothing.
func show_lamp_radius(radius: int) -> void:
	var index: int = _config.lamp_radii.find(radius)
	if index >= 0:
		_lamp_index = index
		_refresh()


## The lamp's size now, in steps of walking: the hero's reach.
func get_lamp_radius() -> int:
	return _config.lamp_radii[_lamp_index]


## While a Go plays, the lamp sizes and `L` wait (block 4.32): the reach changes only
## between Gos, so a run and its replay light the same tiles.
func set_lamp_waiting(waiting: bool) -> void:
	_lamp_waiting = waiting
	_refresh()


## Another angle (`ADR-0039`) or the 3D peek. The compass beside the "Maze lab" button shows
## where the arrow keys go in the Diamond view.
func choose_view(index: int) -> void:
	if not _can_remake:
		return
	_view_index = posmod(index, VIEW_LABELS.size())
	var flat := _view_index == VIEW_PEEK
	_compass.set_view(ViewAngle.of(_view_index if not flat else ViewAngle.Kind.TOP, _config))
	_compass.visible = _view_index == ViewAngle.Kind.DIAMOND
	_refresh()
	view_changed.emit(_view_index)


func get_view_index() -> int:
	return _view_index


func get_view_buttons() -> Array[Button]:
	return _view_buttons


func get_compass() -> ViewCompass:
	return _compass


## Handles a shortcut key.
##
## Args:
##     keycode: The key.
## Returns:
##     True when it was a lab key, also when it did nothing (a difficulty key on the win
##     screen).
func handle_key(keycode: int) -> bool:
	match keycode:
		KEY_PANEL:
			toggle_panel()
		KEY_EASIER:
			step_difficulty(-1)
		KEY_HARDER:
			step_difficulty(1)
		KEY_STYLE:
			choose_style(_style_index + 1)
		KEY_SIGHT:
			choose_sight(_sight_index + 1)
		KEY_LAMP:
			choose_lamp(_lamp_index + 1)
		_:
			return false
	return true


## The panel's text: the maze, size and difficulty lines and the measures, for tests and
## the play check.
func get_text() -> String:
	return (
		"Maze %s\nRun %s\nLast run %s\nSize %s\nDifficulty %s\n%s"
		% [
			_seed_label.text,
			_run_id,
			_previous_run_label.text,
			_size_label.text,
			_difficulty_label.text,
			_measures.text
		]
	)


## Shows the short id of the run now playing (block 4.29), and moves the one before it to
## the Last run row (block 4.29b).
func show_run_id(run_id: String) -> void:
	if _has_run:
		_previous_run_id = _run_id
		_has_previous = true
	_has_run = true
	_run_id = run_id
	# An empty id means the run has no log: say so, and offer nothing to copy.
	_run_label.text = run_id if run_id != "" else NO_LOG_TEXT
	_copy_run_button.disabled = run_id == ""
	_previous_run_label.text = (
		NO_PREVIOUS_TEXT
		if not _has_previous
		else (_previous_run_id if _previous_run_id != "" else NO_LOG_TEXT)
	)
	_copy_previous_button.disabled = _previous_run_id == ""


func get_run_id() -> String:
	return _run_id


## The id of the run before this one; empty before a second run, or when it had no log.
func get_previous_run_id() -> String:
	return _previous_run_id


## Puts the run's id on the clipboard, to paste where the run is talked about.
func copy_run_id() -> void:
	if _run_id != "":
		DisplayServer.clipboard_set(_run_id)


## Puts the previous run's id on the clipboard.
func copy_previous_run_id() -> void:
	if _previous_run_id != "":
		DisplayServer.clipboard_set(_previous_run_id)


func get_new_maze_button() -> Button:
	return _new_maze_button


func get_smaller_button() -> Button:
	return _smaller_button


func get_bigger_button() -> Button:
	return _bigger_button


func get_level_size_button() -> Button:
	return _level_size_button


func get_open_button() -> Button:
	return _open_button


func get_easier_button() -> Button:
	return _easier_button


func get_harder_button() -> Button:
	return _harder_button


func get_level_button() -> Button:
	return _level_button


func get_style_buttons() -> Array[Button]:
	return _style_buttons


func get_sight_buttons() -> Array[Button]:
	return _sight_buttons


func get_lamp_buttons() -> Array[Button]:
	return _lamp_buttons


func _build() -> void:
	_panel = PanelContainer.new()
	_panel.visible = false
	# Solid, so the maze's pattern never shows through the text.
	var background := StyleBoxFlat.new()
	background.bg_color = PANEL_COLOR
	background.set_content_margin_all(8.0)
	_panel.add_theme_stylebox_override("panel", background)
	var rows := VBoxContainer.new()
	_panel.add_child(rows)

	_new_maze_button = _button("New maze", new_maze)
	_seed_label = _label("")
	rows.add_child(_row("Maze", [_new_maze_button, _seed_label]))

	# The run's short id (block 4.29): its log is `user://runs/run-<id>.jsonl`.
	_run_label = _label("")
	_copy_run_button = _button("Copy", copy_run_id)
	# Nothing to copy until a run shows its id (the play check of 2026-12-20).
	_copy_run_button.disabled = true
	rows.add_child(_row("Run", [_run_label, _copy_run_button]))
	# The run before it (block 4.29b): winning moves on to the next maze and a new run.
	_previous_run_label = _label(NO_PREVIOUS_TEXT)
	_copy_previous_button = _button("Copy", copy_previous_run_id)
	_copy_previous_button.disabled = true
	rows.add_child(_row("Last run", [_previous_run_label, _copy_previous_button]))

	_size_label = _label("")
	_smaller_button = _button("Smaller", step_size.bind(-1))
	_bigger_button = _button("Bigger", step_size.bind(1))
	_level_size_button = _button("Level's own", use_level_size)
	rows.add_child(_row("Size", [_smaller_button, _size_label, _bigger_button, _level_size_button]))

	_difficulty_label = _label("")
	_easier_button = _button("Easier", step_difficulty.bind(-1))
	_harder_button = _button("Harder", step_difficulty.bind(1))
	_level_button = _button("Level's own", use_level_difficulty)
	rows.add_child(
		_row("Difficulty", [_easier_button, _difficulty_label, _harder_button, _level_button])
	)

	for index in STYLE_PATHS.size():
		var style: MazeStyle = load(STYLE_PATHS[index])
		_style_buttons.append(_button(style.display_name, choose_style.bind(index)))
	rows.add_child(_row("Look", _style_buttons))

	for index in SIGHT_LABELS.size():
		_sight_buttons.append(_button(SIGHT_LABELS[index], choose_sight.bind(index)))
	rows.add_child(_row("Sight", _sight_buttons))

	for index in _config.lamp_radii.size():
		_lamp_buttons.append(_button(str(_config.lamp_radii[index]), choose_lamp.bind(index)))
	rows.add_child(_row("Lamp size", _lamp_buttons))

	for index in VIEW_LABELS.size():
		_view_buttons.append(_button(VIEW_LABELS[index], choose_view.bind(index)))
	rows.add_child(_row("View", _view_buttons))

	_measures = _label("")
	rows.add_child(_measures)
	var shortcuts := _label(SHORTCUTS)
	shortcuts.add_theme_font_size_override("font_size", FONT_SIZE - 3)
	rows.add_child(shortcuts)
	add_child(_panel)

	_open_button = _button(OPEN_TEXT, toggle_panel)
	_open_button.size_flags_vertical = Control.SIZE_SHRINK_END
	_compass = ViewCompass.new()
	_compass.visible = false
	var bottom := HBoxContainer.new()
	bottom.add_child(_open_button)
	bottom.add_child(_compass)
	add_child(bottom)


func _row(title: String, controls: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	var name := _label(title)
	name.custom_minimum_size = Vector2(90, 0)
	row.add_child(name)
	for control in controls:
		row.add_child(control)
	return row


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	return label


## A button that never takes keyboard focus, so Space and the arrows stay with the game.
func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", FONT_SIZE)
	button.pressed.connect(action)
	return button


func _refresh() -> void:
	var difficulty := effective_difficulty()
	var shown := "none (old maze)" if difficulty == LevelData.LEGACY else str(difficulty)
	var source := "level" if _override == LevelData.LEVEL_DIFFICULTY else "lab"
	_difficulty_label.text = "%s, %s" % [shown, source]
	var can_change := _can_remake and _is_maze
	_easier_button.disabled = not can_change or _next_difficulty(-1) == difficulty
	_harder_button.disabled = not can_change or _next_difficulty(1) == difficulty
	_level_button.disabled = not can_change or _override == LevelData.LEVEL_DIFFICULTY
	_new_maze_button.disabled = not can_change or _fixed_seed
	_seed_label.text = "hand-made"
	if _is_maze:
		_seed_label.text = "seed %d%s" % [_maze_seed, ", fixed" if _fixed_seed else ""]
	var size := effective_size()
	var size_source := "level" if _size_override == LevelData.LEVEL_SIZE else "lab"
	_size_label.text = "%d x %d, %s" % [size.x, size.y, size_source] if _is_maze else "fixed"
	_smaller_button.disabled = not can_change or _next_size(-1) == LevelData.LEVEL_SIZE
	_bigger_button.disabled = not can_change or _next_size(1) == LevelData.LEVEL_SIZE
	_level_size_button.disabled = not can_change or _size_override == LevelData.LEVEL_SIZE
	for index in _style_buttons.size():
		var style: MazeStyle = load(STYLE_PATHS[index])
		_mark(_style_buttons[index], style.display_name, index == _style_index)
	for index in _sight_buttons.size():
		_mark(_sight_buttons[index], SIGHT_LABELS[index], index == _sight_index)
	for index in _lamp_buttons.size():
		_mark(_lamp_buttons[index], str(_config.lamp_radii[index]), index == _lamp_index)
		_lamp_buttons[index].disabled = (
			SIGHT_ORDER[_sight_index] == Sight.Mode.FULL or _lamp_waiting
		)
	for index in _view_buttons.size():
		_mark(_view_buttons[index], VIEW_LABELS[index], index == _view_index)
		# The bear walks in pixels; a new angle mid-walk would send it to old positions
		# (push review, 2026-12-19). So the view waits, like the maze, until she chooses.
		_view_buttons[index].disabled = not _can_remake
	_measures.text = "\n".join(_metrics.describe()) if _metrics != null else ""
	_open_button.text = CLOSE_TEXT if _panel.visible else OPEN_TEXT


func _mark(button: Button, text: String, chosen: bool) -> void:
	button.text = CHOSEN_MARK + text if chosen else text
