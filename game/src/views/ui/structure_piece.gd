extends Control
class_name StructurePiece
## A card of the Repeat & join drawer (`ADR-0041`): a loop (Repeat ×N, Repeat until stuck)
## drawn as a C-shaped bracket, or "otherwise" drawn as the tag a chained card carries. She
## drags it onto the program, or taps it and then a rule.

signal tapped

## Which structure: `CardCatalogue.STRUCTURE_REPEAT`, `STRUCTURE_UNTIL_STUCK` or
## `STRUCTURE_OTHERWISE`.
var key: String
var view := RuleCard.VIEW_PICTURES
var _is_pointed := false
var _dragged := false
var _catalogue := CardCatalogue.new()


func _init(structure_key: String = CardCatalogue.STRUCTURE_REPEAT) -> void:
	assert(
		_catalogue.card(structure_key).role == Card.ROLE_STRUCTURE,
		"%s is not a Repeat & join card" % structure_key
	)
	key = structure_key
	custom_minimum_size = Vector2(96, 76)
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_view(new_view: String) -> void:
	view = new_view
	queue_redraw()


func set_pointed(pointed: bool) -> void:
	_is_pointed = pointed
	queue_redraw()


## What a drop target receives.
func drag_data() -> Dictionary:
	return {"structure": key}


func _get_drag_data(_at_position: Vector2) -> Variant:
	if is_inside_tree():
		var preview := StructurePiece.new(key)
		preview.set_view(view)
		preview.size = custom_minimum_size
		set_drag_preview(preview)
	return drag_data()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		_dragged = false
		accept_event()
		return
	if not _dragged:
		accept_event()
		tapped.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		_dragged = true


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var box := StyleBoxFlat.new()
	box.bg_color = RuleCard.PAPER
	box.set_corner_radius_all(8)
	box.set_border_width_all(2)
	box.border_color = RuleCard.INK
	draw_style_box(box, rect)
	var ink := RuleCard.INK
	if key == CardCatalogue.STRUCTURE_OTHERWISE:
		var tag := Rect2(rect.position + Vector2(8, size.y * 0.5 - 12), Vector2(size.x - 16, 24))
		var tag_box := StyleBoxFlat.new()
		tag_box.bg_color = RuleCard.PAPER
		tag_box.set_corner_radius_all(4)
		tag_box.set_border_width_all(2)
		tag_box.border_color = ink
		draw_style_box(tag_box, tag)
		_text("elif" if view == RuleCard.VIEW_CODE else _catalogue.words(key), tag, 14)
		# A joint to the card above: two short lines up from the tag.
		for dx in [0.3, 0.7]:
			draw_line(Vector2(size.x * dx, tag.position.y), Vector2(size.x * dx, 6), ink, 2.0)
	else:
		# The C-shaped bracket: a head, a bar down the left, a foot.
		var head := Rect2(Vector2(10, 8), Vector2(size.x - 20, 22))
		draw_rect(head, ink, false, 2.0)
		draw_line(Vector2(10, 30), Vector2(10, size.y - 10), ink, 4.0)
		draw_line(Vector2(10, size.y - 10), Vector2(size.x * 0.6, size.y - 10), ink, 4.0)
		_loop_arrow(Vector2(size.x * 0.55, size.y * 0.62), 12.0, ink)
		var label := "×N" if key == CardCatalogue.STRUCTURE_REPEAT else "stuck?"
		if view == RuleCard.VIEW_WORDS:
			label = _catalogue.words(key)
		elif view == RuleCard.VIEW_CODE:
			label = "for" if key == CardCatalogue.STRUCTURE_REPEAT else "while"
		_text(label, head, 14)
	if _is_pointed:
		var frame := StyleBoxFlat.new()
		frame.draw_center = false
		frame.set_corner_radius_all(10)
		frame.set_border_width_all(4)
		frame.border_color = ink
		draw_style_box(frame, rect.grow(-1))


## A circle of arrow: the loop's sign, the same on the card and the bracket's head.
func _loop_arrow(centre: Vector2, radius: float, color: Color) -> void:
	draw_arc(centre, radius, -PI * 0.2, PI * 1.5, 16, color, 3.0)
	var tip := centre + Vector2(cos(-PI * 0.2), sin(-PI * 0.2)) * radius
	draw_line(tip, tip + Vector2(-7, -3), color, 3.0)
	draw_line(tip, tip + Vector2(1, 7), color, 3.0)


func _text(text: String, rect: Rect2, font_size: int) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(
		font,
		Vector2(
			rect.position.x + maxf((rect.size.x - width) * 0.5, 2.0),
			rect.get_center().y + font_size * 0.35
		),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		rect.size.x,
		font_size,
		RuleCard.INK
	)
