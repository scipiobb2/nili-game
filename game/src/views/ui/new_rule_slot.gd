extends Control
class_name NewRuleSlot
## The dashed "+ new rule" slot at the end of the rules (`ADR-0041`). A When or Do card put
## here starts a rule whose other half is "?"; a loop card put here wraps the program, also
## an empty one. Tapped, it reports the tap; the panel decides what the chosen card does.

signal tapped
## A When or Do card was dropped: its piece kind (`RulePiece.KIND_*`) and key.
signal piece_dropped(piece_kind: String, key: String)
## A Repeat & join card was dropped.
signal structure_dropped(key: String)

const TEXT := "+ new rule"
const HEIGHT := 76.0
const LOOPS: Array[String] = [CardCatalogue.STRUCTURE_REPEAT, CardCatalogue.STRUCTURE_UNTIL_STUCK]

## True while a card is chosen or dragged that may go here: the outline is heavier.
var hinted := false:
	set(value):
		hinted = value
		queue_redraw()
var _dragged := false
## The outline's and words' colour: paper on a dark panel, ink on the editor's light blocks
## (push review 2026-12-20: paper on light was 1.18:1).
var ink := RuleCard.PAPER


func _init() -> void:
	custom_minimum_size = Vector2(250, HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return accepts(data)


## Whether a drag carrying `data` may be dropped here.
func accepts(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	return data.has("piece_kind") or (data.has("structure") and LOOPS.has(data["structure"]))


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data.has("piece_kind"):
		piece_dropped.emit(data["piece_kind"], data["key"])
	else:
		structure_dropped.emit(data["structure"])


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not event.pressed:
			tapped.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN and is_inside_tree():
		hinted = accepts(get_viewport().gui_get_drag_data())
	elif what == NOTIFICATION_DRAG_END:
		hinted = false


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size).grow(-3)
	var corners := [
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y)
	]
	for i in 4:
		draw_dashed_line(corners[i], corners[(i + 1) % 4], ink, 4.0 if hinted else 2.0, 8.0)
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	draw_string(
		font,
		Vector2((size.x - width) * 0.5, size.y * 0.5 + 6),
		TEXT,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		18,
		ink
	)
