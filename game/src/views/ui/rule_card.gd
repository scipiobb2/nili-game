extends Control
class_name RuleCard
## One rule drawn as a card (`ADR-0012`): a WHEN half (rounded box) and a DO half (arrow
## shape), told apart by shape, not colour alone. Faces: a picture of the situation with
## the condition's symbol in the corner, the symbol alone, or words. Clicking flips the
## card to its back: words and the Simulated Python line. Placeholder art drawn in code
## from one set of shapes (`design/visual-language.md`, The method). A card can also draw
## only one half: the pieces of the edit tray (`RulePiece`, `ADR-0023`).

signal flipped
## A click that was not the start of a drag, on a card that does not flip (`ADR-0023`).
signal tapped

const HALF_BOTH := "both"
const HALF_WHEN := "when"
const HALF_DO := "do"

const VIEW_PICTURES := "pictures"
const VIEW_SYMBOLS := "symbols"
const VIEW_WORDS := "words"
## The whole program as text; a piece in the drawer shows its code line (`ADR-0041`).
const VIEW_CODE := "code"

## What the last Go said about this rule (`ADR-0015`): not reached, held, or did not hold.
## Shown as a tick or cross with a word, never by colour alone.
const CHECK_NONE := "none"
const CHECK_YES := "yes"
const CHECK_NO := "no"
## Not checked: an earlier rule in its "otherwise" chain held (`ADR-0025`). A dash and the
## word.
const CHECK_SKIPPED := "skipped"
## Said no in its turn, but would say yes where the hero stands now: checked too early
## (`ADR-0035`). A hollow tick and the words.
const CHECK_MISSED := "too late"
## An unfinished rule during a Go: skipped, with these words (`ADR-0041`).
const CHECK_UNFINISHED := "not finished"
## What an empty half shows.
const UNFINISHED_MARK := "?"

## The situation each condition stands for, as a 3x3 picture with the hero in the middle,
## facing up. "#" wall, "." open, "^" "<" ">" a way on (an arrow that way), "b" the way back
## (dashed), "x" chalk, "c" a breadcrumb, "K" the hero on a breadcrumb, "G" the exit (a flag), "F" the hero with its
## nose up: it faces up (block 4.25).
const PICTURES := {
	Rule.CONDITION_ONE_WAY_ON: ["#^#", "#H#", "#b#"],
	Rule.CONDITION_DEAD_END: ["###", "#H#", "#b#"],
	Rule.CONDITION_LEADS_NOWHERE: ["#x#", "xHx", "#b#"],
	Rule.CONDITION_AT_CROSSROADS: ["#^#", "<H>", "#b#"],
	Rule.CONDITION_BEEN_HERE: ["#c#", "cKc", "#c#"],
	Rule.CONDITION_EXIT_NEXT_TO_ME: ["#.#", ".HG", "#b#"],
	Rule.CONDITION_WALL_AHEAD: [".#.", ".F.", "..."],
	Rule.CONDITION_WALL_LEFT: ["...", "#F.", "..."],
	Rule.CONDITION_WALL_RIGHT: ["...", ".F#", "..."],
	# The exit two steps off, round a corner: known, not next to me (block 4.33).
	Rule.CONDITION_EXIT_KNOWN: ["G..", "#H#", "#b#"],
}
## The way each facing card's symbol points: ahead is up, as in the pictures.
const FACING_SYMBOL_WAYS := {
	Rule.CONDITION_WALL_AHEAD: Vector2.UP,
	Rule.CONDITION_WALL_LEFT: Vector2.LEFT,
	Rule.CONDITION_WALL_RIGHT: Vector2.RIGHT,
}
## The arrow each way-on mark draws, from the tile's centre.
const PICTURE_ARROWS := {"^": Vector2.UP, "<": Vector2.LEFT, ">": Vector2.RIGHT}

const PAPER := Color(0.95, 0.93, 0.87)
const INK := Color(0.16, 0.16, 0.22)
const WALL := Color(0.16, 0.16, 0.22)
const FLOOR := Color(0.93, 0.91, 0.85)
const HERO := Color(0.98, 0.78, 0.15)
const ARROW := Color(0.09, 0.37, 0.65)
const CHALK := Color(0.35, 0.33, 0.4)
const CRUMB := Color(0.55, 0.42, 0.25)
## A crumb's radius in a card picture, as a share of a picture tile: big enough to read.
const CARD_CRUMB_SHARE := 0.2

