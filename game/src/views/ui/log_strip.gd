extends Control
class_name LogStrip
## The player's log as a strip under the maze (`ADR-0019`): one cell per effect (a move, a
## bump, a chalk mark, the goal), each with its cause as a badge: a key cap for a key press,
## a circle with the rule's number for a rule (`ADR-0017`). Every Go starts with a "Go" cell,
## which says "nothing happened" when the Go changed nothing (`ADR-0026`). Shape tells them apart, never
## colour alone. The program's view switch decides how cells read: icons in Pictures and
## Symbols, words in Words, code in Code. While the bear walks, one cell is lit at a time.
## Placeholder art drawn in code from the card's shapes (`design/visual-language.md`).
##
## The strip scrolls (`ADR-0027`): "◀ N more" and "N more ▶" buttons, the mouse wheel or a
## drag. While she plays it follows the newest cells; after she scrolls back it stays put
## until she returns to the end or a new cell arrives; while the bear walks, the lit step
## stays in view. Tapping a cell opens a `LogDetailCard` above the strip.

## Emitted when a tap opens a cell's details, for telemetry: the cell's kind and its
## cause, both from fixed lists.
signal cell_opened(kind: String, cause: String)

## A cell whose effect has no cause to show, such as a step of the bear's walk.
const NO_CAUSE := -1

const KIND_MOVE := "move"
const KIND_BUMP := "bump"
const KIND_CHALK := "chalk"
const KIND_GOAL := "goal"
const KIND_GO := "go"
## A rule's quarter turn (block 4.25).
const KIND_TURN_LEFT := "turn_left"
const KIND_TURN_RIGHT := "turn_right"
const KINDS: Array[String] = [
	KIND_MOVE, KIND_BUMP, KIND_CHALK, KIND_GOAL, KIND_GO, KIND_TURN_LEFT, KIND_TURN_RIGHT
]

## What caused a cell, as the details card names it.
const CAUSE_KEY := "key"
const CAUSE_RULE := "rule"
const CAUSE_NONE := "none"
const CAUSES: Array[String] = [CAUSE_KEY, CAUSE_RULE, CAUSE_NONE]

## A press that travels this far, in pixels, before release is a drag, not a tap.
const DRAG_THRESHOLD := 8.0
## The space between the strip and the details card above it, in pixels.
const DETAIL_GAP := 8.0

## What the details card says each kind of cell did. `%s` is the direction in words.
const SENTENCES := {
	KIND_MOVE: "Moved %s",
	KIND_BUMP: "Bumped into a wall going %s",
	KIND_CHALK: "Chalked this tile",
	KIND_GOAL: "Reached the goal",
	KIND_GO: "Go",
	KIND_TURN_LEFT: "Turned left",
	KIND_TURN_RIGHT: "Turned right",
}
const EMPTY_GO_SENTENCE := "Go: nothing happened"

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
	## The rule that caused it, copied when it fired; null when no rule did.
	var rule: Rule = null
	## The rule fired as part of an "otherwise" chain (`ADR-0025`).
	var chained := false

	func _init(entry_kind: String, entry_direction: Vector2i, entry_cause: int):
		kind = entry_kind
		direction = entry_direction
		cause = entry_cause

	## The cause in the details card's terms.
	func cause_kind() -> String:
		if cause == 0:
			return CAUSE_KEY
		if cause > 0:
			return CAUSE_RULE
		return CAUSE_NONE


var _entries: Array[Entry] = []
var _view := RuleCard.VIEW_PICTURES
var _highlight := -1
## The first cell shown after she scrolled back; -1 while the strip follows the newest.
var _first := -1
## The cell whose details are open; -1 for none.
var _open := -1
## A left press in progress: where it started, how far it travelled, and whether it
## became a drag.
var _pressing := false
var _travel := 0.0
var _drag_carry := 0.0
var _dragging := false
var _detail: LogDetailCard


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, 64)
	_detail = LogDetailCard.new()
	_detail.tapped.connect(close_details)
	add_child(_detail)


