extends VBoxContainer
class_name MazeLab
## The owner's maze lab (blocks 4.8 to 4.10, 4.13): a panel of buttons that change the
## maze's difficulty, its look and what the player sees, and a readout of what the maze
## measures. A tool for trying the three dials (`ADR-0036` to `ADR-0038`), not part of her
## game. A "Maze lab" button opens it, so nothing has to be remembered; the keys `I`, `[`,
## `]`, `M`, `V` and `L` are shortcuts for the same buttons, listed in the panel. No button
## takes keyboard focus, so Space stays her Go key.

signal difficulty_changed(difficulty: int)
signal style_changed(style: MazeStyle)
signal sight_changed(sight: Sight)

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
var _style_index := 0
var _sight_index := 0
var _lamp_index := 1
var _can_remake := true
var _metrics: MazeMetrics

var _panel: PanelContainer
var _open_button: Button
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
	_build()
	_refresh()


## A new level: its own difficulty again, and the lab's change forgotten.
func use_level(level_difficulty: int) -> void:
	_level_difficulty = level_difficulty
	_override = LevelData.LEVEL_DIFFICULTY
	_refresh()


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


## Measures the maze shown now, for the readout.
func show_maze(world: GridWorld) -> void:
	_metrics = _analyzer.measure(world)
	_refresh()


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
	if not _can_remake:
		return
	var base := maxi(effective_difficulty(), MazeMaker.EASIEST)
	var step := _config.lab_difficulty_step * signi(direction)
	_override = clampi(base + step, MazeMaker.EASIEST, MazeMaker.HARDEST)
	_panel.visible = true
	_refresh()
	difficulty_changed.emit(_override)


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


func choose_lamp(index: int) -> void:
	_lamp_index = posmod(index, _config.lamp_radii.size())
	_refresh()
	sight_changed.emit(make_sight())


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


## The panel's text: the difficulty line and the measures, for tests and the play check.
func get_text() -> String:
	return "Difficulty %s\n%s" % [_difficulty_label.text, _measures.text]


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

	_measures = _label("")
	rows.add_child(_measures)
	var shortcuts := _label(SHORTCUTS)
	shortcuts.add_theme_font_size_override("font_size", FONT_SIZE - 3)
	rows.add_child(shortcuts)
	add_child(_panel)

	_open_button = _button(OPEN_TEXT, toggle_panel)
	_open_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(_open_button)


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
	_easier_button.disabled = not _can_remake
	_harder_button.disabled = not _can_remake
	_level_button.disabled = not _can_remake or _override == LevelData.LEVEL_DIFFICULTY
	for index in _style_buttons.size():
		var style: MazeStyle = load(STYLE_PATHS[index])
		_mark(_style_buttons[index], style.display_name, index == _style_index)
	for index in _sight_buttons.size():
		_mark(_sight_buttons[index], SIGHT_LABELS[index], index == _sight_index)
	for index in _lamp_buttons.size():
		_mark(_lamp_buttons[index], str(_config.lamp_radii[index]), index == _lamp_index)
		_lamp_buttons[index].disabled = SIGHT_ORDER[_sight_index] == Sight.Mode.FULL
	_measures.text = "\n".join(_metrics.describe()) if _metrics != null else ""
	_open_button.text = CLOSE_TEXT if _panel.visible else OPEN_TEXT


func _mark(button: Button, text: String, chosen: bool) -> void:
	button.text = CHOSEN_MARK + text if chosen else text