var rule: Rule
var view := VIEW_PICTURES
var _is_flipped := false
var _check := CHECK_NONE
var _is_pointed := false
## Which halves this card draws.
var half := HALF_BOTH
## Card heights: a chained card is taller, so its "otherwise" tag sits in a strip of its
## own under the picture and covers nothing.
const HEIGHT := 76.0
const CHAINED_HEIGHT := 94.0

## Whether the rule joins the chain above it (`ADR-0025`): the card carries an "otherwise"
## tag.
var in_chain := false:
	set(value):
		in_chain = value
		custom_minimum_size.y = CHAINED_HEIGHT if value else HEIGHT
		queue_redraw()
## The half a chosen or dragged card would fill, outlined heavy and dashed: "when", "do",
## "both", or "" for none (`ADR-0041`).
var hint_half := "":
	set(value):
		hint_half = value
		queue_redraw()
## Play-mode cards flip on a click; edit-mode cards and pieces report a tap instead.
var flips_on_click := true
## Set when a drag starts after the press, so the release is not taken for a tap.
var _dragged := false


func _init(card_rule: Rule = null) -> void:
	rule = card_rule
	custom_minimum_size = Vector2(250, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_view(new_view: String) -> void:
	view = new_view
	_is_flipped = false
	queue_redraw()


func is_flipped() -> bool:
	return _is_flipped


## Shows what the last Go said about this rule; `pointed` marks the rule being read now.
func set_check(check: String, pointed: bool) -> void:
	_check = check
	_is_pointed = pointed
	queue_redraw()


func get_check() -> String:
	return _check


func flip() -> void:
	_is_flipped = not _is_flipped
	queue_redraw()
	flipped.emit()


## Marks the card with the heavy frame: the rule being read during a Go, or the piece
## chosen in the edit tray.
func set_pointed(pointed: bool) -> void:
	_is_pointed = pointed
	queue_redraw()


## A click acts on release, and only if no drag started in between: dragging a card must
## not also tap it.
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		_dragged = false
		accept_event()
		return
	if _dragged:
		return
	accept_event()
	if flips_on_click:
		flip()
	else:
		tapped.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		_dragged = true


func _draw() -> void:
	if rule == null:
		return
	var alpha := (
		1.0 if rule.enabled and _check not in [CHECK_NO, CHECK_SKIPPED, CHECK_MISSED] else 0.45
	)
	if half != HALF_BOTH:
		_draw_half(alpha)
		return
	var when_rect := Rect2(0, 0, size.x * 0.56, size.y)
	var do_rect := Rect2(size.x * 0.58, 0, size.x * 0.42, size.y)
	_draw_when_box(when_rect, alpha)
	_draw_do_arrow(do_rect, alpha)
	if not rule.is_finished():
		_draw_unfinished(when_rect, do_rect, alpha)
	elif _is_flipped:
		_draw_back(when_rect, do_rect, alpha)
	elif view == VIEW_WORDS:
		_text(_words(rule.condition), when_rect, 16, alpha)
		_text(_words(rule.action), _do_inner(do_rect), 16, alpha)
	else:
		if view == VIEW_PICTURES and PICTURES.has(rule.condition):
			_draw_picture(
				rule.condition, Rect2(when_rect.position + Vector2(8, 6), Vector2(64, 64)), alpha
			)
			_draw_symbol(
				rule.condition, Rect2(when_rect.end - Vector2(40, 40), Vector2(32, 32)), alpha
			)
		else:
			_draw_symbol(
				rule.condition,
				Rect2(when_rect.get_center() - Vector2(28, 28), Vector2(56, 56)),
				alpha
			)
		_draw_action(rule.action, _do_inner(do_rect), alpha)
	if not rule.enabled:
		_text("off", Rect2(when_rect.position + Vector2(4, 2), Vector2(40, 18)), 13, 1.0)
	if in_chain:
		_draw_chain_tag(when_rect)
	if _check != CHECK_NONE:
		# Across the gap between the halves: empty in every view, so it hides no picture.
		var width := 58.0
		if _check in [CHECK_SKIPPED, CHECK_MISSED]:
			width = 84.0
		elif _check == CHECK_UNFINISHED:
			width = 112.0
		_draw_check_badge(Rect2(Vector2(size.x * 0.57 - width * 0.5, 2), Vector2(width, 24)))
	if hint_half != "":
		var target := Rect2(Vector2.ZERO, size)
		if hint_half == HALF_WHEN:
			target = when_rect
		elif hint_half == HALF_DO:
			target = do_rect
		_hint_outline(target.grow(3))
	if _is_pointed:
		var frame := StyleBoxFlat.new()
		frame.draw_center = false
		frame.set_corner_radius_all(14)
		frame.set_border_width_all(4)
		frame.border_color = INK
		draw_style_box(frame, Rect2(Vector2.ZERO, size).grow(-1))


## The heavy dashed outline of a place a card may go: shape and weight, not colour.
func _hint_outline(rect: Rect2) -> void:
	var corners := [
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y)
	]
	for i in 4:
		draw_dashed_line(corners[i], corners[(i + 1) % 4], PAPER, 4.0, 8.0)
		draw_dashed_line(corners[i], corners[(i + 1) % 4], INK, 2.0, 8.0)