## A move or a bump.
##
## Args:
##     direction: Which way the hero tried to go.
##     moved: False for a bump.
##     cause: 0 for a key press, the rule's number from 1, or `NO_CAUSE`.
##     rule: The rule that fired, when a rule did; copied, so later edits leave it alone.
##     chained: The rule fired as part of an "otherwise" chain.
func add_move(
	direction: Vector2i, moved: bool, cause: int, rule: Rule = null, chained := false
) -> void:
	_add(_entry(KIND_MOVE if moved else KIND_BUMP, direction, cause, rule, chained))


func add_chalk(rule_number: int, rule: Rule = null, chained := false) -> void:
	_add(_entry(KIND_CHALK, Vector2i.ZERO, rule_number, rule, chained))


func _entry(kind: String, direction: Vector2i, cause: int, rule: Rule, chained: bool) -> Entry:
	var entry := Entry.new(kind, direction, cause)
	if rule != null:
		entry.rule = rule.duplicate_rule()
		entry.chained = chained
	return entry


## A rule turned the hero: `side` is "left" or "right" (block 4.25).
func add_turn(side: String, rule_number: int, rule: Rule = null, chained := false) -> void:
	var kind := KIND_TURN_LEFT if side == "left" else KIND_TURN_RIGHT
	_add(_entry(kind, Vector2i.ZERO, rule_number, rule, chained))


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
			if index == _open:
				_detail.show_details(details(index), _view)
			queue_redraw()
			return


func clear() -> void:
	_entries.clear()
	_highlight = -1
	_first = -1
	close_details()
	queue_redraw()


func entry_count() -> int:
	return _entries.size()


func set_view(view: String) -> void:
	_view = view
	if _open >= 0:
		_detail.show_details(details(_open), _view)
	queue_redraw()


func get_view() -> String:
	return _view


## Lights cell `index` (the bear's current step); -1 for none.
func set_highlight(index: int) -> void:
	_highlight = index
	_follow_open_cell()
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
			KIND_TURN_LEFT:
				return "hero.turn_left()"
			KIND_TURN_RIGHT:
				return "hero.turn_right()"
			KIND_GOAL:
				return "# goal reached"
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
			KIND_TURN_LEFT:
				return "turn left"
			KIND_TURN_RIGHT:
				return "turn right"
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


## What cell `index` was, for the details card (`ADR-0027`).
##
## Returns:
##     `sentence` and `code`, what happened in words and as code; `cause`, one of
##     `CAUSES`; `rule_number`, 0 unless a rule caused it; `rule`, a copy of the rule as it
##     was when it fired, or null; `chained`, whether it fired in an "otherwise" chain.
func details(index: int) -> Dictionary:
	var entry := _entries[index]
	var sentence: String = SENTENCES[entry.kind]
	if entry.kind == KIND_GO and entry.empty:
		sentence = EMPTY_GO_SENTENCE
	elif sentence.contains("%s"):
		sentence = sentence % DIRECTION_WORDS[entry.direction]
	return {
		"sentence": sentence,
		"code": entry_text(index, "code"),
		"cause": entry.cause_kind(),
		"rule_number": maxi(entry.cause, 0) if entry.cause_kind() == CAUSE_RULE else 0,
		"rule": entry.rule.duplicate_rule() if entry.rule != null else null,
		"chained": entry.chained,
	}


## Opens the details card for cell `index`, above that cell.
func open_details(index: int) -> void:
	_open = index
	_detail.show_details(details(index), _view)
	_follow_open_cell()
	queue_redraw()


## Keeps the details card over its cell after the strip moves (push review, 2026-12-08): it
## follows the cell, and closes when the cell leaves the strip's view.
func _follow_open_cell() -> void:
	if _open < 0:
		return
	var shown := layout()
	if _open < shown["first"] or _open >= shown["first"] + shown["count"]:
		close_details()
		return
	var slot: int = _open - shown["first"] + (1 if shown["before"] > 0 else 0)
	var x := clampf(PAD + slot * (cell_width() + GAP), 0.0, maxf(size.x - _detail.size.x, 0.0))
	_detail.position = Vector2(x, -_detail.size.y - DETAIL_GAP)


