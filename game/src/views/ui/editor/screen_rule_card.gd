extends EditRuleCard
class_name ScreenRuleCard
## A rule on the editor screen (`ADR-0043` point 2): a tap on its When half or its Do half
## selects that half. Drops work as on any edit card (`ADR-0023`): the whole card is the
## target and the dropped card's role picks the half.

signal half_tapped(index: int, half: String)

## Where the halves split, as `RuleCard._draw` draws them.
const WHEN_SHARE := 0.56
const DO_START := 0.58

var _frame: SelectionFrame
## The half framed as the selection: "when", "do" or "".
var _selected_half := ""


func _init(card_rule: Rule = null, rule_index: int = 0) -> void:
	super(card_rule, rule_index)
	_frame = SelectionFrame.new()
	_frame.visible = false
	add_child(_frame)


## Frames `chosen_half` ("when" or "do") as the selection, or nothing with "".
func set_selected_half(chosen_half: String) -> void:
	_selected_half = chosen_half
	_frame.visible = chosen_half != ""
	_frame.set_area(half_rect(chosen_half))


func get_selected_half() -> String:
	return _selected_half


## The rect of `which` half at the card's present size.
func half_rect(which: String) -> Rect2:
	var full := size if size.x > 0.0 else custom_minimum_size
	if which == HALF_WHEN:
		return Rect2(0, 0, full.x * WHEN_SHARE, full.y)
	return Rect2(full.x * DO_START, 0, full.x * (1.0 - DO_START), full.y)


## The half under `position` in the card.
func half_at(position: Vector2) -> String:
	var full := size if size.x > 0.0 else custom_minimum_size
	return HALF_WHEN if position.x < full.x * (WHEN_SHARE + DO_START) * 0.5 else HALF_DO


## A tap reports which half it fell on; a drag is never a tap (`RuleCard._gui_input`).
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
	half_tapped.emit(index, half_at(event.position))


## GDScript calls the parents' `_notification` too, so drags still count there.
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _frame != null and _selected_half != "":
		_frame.set_area(half_rect(_selected_half))