## A rule with an empty half (`ADR-0041`): the chosen half as usual, the empty one a dashed
## "?", the same in every view; a flipped card shows the words.
func _draw_unfinished(when_rect: Rect2, do_rect: Rect2, alpha: float) -> void:
	if rule.condition == Rule.EMPTY:
		_draw_question(when_rect.grow(-6), alpha)
	elif view == VIEW_WORDS or _is_flipped:
		_text(_words(rule.condition), when_rect, 16, alpha)
	elif view == VIEW_PICTURES and PICTURES.has(rule.condition):
		_draw_picture(
			rule.condition, Rect2(when_rect.position + Vector2(8, 6), Vector2(64, 64)), alpha
		)
	else:
		_draw_symbol(
			rule.condition, Rect2(when_rect.get_center() - Vector2(28, 28), Vector2(56, 56)), alpha
		)
	if rule.action == Rule.EMPTY:
		_draw_question(_do_inner(do_rect), alpha)
	elif view == VIEW_WORDS or _is_flipped:
		_text(_words(rule.action), _do_inner(do_rect), 16, alpha)
	else:
		_draw_action(rule.action, _do_inner(do_rect), alpha)


## An empty half: a dashed outline with a large "?".
func _draw_question(rect: Rect2, alpha: float) -> void:
	_dashed_outline(rect, alpha)
	_text(UNFINISHED_MARK, rect, 30, alpha)


## One half filling the whole card: a tray piece, in the current view.
func _draw_half(alpha: float) -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if half == HALF_WHEN:
		_draw_when_box(rect, alpha)
		if view == VIEW_CODE:
			_text("%s()" % rule.condition, rect, 11, alpha)
		elif view == VIEW_WORDS:
			_text(_words(rule.condition), rect, 15, alpha)
		elif view == VIEW_PICTURES and PICTURES.has(rule.condition):
			var side := minf(rect.size.y - 12, rect.size.x - 12)
			_draw_picture(
				rule.condition,
				Rect2(rect.get_center() - Vector2(side, side) * 0.5, Vector2(side, side)),
				alpha
			)
		else:
			_draw_symbol(
				rule.condition, Rect2(rect.get_center() - Vector2(24, 24), Vector2(48, 48)), alpha
			)
	else:
		_draw_do_arrow(rect, alpha)
		if view == VIEW_CODE:
			_text("%s()" % rule.action, _do_inner(rect), 11, alpha)
		elif view == VIEW_WORDS:
			_text(_words(rule.action), _do_inner(rect), 15, alpha)
		else:
			_draw_action(rule.action, _do_inner(rect), alpha)
	if _is_pointed:
		var frame := StyleBoxFlat.new()
		frame.draw_center = false
		frame.set_corner_radius_all(12)
		frame.set_border_width_all(4)
		frame.border_color = INK
		draw_style_box(frame, rect.grow(-1))