func close_details() -> void:
	_open = -1
	_detail.visible = false
	queue_redraw()


func get_open_index() -> int:
	return _open


func get_detail_card() -> LogDetailCard:
	return _detail


func cell_width() -> float:
	return CELL_WIDTHS.get(_view, 56.0)


## How many slots fit across the strip, each a cell or a "more" button.
func slot_count() -> int:
	return int((size.x - PAD) / (cell_width() + GAP))


func is_following() -> bool:
	return _first < 0


## Which cells show now: `first` and `count`, and how many are hidden `before` and
## `after`. Each hidden side takes one slot for its "more" button.
func layout() -> Dictionary:
	return _fit(slot_count())


## Which cells show when `slots` fit: (first index, count). Kept for the bear's tests.
func visible_range(slots: int) -> Vector2i:
	var shown := _fit(slots)
	return Vector2i(shown["first"], shown["count"])


func _fit(slots: int) -> Dictionary:
	slots = maxi(slots, 3)
	var shown := _fit_from(_first, slots)
	var last: int = shown["first"] + shown["count"] - 1
	if _highlight >= 0 and (_highlight < shown["first"] or _highlight > last):
		shown = _fit_from(_highlight, slots)
	return shown


## The cells shown when the strip starts at `want` (-1: follow the newest).
func _fit_from(want: int, slots: int) -> Dictionary:
	var count := _entries.size()
	if count <= slots:
		return {"first": 0, "count": count, "before": 0, "after": 0}
	var at_end := count - (slots - 1)
	var first := at_end if want < 0 else clampi(want, 0, at_end)
	var room := slots - (1 if first > 0 else 0)
	if first + room >= count:
		first = at_end
		return {"first": first, "count": count - first, "before": first, "after": 0}
	room -= 1
	return {"first": first, "count": room, "before": first, "after": count - first - room}


## Moves the shown cells by `cells`: negative brings older ones in. Reaching the end
## follows the newest again.
func scroll_by(cells: int) -> void:
	var shown := _fit_from(maxi(int(layout()["first"]) + cells, 0), maxi(slot_count(), 3))
	_first = -1 if shown["after"] == 0 else int(shown["first"])
	_follow_open_cell()
	queue_redraw()


## What sits at `x` across the strip: `kind` is "before", "after", "cell" or "none";
## `index` is the cell's index, else -1.
func item_at(x: float) -> Dictionary:
	var slot := floori((x - PAD) / (cell_width() + GAP))
	var items := _slot_items()
	if x < PAD or slot >= items.size():
		return {"kind": "none", "index": -1}
	return items[slot]


func _slot_items() -> Array[Dictionary]:
	var shown := layout()
	var items: Array[Dictionary] = []
	if shown["before"] > 0:
		items.append({"kind": "before", "index": -1})
	for index in range(shown["first"], shown["first"] + shown["count"]):
		items.append({"kind": "cell", "index": index})
	if shown["after"] > 0:
		items.append({"kind": "after", "index": -1})
	return items


## Taps open and close cells and page with the "more" buttons; a drag or the wheel
## scrolls. A press that travels past `DRAG_THRESHOLD` is a drag and opens nothing.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_on_button(event)
	elif event is InputEventMouseMotion and _pressing:
		_on_drag(event)


func _on_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		scroll_by(-1)
		accept_event()
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		scroll_by(1)
		accept_event()
	elif event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.pressed:
			_pressing = true
			_dragging = false
			_travel = 0.0
			_drag_carry = 0.0
			return
		_pressing = false
		if not _dragging:
			_tap(event.position.x)


func _on_drag(event: InputEventMouseMotion) -> void:
	accept_event()
	_travel += absf(event.relative.x)
	if not _dragging and _travel < DRAG_THRESHOLD:
		return
	_dragging = true
	# Dragging right pulls older cells in from the left, like sliding a paper strip.
	_drag_carry += event.relative.x
	var step := cell_width() + GAP
	var cells := int(_drag_carry / step)
	if cells != 0:
		_drag_carry -= cells * step
		scroll_by(-cells)


