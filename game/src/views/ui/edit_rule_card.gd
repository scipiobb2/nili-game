extends RuleCard
class_name EditRuleCard
## A rule card in edit mode (`ADR-0023`). It takes a tray piece dropped anywhere on it (a
## "when" piece replaces the condition, a "do" piece the action), and it can be dragged
## onto another rule to move there. A tap is reported, so a chosen piece can be put in.

signal piece_dropped(index: int, piece_kind: String, key: String)
signal rule_dropped(from_index: int, to_index: int)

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
	return data.has("rule_index") and data["rule_index"] != index


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data.has("piece_kind"):
		piece_dropped.emit(index, data["piece_kind"], data["key"])
	else:
		rule_dropped.emit(data["rule_index"], index)
