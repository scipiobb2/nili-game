extends PanelContainer
class_name MazeLab
## The owner's maze lab (blocks 4.8 to 4.10): test keys that change the maze's difficulty,
## its look and what the player sees, and a readout of what the maze measures. A tool for
## trying the three dials (`ADR-0036` to `ADR-0038`), not part of her game, so the controls
## hint leaves it out; the panel `I` opens lists the other keys.

signal difficulty_changed(difficulty: int)
signal style_changed(style: MazeStyle)
signal sight_changed(sight: Sight)

## The looks `M` steps through, in order (`ADR-0037`).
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

var _config: MazeConfig
var _analyzer: MazeAnalyzer
var _label: Label
var _level_difficulty := LevelData.LEGACY
var _override := LevelData.LEVEL_DIFFICULTY
var _style_index := 0
var _sight_index := 0
var _lamp_index := 1
var _metrics: MazeMetrics


func _init(config: MazeConfig, analyzer: MazeAnalyzer):
	assert(config != null and analyzer != null, "MazeLab requires a config and an analyzer")
	assert(not config.lamp_radii.is_empty(), "MazeLab needs at least one lamp size")
	_config = config
	_analyzer = analyzer
	_lamp_index = mini(_lamp_index, config.lamp_radii.size() - 1)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 15)
	add_child(_label)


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


## Handles a key press.
##
## Args:
##     keycode: The key.
##     can_remake: False while the maze must not change, such as on the win screen; the
##         difficulty keys are then taken and ignored.
## Returns:
##     True when it was a lab key.
func handle_key(keycode: int, can_remake: bool = true) -> bool:
	match keycode:
		KEY_PANEL:
			visible = not visible
		KEY_EASIER, KEY_HARDER:
			if not can_remake:
				return true
			var base := maxi(effective_difficulty(), MazeMaker.EASIEST)
			var step := _config.lab_difficulty_step * (1 if keycode == KEY_HARDER else -1)
			_override = clampi(base + step, MazeMaker.EASIEST, MazeMaker.HARDEST)
			visible = true
			difficulty_changed.emit(_override)
		KEY_STYLE:
			_style_index = (_style_index + 1) % STYLE_PATHS.size()
			style_changed.emit(get_style())
		KEY_SIGHT:
			_sight_index = (_sight_index + 1) % SIGHT_ORDER.size()
			sight_changed.emit(make_sight())
		KEY_LAMP:
			_lamp_index = (_lamp_index + 1) % _config.lamp_radii.size()
			sight_changed.emit(make_sight())
		_:
			return false
	_refresh()
	return true


func get_text() -> String:
	return _label.text


func _refresh() -> void:
	var difficulty := effective_difficulty()
	var shown := "none (old maze)" if difficulty == LevelData.LEGACY else str(difficulty)
	var source := "level" if _override == LevelData.LEVEL_DIFFICULTY else "lab"
	var lines: Array[String] = [
		"Maze lab (I: hide)",
		"Difficulty %s, %s   [ ]: easier, harder" % [shown, source],
		"Look: %s   M: next look" % get_style().display_name,
		"Sight: %s   V: next   L: lamp size" % make_sight().describe(),
	]
	if _metrics != null:
		lines.append_array(_metrics.describe())
	_label.text = "\n".join(lines)