## A tick and "yes", or a cross and "no", on a paper badge.
func _draw_check_badge(rect: Rect2) -> void:
	var badge := StyleBoxFlat.new()
	badge.bg_color = PAPER
	badge.set_corner_radius_all(6)
	badge.set_border_width_all(2)
	badge.border_color = INK
	draw_style_box(badge, rect)
	var mark := Rect2(rect.position + Vector2(5, 5), Vector2(14, 14))
	if _check in [CHECK_SKIPPED, CHECK_UNFINISHED]:
		draw_line(
			mark.position + Vector2(0, mark.size.y * 0.5),
			mark.position + Vector2(mark.size.x, mark.size.y * 0.5),
			INK,
			3.0
		)
	elif _check == CHECK_MISSED:
		# A hollow tick: a thick ink tick with a paper line inside it.
		var tick := _tick_points(mark)
		draw_polyline(tick, INK, 5.0)
		draw_polyline(tick, PAPER, 2.0)
	elif _check == CHECK_YES:
		draw_polyline(_tick_points(mark), INK, 3.0)
	else:
		_cross(mark, INK)
	_text(
		_check,
		Rect2(rect.position + Vector2(20, 0), Vector2(rect.size.x - 22, rect.size.y)),
		15,
		1.0
	)


## The three points of a tick inside `mark`.
func _tick_points(mark: Rect2) -> PackedVector2Array:
	return PackedVector2Array(
		[
			mark.position + Vector2(0, mark.size.y * 0.55),
			mark.position + Vector2(mark.size.x * 0.4, mark.size.y),
			mark.position + Vector2(mark.size.x, 0)
		]
	)


## "otherwise" on a paper tag in the strip under the picture (the card's extra height), so a
## chained rule reads as part of the chain above it in every view.
func _draw_chain_tag(when_rect: Rect2) -> void:
	var tag := Rect2(
		when_rect.position + Vector2(4, when_rect.size.y - (CHAINED_HEIGHT - HEIGHT)),
		Vector2(78, 16)
	)
	var box := StyleBoxFlat.new()
	box.bg_color = PAPER
	box.set_corner_radius_all(4)
	box.set_border_width_all(1)
	box.border_color = INK
	draw_style_box(box, tag)
	_text("otherwise", tag, 12, 1.0)


func _draw_when_box(rect: Rect2, alpha: float) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(PAPER, alpha)
	box.set_corner_radius_all(12)
	box.set_border_width_all(2)
	box.border_color = Color(INK, alpha)
	draw_style_box(box, rect)
	if not rule.enabled:
		_dashed_outline(rect.grow(-4), alpha)


func _draw_do_arrow(rect: Rect2, alpha: float) -> void:
	var tip := rect.size.y * 0.35
	var points := PackedVector2Array(
		[
			rect.position,
			Vector2(rect.end.x - tip, rect.position.y),
			Vector2(rect.end.x, rect.get_center().y),
			Vector2(rect.end.x - tip, rect.end.y),
			Vector2(rect.position.x, rect.end.y),
		]
	)
	draw_colored_polygon(points, Color(PAPER, alpha))
	points.append(points[0])
	draw_polyline(points, Color(INK, alpha), 2.0)


func _do_inner(rect: Rect2) -> Rect2:
	return Rect2(rect.position + Vector2(6, 6), rect.size - Vector2(rect.size.y * 0.35 + 8, 12))


