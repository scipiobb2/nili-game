extends Control
class_name NewBadge
## The "new" mark on a card box tab and on a card (`ADR-0041`, section 5): a star outline and
## the word, on paper with an ink border, in the top-right corner of what it marks. It never
## takes a click.

const WORD := "new"
const SIZE := Vector2(52, 20)
const FONT_SIZE := 13


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = SIZE
	size = SIZE


func _notification(what: int) -> void:
	if what == NOTIFICATION_PARENTED or what == NOTIFICATION_RESIZED:
		_place.call_deferred()


## In the top-right corner of the parent.
func _place() -> void:
	var parent := get_parent_control()
	if parent != null:
		position = Vector2(parent.size.x - SIZE.x - 2, 2)


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = RuleCard.PAPER
	box.set_corner_radius_all(6)
	box.set_border_width_all(2)
	box.border_color = RuleCard.INK
	draw_style_box(box, Rect2(Vector2.ZERO, SIZE))
	var centre := Vector2(11, SIZE.y * 0.5)
	var points := PackedVector2Array()
	for i in 11:
		var radius := 7.0 if i % 2 == 0 else 3.0
		var angle := -PI * 0.5 + i * PI / 5.0
		points.append(centre + Vector2(cos(angle), sin(angle)) * radius)
	draw_polyline(points, RuleCard.INK, 1.5)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(20, SIZE.y * 0.5 + FONT_SIZE * 0.35),
		WORD,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		FONT_SIZE,
		RuleCard.INK
	)
