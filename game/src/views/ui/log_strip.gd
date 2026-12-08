extends Control
class_name LogStrip
## The player's log as a strip under the maze (`ADR-0019`): one cell per effect (a move, a
## bump, a chalk mark, the goal), each with its cause as a badge: a key cap for a key press,
## a circle with the rule's number for a rule (`ADR-0017`). Every Go starts with a "Go" cell,
## which says "nothing happened" when the Go changed nothing (`ADR-0026`). Shape tells them apart, never
## colour alone. The program's view switch decides how cells read: icons in Pictures and
## Symbols, words in Words, code in Code. While the bear walks, one cell is lit at a time.
## Placeholder art drawn in code from the card's shapes (`design/visual-language.md`).

## A cell whose effect has no cause to show, such as a step of the bear's walk.
const NO_CAUSE := -1

const KIND_MOVE := "move"
const KIND_BUMP := "bump"
const KIND_CHALK := "chalk"
const KIND_GOAL := "goal"
const KIND_GO := "go"

## Cell width by view, in pixels: code needs room for `move_right()`.
const CELL_WIDTHS := {
	RuleCard.VIEW_PICTURES: 56.0,
	RuleCard.VIEW_SYMBOLS: 56.0,
	RuleCard.VIEW_WORDS: 72.0,
	"code": 168.0,
}
const GAP := 4.0
const PAD := 6.0

const DIRECTION_WORDS := {
	Vector2i.UP: "up",
	Vector2i.DOWN: "down",
	Vector2i.LEFT: "left",
	Vector2i.RIGHT: "right",
}


## One cell: what happened, which way, and what caused it.
class Entry:
	var kind: String
	var direction := Vector2i.ZERO
	## 0 for a key press, the rule's number from 1, or `NO_CAUSE`.
	var cause: int
	## A Go cell whose Go changed nothing (`ADR-0026`).
	var empty := false

	func _init(entry_kind: String, entry_direction: Vector2i, entry_cause: int):
		kind = entry_kind
		direction = entry_direction
		cause = entry_cause


var _entries: Array[Entry] = []
var _view := RuleCard.VIEW_PICTURES
var _highlight := -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 64)


## A move or a bump. `cause`: 0 for a key press, a rule's number, or `NO_CAUSE`.
func add_move(direction: Vector2i, moved: bool, cause: int) -> void:
	_add(Entry.new(KIND_MOVE if moved else KIND_BUMP, direction, cause))


func add_chalk(rule_number: int) -> void:
	_add(Entry.new(KIND_CHALK, Vector2i.ZERO, rule_number))


func add_goal() -> void:
	_add(Entry.new(KIND_GOAL, Vector2i.ZERO, NO_CAUSE))


## A Go starts (`ADR-0026`).
func add_go() -> void:
	_add(Entry.new(KIND_GO, Vector2i.ZERO, NO_CAUSE))


## The last Go changed nothing: its cell says so.
func mark_last_go_empty() -> void:
	for index in range(_entries.size() - 1, -1, -1):
		if _entries[index].kind == KIND_GO:
			_entries[index].empty = true
			queue_redraw()
			return


func clear() -> void:
	_entries.clear()
	_highlight = -1
	queue_redraw()


func entry_count() -> int:
	return _entries.size()


func set_view(view: String) -> void:
	_view = view
	queue_redraw()


func get_view() -> String:
	return _view


## Lights cell `index` (the bear's current step); -1 for none.
func set_highlight(index: int) -> void:
	_highlight = index
	queue_redraw()


func get_highlight() -> int:
	return _highlight


## How cell `index` reads in `view`; empty in the picture views, which draw instead.
func entry_text(index: int, view: String) -> String:
	var entry := _entries[index]
	if view == "code":
		# The same calls as the program's Code view: the hero is an object (`ADR-0018`).
		match entry.kind:
			KIND_MOVE:
				return "hero.move_%s()" % DIRECTION_WORDS[entry.direction]
			KIND_BUMP:
				return "hero.move_%s()  # bonk" % DIRECTION_WORDS[entry.direction]
			KIND_CHALK:
				return "hero.chalk_here()"
			KIND_GOAL:
				return "hero.goal_reached()"
			KIND_GO:
				return "# Go: nothing happened" if entry.empty else "# Go"
	if view == RuleCard.VIEW_WORDS:
		match entry.kind:
			KIND_MOVE:
				return DIRECTION_WORDS[entry.direction]
			KIND_BUMP:
				return "bonk"
			KIND_CHALK:
				return "chalk"
			KIND_GOAL:
				return "goal"
			KIND_GO:
				return "nothing" if entry.empty else "Go"
	return ""


## The whole strip as one line of text, in code words with each cause: for golden files
## and tests. The lit cell starts with "> ".
func describe() -> String:
	var parts: Array[String] = []
	for index in _entries.size():
		var entry := _entries[index]
		var text := entry_text(index, "code")
		if entry.cause == 0:
			text = "key: " + text
		elif entry.cause > 0:
			text = "rule %d: %s" % [entry.cause, text]
		if index == _highlight:
			text = "> " + text
		parts.append(text)
	return " | ".join(parts)


func _add(entry: Entry) -> void:
	_entries.append(entry)
	queue_redraw()


