extends Button
class_name IconButton
## A button drawn as an icon, with its word under it when the view shows words (`ADR-0041`):
## move up, move down, unjoin, the bin, undo. Placeholder art from the cards' set of shapes;
## at least 44 by 44 (`design/rule-editor.md`, U4).

const ICON_UP := "up"
const ICON_DOWN := "down"
const ICON_UNJOIN := "unjoin"
const ICON_BIN := "bin"
const ICON_UNDO := "undo"
const ICON_PLUS := "plus"
const ICON_MINUS := "minus"
const ICONS: Array[String] = [
	ICON_UP, ICON_DOWN, ICON_UNJOIN, ICON_BIN, ICON_UNDO, ICON_PLUS, ICON_MINUS
]
## Each icon's word, shown under it in the Words view and read by tests.
const WORDS := {
	ICON_UP: "up",
	ICON_DOWN: "down",
	ICON_UNJOIN: "unjoin",
	ICON_BIN: "bin",
	ICON_UNDO: "undo",
	ICON_PLUS: "more",
	ICON_MINUS: "fewer",
}
## The smallest side of a target (WCAG 2.5.5).
const MIN_SIDE := 44.0
const WORD_FONT_SIZE := 12

var icon_key: String
var _with_word := false


func _init(key: String = ICON_UP) -> void:
	assert(ICONS.has(key), "Unknown icon %s" % key)
	icon_key = key
	focus_mode = Control.FOCUS_NONE
	tooltip_text = WORDS[key]
	custom_minimum_size = Vector2(MIN_SIDE, MIN_SIDE)


## Shows the icon's word under it (the Words view), or the icon alone.
func set_word_shown(shown: bool) -> void:
	_with_word = shown
	custom_minimum_size = Vector2(
		MIN_SIDE + (12.0 if shown else 0.0), MIN_SIDE + (14.0 if shown else 0.0)
	)
	queue_redraw()


func get_word() -> String:
	return WORDS[icon_key]


func _draw() -> void:
	# Light on the theme's dark buttons (U5: controls at 3:1 contrast); dimmed when disabled.
	var ink := RuleCard.PAPER if not disabled else Color(RuleCard.PAPER, 0.3)
	var top := Rect2(Vector2.ZERO, Vector2(size.x, size.y - (14.0 if _with_word else 0.0)))
	var c := top.get_center()
	var r := minf(top.size.x, top.size.y) * 0.28
	match icon_key:
		ICON_UP:
			_arrow(c + Vector2(0, r), c - Vector2(0, r), ink)
		ICON_DOWN:
			_arrow(c - Vector2(0, r), c + Vector2(0, r), ink)
		ICON_PLUS:
			draw_line(c - Vector2(r, 0), c + Vector2(r, 0), ink, 4.0)
			draw_line(c - Vector2(0, r), c + Vector2(0, r), ink, 4.0)
		ICON_MINUS:
			draw_line(c - Vector2(r, 0), c + Vector2(r, 0), ink, 4.0)
		ICON_BIN:
			var body := Rect2(c + Vector2(-r * 0.7, -r * 0.5), Vector2(r * 1.4, r * 1.5))
			draw_rect(body, ink, false, 3.0)
			draw_line(c + Vector2(-r, -r * 0.7), c + Vector2(r, -r * 0.7), ink, 3.0)
			draw_line(c + Vector2(-r * 0.3, -r), c + Vector2(r * 0.3, -r), ink, 3.0)
			for dx in [-0.3, 0.3]:
				draw_line(c + Vector2(r * dx, -r * 0.2), c + Vector2(r * dx, r * 0.8), ink, 2.0)
		ICON_UNDO:
			draw_arc(c, r, -PI * 0.9, PI * 0.6, 16, ink, 3.0)
			var tip := c + Vector2(cos(-PI * 0.9), sin(-PI * 0.9)) * r
			draw_line(tip, tip + Vector2(0, -r * 0.6), ink, 3.0)
			draw_line(tip, tip + Vector2(r * 0.6, 0), ink, 3.0)
		ICON_UNJOIN:
			# Two links pulled apart: a broken chain.
			draw_arc(c - Vector2(r * 0.7, 0), r * 0.5, PI * 0.35, PI * 1.65, 12, ink, 3.0)
			draw_arc(c + Vector2(r * 0.7, 0), r * 0.5, -PI * 0.65, PI * 0.65, 12, ink, 3.0)
			draw_line(c + Vector2(-r * 0.1, -r), c + Vector2(r * 0.1, -r * 0.5), ink, 2.0)
			draw_line(c + Vector2(-r * 0.1, r * 0.5), c + Vector2(r * 0.1, r), ink, 2.0)
	if _with_word:
		var font := ThemeDB.fallback_font
		var word: String = WORDS[icon_key]
		var width := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, WORD_FONT_SIZE).x
		draw_string(
			font,
			Vector2((size.x - width) * 0.5, size.y - 4),
			word,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			WORD_FONT_SIZE,
			ink
		)


func _arrow(from: Vector2, to: Vector2, color: Color) -> void:
	draw_line(from, to, color, 4.0)
	var back := (from - to).normalized() * 9.0
	draw_line(to, to + back.rotated(0.6), color, 4.0)
	draw_line(to, to + back.rotated(-0.6), color, 4.0)
