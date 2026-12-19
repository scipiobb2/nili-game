extends RuleCard
class_name EditRuleCard
## A rule card in edit mode (`ADR-0023`). It takes a tray piece dropped anywhere on it (a
## "when" piece replaces the condition, a "do" piece the action), and it can be dragged
## onto another rule to move there. A tap is reported, so a chosen piece can be put in.

signal piece_dropped(index: int, piece_kind: String, key: String)
signal rule_dropped(from_index: int, to_index: int)
## A Repeat & join card was dropped on this rule (`ADR-0041`).
signal structure_dropped(index: int, key: String)

## The rule's place in the program, from 0.
var index: int


func _init(card_rule: Rule = null, rule_index: int = 0) -> void:
	super(card_rule)
	index = rule_index
	flips_on_click = false


## What a drop target receives when this rule is dragged.
func drag_data() -> Dictionary:
	return {"rule_index": index}


func _get_drag_data(_at_position: Vector2) -> Variant:
	if is_inside_tree():
		var preview := RuleCard.new(rule)
		preview.set_view(view)
		preview.size = size
		preview.modulate.a = 0.8
		set_drag_preview(preview)
	return drag_data()


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary:
		return false
	if data.has("piece_kind"):
		return true
	if data.has("structure"):
		# "Otherwise" joins a rule to the one above, so never the first (`ADR-0041`).
		return data["structure"] != CardCatalogue.STRUCTURE_OTHERWISE or index > 0
	return data.has("rule_index") and data["rule_index"] != index


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data.has("piece_kind"):
		piece_dropped.emit(index, data["piece_kind"], data["key"])
	elif data.has("structure"):
		structure_dropped.emit(index, data["structure"])
	else:
		rule_dropped.emit(data["rule_index"], index)


## While a card is dragged, the half it would fill gets the hint outline.
## GDScript calls `RuleCard._notification` too, so a tap after a drag is still not a tap.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN and is_inside_tree():
		var data: Variant = get_viewport().gui_get_drag_data()
		hint_half = hint_for(data) if _can_drop_data(Vector2.ZERO, data) else ""
	elif what == NOTIFICATION_DRAG_END:
		hint_half = ""


## Which half a card carrying `data` fills: the piece's "half", or "both" for a rule or a
## structure (the whole card). It reads the half from the data rather than naming
## `RulePiece`: that reference made Godot leak every loaded script at exit (2026-12-19).
static func hint_for(data: Variant) -> String:
	if not data is Dictionary:
		return ""
	return data.get("half", HALF_BOTH)