func _tap(x: float) -> void:
	var item := item_at(x)
	var page := maxi(slot_count() - 2, 1)
	match item["kind"]:
		"before":
			scroll_by(-page)
		"after":
			scroll_by(page)
		"cell":
			if item["index"] == _open:
				close_details()
			else:
				open_details(item["index"])
				var entry := _entries[item["index"]]
				cell_opened.emit(entry.kind, entry.cause_kind())


func _add(entry: Entry) -> void:
	_entries.append(entry)
	_first = -1
	_follow_open_cell()
	queue_redraw()


func _draw() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.2, 0.2, 0.2)
	panel.set_corner_radius_all(6)
	draw_style_box(panel, Rect2(Vector2.ZERO, get_rect().size))
	var width := cell_width()
	var height := get_rect().size.y - 2 * PAD
	var shown := layout()
	var x := PAD
	for item in _slot_items():
		var rect := Rect2(x, PAD, width, height)
		match item["kind"]:
			"before":
				_draw_more_button(shown["before"], rect, true)
			"after":
				_draw_more_button(shown["after"], rect, false)
			"cell":
				_draw_cell(item["index"], rect)
		x += width + GAP


## A "more" button: an outlined box with a triangle pointing to the hidden cells and how
## many there are, so it never reads as a log cell. The triangle is drawn, not a glyph,
## since the fallback font may lack one.
func _draw_more_button(hidden: int, rect: Rect2, points_left: bool) -> void:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.set_corner_radius_all(6)
	box.set_border_width_all(2)
	box.border_color = RuleCard.PAPER
	draw_style_box(box, rect)
	var centre := rect.get_center() - Vector2(0, rect.size.y * 0.15)
	var reach := (-1.0 if points_left else 1.0) * 9.0
	draw_colored_polygon(
		PackedVector2Array(
			[
				centre + Vector2(reach, 0),
				centre + Vector2(-reach, -8),
				centre + Vector2(-reach, 8),
			]
		),
		RuleCard.PAPER
	)
	var label_rect := Rect2(
		rect.position + Vector2(0, rect.size.y * 0.5), rect.size * Vector2(1, 0.5)
	)
	_text("%d more" % hidden, label_rect, 12, RuleCard.PAPER)


func _draw_cell(index: int, rect: Rect2) -> void:
	var entry := _entries[index]
	var box := StyleBoxFlat.new()
	box.bg_color = RuleCard.PAPER
	box.set_corner_radius_all(6)
	# The bear's lit step has the heaviest frame; the cell whose details are open, a
	# middle one.
	var border := 1
	if index == _highlight:
		border = 4
	elif index == _open:
		border = 3
	box.set_border_width_all(border)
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
		KIND_TURN_LEFT, KIND_TURN_RIGHT:
			# A quarter arc ending in an arrowhead, curving to that side.
			var side := -1.0 if entry.kind == KIND_TURN_LEFT else 1.0
			var path := PackedVector2Array()
			for i in 9:
				var angle := PI * 0.5 * i / 8.0
				path.append(
					(
						centre
						+ Vector2(
							side * (half * 0.6 - cos(angle) * half * 0.6),
							half * 0.6 - sin(angle) * half * 1.2
						)
					)
				)
			draw_polyline(path, RuleCard.ARROW, 4.0)
			_arrow(
				path[-1] - Vector2(side * half * 0.3, 0),
				path[-1] + Vector2(side * half * 0.2, 0),
				RuleCard.ARROW,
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


func _draw_key_cap(rect: Rect2) -> void:
	draw_key_cap_on(self, rect)


## A key press: a key cap, a square with a thicker bottom edge. Static, so the details
## card draws the same cap.
static func draw_key_cap_on(canvas: CanvasItem, rect: Rect2) -> void:
	var cap := StyleBoxFlat.new()
	cap.bg_color = RuleCard.PAPER
	cap.set_corner_radius_all(3)
	cap.set_border_width_all(2)
	cap.border_width_bottom = 4
	cap.border_color = RuleCard.INK
	canvas.draw_style_box(cap, rect)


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
