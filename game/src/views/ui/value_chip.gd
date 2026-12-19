extends Button
class_name ValueChip
## A value on a card (`ADR-0041`, `design/rule-editor.md` section 4): a rounded tab showing
## the value, such as "×4" on the loop's head. Tapping it opens a picker of the allowed
## values next to it (`NumberPicker`); there is no typing. At least 44 by 44 (U4).

## A value was picked.
signal value_picked(value: int)

const FONT_SIZE := 20

var _values: Array[int] = []
var _value := 0
var _prefix := ""
var _picker: NumberPicker


func _init(prefix: String = "") -> void:
	_prefix = prefix
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(IconButton.MIN_SIDE + 12, IconButton.MIN_SIDE)
	add_theme_font_size_override("font_size", FONT_SIZE)
	_picker = NumberPicker.new()
	_picker.picked.connect(_on_picked)
	add_child(_picker)
	pressed.connect(toggle_picker)


## The values the picker offers, in order, and the one shown now.
func set_values(values: Array[int], value: int) -> void:
	assert(values.has(value), "The chip's value %d is not among its values" % value)
	_values = values
	_value = value
	text = "%s%d" % [_prefix, value]


func get_value() -> int:
	return _value


func toggle_picker() -> void:
	if _picker.visible:
		close_picker()
	else:
		_picker.show_values(_values, _value, get_global_rect())


func close_picker() -> void:
	_picker.visible = false


func is_picker_open() -> bool:
	return _picker.visible


func get_picker() -> NumberPicker:
	return _picker


func _on_picked(value: int) -> void:
	close_picker()
	value_picked.emit(value)
