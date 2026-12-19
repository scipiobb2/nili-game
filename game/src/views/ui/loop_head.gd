extends HBoxContainer
class_name LoopHead
## The head of the loop bracket (`ADR-0041`): the loop's words and count, and while editing
## "−", "+" and a bin. Dragged, it carries the loop to the bin; a loop card dropped on it
## swaps the loop.

signal structure_dropped(key: String)
## A click that was not the start of a drag: a chosen loop card can be put here.
signal tapped

var label: Label
## True while editing: only then can the head be dragged.
var editing := false
var _dragged := false


func _init() -> void:
	label = Label.new()
	label.add_theme_font_size_override("font_size", 20)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# A long count note ("Repeat ×20   left: 19") must never widen the column.
	label.clip_text = true
	label.custom_minimum_size = Vector2(60, 0)
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(label)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not editing:
		return null
	var preview := Label.new()
	preview.text = label.text
	preview.add_theme_font_size_override("font_size", 20)
	set_drag_preview(preview)
	return {"loop": true}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return (
		editing
		and data is Dictionary
		and data.has("structure")
		and NewRuleSlot.LOOPS.has(data["structure"])
	)


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	structure_dropped.emit(data["structure"])


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		_dragged = false
		return
	if not _dragged:
		tapped.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		_dragged = true