func _draw_picture(condition: String, rect: Rect2, alpha: float) -> void:
	var cell := rect.size.x / 3.0
	var rows: Array = PICTURES[condition]
	for y in 3:
		for x in 3:
			var mark: String = rows[y][x]
			var tile := Rect2(rect.position + Vector2(x, y) * cell, Vector2(cell, cell))
			draw_rect(tile, Color(WALL if mark == "#" else FLOOR, alpha))
			var centre := tile.get_center()
			match mark:
				"H":
					draw_circle(centre, cell * 0.38, Color(INK, alpha))
					draw_circle(centre, cell * 0.3, Color(HERO, alpha))
				"^", "<", ">":
					var way: Vector2 = PICTURE_ARROWS[mark]
					_arrow(
						centre - way * cell * 0.3,
						centre + way * cell * 0.3,
						Color(ARROW, alpha),
						3.0
					)
				"x":
					_cross(tile.grow(-cell * 0.25), Color(CHALK, alpha))
				"G":
					_flag(tile.grow(-cell * 0.15), alpha)
				"F":
					draw_circle(centre, cell * 0.38, Color(INK, alpha))
					draw_circle(centre, cell * 0.3, Color(HERO, alpha))
					_nose(centre, Vector2.UP, cell * 0.38, alpha)
				"c":
					draw_circle(
						tile.position + Vector2(0.22, 0.78) * cell,
						cell * CARD_CRUMB_SHARE,
						Color(CRUMB, alpha)
					)
				"K":
					draw_circle(
						tile.position + Vector2(0.22, 0.78) * cell,
						cell * CARD_CRUMB_SHARE,
						Color(CRUMB, alpha)
					)
					draw_circle(centre, cell * 0.32, Color(INK, alpha))
					draw_circle(centre, cell * 0.25, Color(HERO, alpha))
				"b":
					_dashed_outline(tile.grow(-2), alpha)


func _draw_symbol(condition: String, rect: Rect2, alpha: float) -> void:
	var centre := rect.get_center()
	var r := rect.size.x * 0.5
	draw_arc(centre, r, 0, TAU, 32, Color(INK, alpha), 2.0)
	match condition:
		Rule.CONDITION_ONE_WAY_ON:
			_text(
				"1",
				Rect2(rect.position + Vector2(r * 0.15, 0), Vector2(r, rect.size.y)),
				int(r),
				alpha
			)
			_arrow(
				centre + Vector2(r * 0.35, r * 0.45),
				centre + Vector2(r * 0.35, -r * 0.5),
				Color(ARROW, alpha),
				2.5
			)
		Rule.CONDITION_DEAD_END:
			_arrow(
				centre + Vector2(0, r * 0.6), centre - Vector2(0, r * 0.1), Color(ARROW, alpha), 2.5
			)
			draw_line(
				centre + Vector2(-r * 0.5, -r * 0.35),
				centre + Vector2(r * 0.5, -r * 0.35),
				Color(INK, alpha),
				4.0
			)
		Rule.CONDITION_LEADS_NOWHERE:
			_cross(Rect2(centre - Vector2(r, r) * 0.5, Vector2(r, r)), Color(CHALK, alpha))
		Rule.CONDITION_EXIT_NEXT_TO_ME:
			_flag(Rect2(centre - Vector2(r, r) * 0.55, Vector2(r, r) * 1.1), alpha)
		Rule.CONDITION_EXIT_KNOWN:
			# A flag on a sheet of map: the exit is on my map (block 4.33).
			var sheet := Rect2(centre - Vector2(r, r) * 0.6, Vector2(r, r) * 1.2)
			draw_rect(sheet, Color(INK, alpha), false, 2.5)
			_flag(sheet.grow(-r * 0.2), alpha)
		Rule.CONDITION_WALL_AHEAD, Rule.CONDITION_WALL_LEFT, Rule.CONDITION_WALL_RIGHT:
			# An arrow that way into a wall bar.
			var way: Vector2 = FACING_SYMBOL_WAYS[condition]
			var tip := centre + way * r * 0.45
			_arrow(centre - way * r * 0.45, tip, Color(ARROW, alpha), 2.5)
			var across := Vector2(-way.y, way.x) * r * 0.45
			draw_line(tip + way * 3.0 + across, tip + way * 3.0 - across, Color(INK, alpha), 4.0)
		Rule.CONDITION_BEEN_HERE:
			# A crumb and a circle of arrow: here again.
			draw_circle(centre, r * 0.18, Color(CRUMB, alpha))
			draw_arc(centre, r * 0.55, -PI * 0.3, PI * 1.4, 16, Color(INK, alpha), 2.5)
			var tip := centre + Vector2(cos(-PI * 0.3), sin(-PI * 0.3)) * r * 0.55
			draw_line(tip, tip + Vector2(-r * 0.25, -r * 0.05), Color(INK, alpha), 2.5)
			draw_line(tip, tip + Vector2(r * 0.02, r * 0.25), Color(INK, alpha), 2.5)
		Rule.CONDITION_AT_CROSSROADS:
			# A fork: one stem, two ways on.
			var fork := centre + Vector2(0, r * 0.05)
			draw_line(centre + Vector2(0, r * 0.6), fork, Color(INK, alpha), 2.5)
			_arrow(fork, centre + Vector2(-r * 0.5, -r * 0.5), Color(ARROW, alpha), 2.5)
			_arrow(fork, centre + Vector2(r * 0.5, -r * 0.5), Color(ARROW, alpha), 2.5)


