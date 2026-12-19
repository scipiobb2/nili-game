extends Control
class_name RuleBin
## The bin at the bottom of the rules (`ADR-0041`). It shows only while a rule or the loop's
## head is dragged; dropped here, that rule or loop is taken away. Cards from the drawer
## are not taken: dropped anywhere they cannot go, they go back to the drawer.

signal rule_dropped(index: int)
signal loop_dropped

const WORD := "bin"
const HEIGHT := 56.0


func _init() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


## Whether a drag carrying `data` may be dropped here.
func accepts(data: Variant) -> bool:
	return data is Dictionary and (data.has("rule_index") or data.has("loop"))


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return accepts(data)


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data.has("rule_index"):
		rule_dropped.emit(data["rule_index"])
	else:
		loop_dropped.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN and is_inside_tree():
		visible = accepts(get_viewport().gui_get_drag_data())
	elif what == NOTIFICATION_DRAG_END:
		visible = false


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size).grow(-2)
	var box := StyleBoxFlat.new()
	box.bg_color = RuleCard.PAPER
	box.set_corner_radius_all(10)
	box.set_border_width_all(3)
	box.border_color = RuleCard.INK
	draw_style_box(box, rect)
	var c := Vector2(size.x * 0.5 - 30, size.y * 0.5)
	var r := 14.0
	var ink := RuleCard.INK
	draw_rect(Rect2(c + Vector2(-r * 0.7, -r * 0.5), Vector2(r * 1.4, r * 1.5)), ink, false, 3.0)
	draw_line(c + Vector2(-r, -r * 0.7), c + Vector2(r, -r * 0.7), ink, 3.0)
	draw_line(c + Vector2(-r * 0.3, -r), c + Vector2(r * 0.3, -r), ink, 3.0)
	draw_string(
		ThemeDB.fallback_font, c + Vector2(r + 10, 7), WORD, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink
	)
