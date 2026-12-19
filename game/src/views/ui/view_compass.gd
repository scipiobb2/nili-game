extends Control
class_name ViewCompass
## Shows where each arrow key moves the hero on screen when the maze is seen at an angle
## (`ADR-0039`): the keys move along the grid, so in the Diamond view "Up" goes up and to
## the right. Each arrow is named, so the compass reads without colour.

const KEYS := {
	Vector2i.UP: "Up",
	Vector2i.RIGHT: "Right",
	Vector2i.DOWN: "Down",
	Vector2i.LEFT: "Left",
}
const ARROW_LENGTH := 22.0
const HEAD := 6.0
const FONT_SIZE := 12
const INK := Color(0.92, 0.92, 0.95)
const SIZE := Vector2(120, 92)

var _view: ViewAngle


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_view(view: ViewAngle) -> void:
	_view = view
	queue_redraw()


## The screen direction the compass draws for an arrow key's grid step.
func arrow_direction(step: Vector2i) -> Vector2:
	return _view.screen_direction(step) if _view != null else Vector2(step)


func _draw() -> void:
	var centre := size * 0.5
	var font := ThemeDB.fallback_font
	for step: Vector2i in KEYS:
		var direction := arrow_direction(step)
		var tip := centre + direction * ARROW_LENGTH
		draw_line(centre, tip, INK, 2.0)
		var side := direction.orthogonal() * HEAD * 0.6
		draw_colored_polygon(
			PackedVector2Array([tip + direction * HEAD, tip + side, tip - side]), INK
		)
		var label: String = KEYS[step]
		var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var at := tip + direction * (HEAD + 9.0) + Vector2(-width * 0.5, FONT_SIZE * 0.35)
		draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)
