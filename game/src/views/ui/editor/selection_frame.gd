extends Control
class_name SelectionFrame
## The heavy frame of the one selected thing on the editor screen (`design/rule-editor.md`,
## One selection at a time): a 4-pixel border with a filled tab in its top-left corner.
## Nothing else on the screen has it, so the selection reads in greyscale (U5, U19). It
## covers its parent, or the part of it set by `set_area`, and never takes a click.

const BORDER := 4.0
const TAB := 14.0
const INK := Color(0.16, 0.16, 0.22)

## The part of the parent to frame; an empty rect frames the whole parent.
var _area := Rect2()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Frames only `area` of the parent, such as one half of a rule card.
func set_area(area: Rect2) -> void:
	_area = area
	queue_redraw()


func _draw() -> void:
	var rect := _area if _area.has_area() else Rect2(Vector2.ZERO, size)
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.set_corner_radius_all(10)
	frame.set_border_width_all(int(BORDER))
	frame.border_color = INK
	draw_style_box(frame, rect.grow(-1))
	draw_rect(Rect2(rect.position, Vector2(TAB, TAB)), INK)
