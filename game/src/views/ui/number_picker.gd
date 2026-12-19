extends PanelContainer
class_name NumberPicker
## The picker a value chip opens (`ADR-0041`): one big button per allowed number in a grid,
## the chosen one pressed. It floats under its chip, over whatever is there, and closes on
## a pick, on a second tap of the chip, or on Esc when no Go plays.

signal picked(value: int)

const COLUMNS := 5
const BUTTON_SIDE := 48.0
const FONT_SIZE := 18

var _grid: GridContainer
var _buttons := {}


func _init() -> void:
	top_level = true
	visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.22, 0.22, 0.26)
	style.set_border_width_all(3)
	style.border_color = RuleCard.PAPER
	style.set_content_margin_all(6)
	add_theme_stylebox_override("panel", style)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	add_child(_grid)


## Fills the grid with `values`, marks `current`, and shows it under `below`.
func show_values(values: Array[int], current: int, below: Rect2) -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_buttons.clear()
	for value in values:
		var button := Button.new()
		button.text = str(value)
		button.toggle_mode = true
		button.button_pressed = value == current
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(BUTTON_SIDE, BUTTON_SIDE)
		button.add_theme_font_size_override("font_size", FONT_SIZE)
		button.pressed.connect(func(): picked.emit(value))
		_grid.add_child(button)
		_buttons[value] = button
	reset_size()
	var width := get_combined_minimum_size().x
	# Under the chip, right edges aligned, so it never runs off the right of the screen.
	global_position = Vector2(below.end.x - width, below.end.y + 4)
	visible = true


## The button for `value`, or null.
func get_button(value: int) -> Button:
	return _buttons.get(value)


## The numbers it offers, in order.
func get_values() -> Array[int]:
	var values: Array[int] = []
	for value in _buttons:
		values.append(value)
	return values