func _draw_action(action: String, rect: Rect2, alpha: float) -> void:
	var centre := rect.get_center()
	var h := minf(rect.size.x, rect.size.y) * 0.45
	match action:
		Rule.ACTION_TAKE_THAT_WAY:
			_arrow(centre + Vector2(0, h), centre - Vector2(0, h), Color(ARROW, alpha), 5.0)
		Rule.ACTION_TURN_BACK:
			var path := PackedVector2Array()
			for i in 13:
				var angle := PI + PI * i / 12.0
				path.append(
					centre + Vector2(cos(angle), sin(angle)) * h * 0.6 - Vector2(0, h * 0.1)
				)
			path.append(path[-1] + Vector2(0, h))
			draw_polyline(path, Color(ARROW, alpha), 5.0)
			_arrow(
				path[-2] + Vector2(0, h * 0.4),
				path[-1] + Vector2(0, h * 0.2),
				Color(ARROW, alpha),
				5.0
			)
		Rule.ACTION_CHALK_HERE:
			_cross(Rect2(centre - Vector2(h, h) * 0.7, Vector2(h, h) * 1.4), Color(CHALK, alpha))
		Rule.ACTION_STEP_TO_EXIT:
			# An arrow onto a flag.
			_arrow(
				centre + Vector2(-h, h * 0.4),
				centre + Vector2(0, h * 0.4),
				Color(ARROW, alpha),
				4.0
			)
			_flag(Rect2(centre + Vector2(h * 0.1, -h), Vector2(h, h * 1.6)), alpha)
		Rule.ACTION_HEAD_FOR_EXIT:
			# A route with a corner, ending in an arrowhead at a flag (block 4.33).
			var route := PackedVector2Array(
				[
					centre + Vector2(-h, h),
					centre + Vector2(-h, -h * 0.2),
					centre + Vector2(0, -h * 0.2)
				]
			)
			draw_polyline(route, Color(ARROW, alpha), 4.0)
			_arrow(route[1], route[2], Color(ARROW, alpha), 4.0)
			_flag(Rect2(centre + Vector2(h * 0.1, -h), Vector2(h, h * 1.6)), alpha)
		Rule.ACTION_STEP:
			# One short arrow up from a footstep line.
			draw_line(
				centre + Vector2(-h * 0.5, h), centre + Vector2(h * 0.5, h), Color(INK, alpha), 3.0
			)
			_arrow(
				centre + Vector2(0, h * 0.8), centre - Vector2(0, h * 0.5), Color(ARROW, alpha), 5.0
			)
		Rule.ACTION_TURN_LEFT, Rule.ACTION_TURN_RIGHT:
			# A quarter arc that ends in an arrowhead, curving to that side.
			var side := -1.0 if action == Rule.ACTION_TURN_LEFT else 1.0
			var path := PackedVector2Array()
			for i in 9:
				var angle := PI * 0.5 * i / 8.0
				path.append(
					(
						centre
						+ Vector2(
							side * (h * 0.6 - cos(angle) * h * 0.6), h * 0.6 - sin(angle) * h * 1.2
						)
					)
				)
			draw_polyline(path, Color(ARROW, alpha), 5.0)
			var end := path[-1]
			_arrow(
				end - Vector2(side * h * 0.3, 0),
				end + Vector2(side * h * 0.25, 0),
				Color(ARROW, alpha),
				5.0
			)
		Rule.ACTION_PICK_A_WAY:
			# A spinner: three equal slices and a pointer.
			draw_arc(centre, h, 0, TAU, 32, Color(INK, alpha), 3.0)
			for slice in 3:
				var angle := -PI * 0.5 + slice * TAU / 3.0
				draw_line(
					centre, centre + Vector2(cos(angle), sin(angle)) * h, Color(INK, alpha), 2.0
				)
			_arrow(
				centre, centre + Vector2(cos(-0.2), sin(-0.2)) * h * 0.85, Color(ARROW, alpha), 4.0
			)