func _draw() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.2, 0.2, 0.2)
	panel.set_corner_radius_all(6)
	draw_style_box(panel, Rect2(Vector2.ZERO, get_rect().size))
	var width: float = CELL_WIDTHS.get(_view, 56.0)
	var height := get_rect().size.y - 2 * PAD
	var shown := visible_range(int((get_rect().size.x - PAD) / (width + GAP)))
	var x := PAD
	if shown.x > 0:
		_text("+%d" % shown.x, Rect2(x, PAD, width, height), 15, RuleCard.PAPER)
		x += width + GAP
	for index in range(shown.x, shown.x + shown.y):
		_draw_cell(index, Rect2(x, PAD, width, height))
		x += width + GAP


## Which cells show when `slots` cells fit: (first index, count). The newest cells show;
## when earlier ones are hidden, one slot counts them ("+N"). A lit cell stays in view.
func visible_range(slots: int) -> Vector2i:
	slots = maxi(slots, 2)
	var count := _entries.size()
	if count <= slots:
		return Vector2i(0, count)
	var room := slots - 1
	var first := count - room
	if _highlight >= 0 and _highlight < first:
		first = _highlight
	return Vector2i(first, mini(room, count - first))


func _draw_cell(index: int, rect: Rect2) -> void:
	var entry := _entries[index]
	var box := StyleBoxFlat.new()
	box.bg_color = RuleCard.PAPER
	box.set_corner_radius_all(6)
	box.set_border_width_all(4 if index == _highlight else 1)
	box.border_color = RuleCard.INK
	draw_style_box(box, rect)
	var words := entry_text(index, _view)
	var body := Rect2(rect.position + Vector2(4, 4), rect.size - Vector2(8, 8))
	if words != "":
		_text(words, body, 13 if _view == "code" else 16, RuleCard.INK)
	else:
		_draw_icon(entry, body.grow(-6))
	if entry.cause == 0:
		_draw_key_cap(Rect2(rect.end.x - 18, rect.position.y + 2, 16, 16))
	elif entry.cause > 0:
		_draw_rule_badge(entry.cause, Vector2(rect.end.x - 10, rect.position.y + 10))


func _draw_icon(entry: Entry, rect: Rect2) -> void:
	var centre := rect.get_center()
	var half := minf(rect.size.x, rect.size.y) * 0.45
	match entry.kind:
		KIND_MOVE, KIND_BUMP:
			var direction := Vector2(entry.direction)
			var tip := centre + direction * half
			_arrow(centre - direction * half, tip, RuleCard.ARROW, 4.0)
			if entry.kind == KIND_BUMP:
				var across := Vector2(-direction.y, direction.x) * half * 0.7
				draw_line(tip + across, tip - across, RuleCard.INK, 4.0)
		KIND_CHALK:
			var corner := Vector2(half, half) * 0.8
			draw_line(centre - corner, centre + corner, RuleCard.CHALK, 4.0)
			draw_line(
				centre + Vector2(corner.x, -corner.y),
				centre + Vector2(-corner.x, corner.y),
				RuleCard.CHALK,
				4.0
			)
		KIND_GO:
			# A play triangle; outlined with a dash beside it when the Go changed nothing.
			var points := PackedVector2Array(
				[
					centre + Vector2(-half * 0.6, -half * 0.8),
					centre + Vector2(half * 0.7, 0),
					centre + Vector2(-half * 0.6, half * 0.8),
				]
			)
			if entry.empty:
				points.append(points[0])
				draw_polyline(points, RuleCard.INK, 2.5)
				draw_line(
					centre + Vector2(half * 0.85, half * 0.8),
					centre + Vector2(half * 1.35, half * 0.8),
					RuleCard.INK,
					3.0
				)
			else:
				draw_colored_polygon(points, RuleCard.INK)
		KIND_GOAL:
			var foot := centre + Vector2(-half * 0.5, half)
			var top := centre + Vector2(-half * 0.5, -half)
			draw_line(foot, top, RuleCard.INK, 3.0)
			draw_colored_polygon(
				PackedVector2Array(
					[top, top + Vector2(half * 1.2, half * 0.4), top + Vector2(0, half * 0.8)]
				),
				RuleCard.INK
			)


## A key press: a key cap, a square with a thicker bottom edge.
func _draw_key_cap(rect: Rect2) -> void:
	var cap := StyleBoxFlat.new()
	cap.bg_color = RuleCard.PAPER
	cap.set_corner_radius_all(3)
	cap.set_border_width_all(2)
	cap.border_width_bottom = 4
	cap.border_color = RuleCard.INK
	draw_style_box(cap, rect)


## A rule: a circle with the rule's number.
func _draw_rule_badge(number: int, centre: Vector2) -> void:
	draw_circle(centre, 9.0, RuleCard.PAPER)
	draw_arc(centre, 9.0, 0.0, TAU, 24, RuleCard.INK, 2.0)
	_text(str(number), Rect2(centre - Vector2(9, 9), Vector2(18, 18)), 13, RuleCard.INK)


func _arrow(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from, to, color, width)
	var back := (from - to).normalized() * maxf(width * 2.5, 6.0)
	draw_line(to, to + back.rotated(0.5), color, width)
	draw_line(to, to + back.rotated(-0.5), color, width)


func _text(text: String, rect: Rect2, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin := Vector2(
		rect.position.x + maxf((rect.size.x - width) * 0.5, 2.0),
		rect.get_center().y + font_size * 0.35
	)
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x, font_size, color)