func _draw_back(when_rect: Rect2, do_rect: Rect2, alpha: float) -> void:
	for line in back_layout(when_rect, do_rect):
		_text(line[0], line[1], line[2], alpha)


## Everything the card back draws, as [text, rect, font size]: the condition's words and
## `if` line on the WHEN half, the action's words and call on the DO half. `_draw_back`
## draws exactly this list, so a test of it covers what the player sees.
func back_layout(when_rect: Rect2, do_rect: Rect2) -> Array:
	var top := 36.0
	var code := back_code()
	var inner := _do_inner(do_rect)
	return [
		[_words(rule.condition), Rect2(when_rect.position, Vector2(when_rect.size.x, top)), 15],
		[
			code[0],
			Rect2(when_rect.position + Vector2(0, top), Vector2(when_rect.size.x, size.y - top)),
			12
		],
		[_words(rule.action), Rect2(inner.position, Vector2(inner.size.x, top - 6)), 15],
		[
			code[1],
			Rect2(
				inner.position + Vector2(0, top - 6), Vector2(inner.size.x, inner.size.y - top + 6)
			),
			12
		],
	]


## The card back's two code lines, taken from `Rule.to_python()` so the back and the Code
## view can never disagree.
func back_code() -> PackedStringArray:
	var lines := rule.to_python(in_chain).split("\n")
	return PackedStringArray([lines[0].strip_edges(), lines[1].strip_edges()])


## Her words for card `key`, read from the card list's data (`CardCatalogue.CARDS`); "?"
## for an empty half.
func _words(key: String) -> String:
	for spec in CardCatalogue.CARDS:
		if spec[0] == key:
			return spec[3]
	return UNFINISHED_MARK


func _text(text: String, rect: Rect2, font_size: int, alpha: float) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin := Vector2(
		rect.position.x + maxf((rect.size.x - width) * 0.5, 2.0),
		rect.get_center().y + font_size * 0.35
	)
	draw_string(
		font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x, font_size, Color(INK, alpha)
	)


func _arrow(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from, to, color, width)
	var back := (from - to).normalized() * maxf(width * 2.5, 6.0)
	draw_line(to, to + back.rotated(0.5), color, width)
	draw_line(to, to + back.rotated(-0.5), color, width)


## The hero's nose: a small triangle on its rim, pointing the way it faces (block 4.25).
func _nose(centre: Vector2, way: Vector2, radius: float, alpha: float) -> void:
	var across := Vector2(-way.y, way.x) * radius * 0.45
	var points := PackedVector2Array(
		[
			centre + way * radius * 1.35,
			centre + way * radius * 0.7 + across,
			centre + way * radius * 0.7 - across
		]
	)
	draw_colored_polygon(points, Color(INK, alpha))


## The exit's flag: a pole and a triangle, drawn in ink so it reads without colour.
func _flag(rect: Rect2, alpha: float) -> void:
	var pole_x := rect.position.x + rect.size.x * 0.25
	draw_line(Vector2(pole_x, rect.position.y), Vector2(pole_x, rect.end.y), Color(INK, alpha), 2.5)
	var cloth := PackedVector2Array(
		[
			Vector2(pole_x, rect.position.y),
			Vector2(rect.end.x, rect.position.y + rect.size.y * 0.25),
			Vector2(pole_x, rect.position.y + rect.size.y * 0.5),
		]
	)
	draw_colored_polygon(cloth, Color(INK, alpha))


func _cross(rect: Rect2, color: Color) -> void:
	draw_line(rect.position, rect.end, color, 3.0)
	draw_line(
		Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), color, 3.0
	)


func _dashed_outline(rect: Rect2, alpha: float) -> void:
	var corners := [
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y)
	]
	for i in 4:
		draw_dashed_line(corners[i], corners[(i + 1) % 4], Color(INK, alpha), 1.5, 5.0)
