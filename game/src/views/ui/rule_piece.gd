extends RuleCard
class_name RulePiece
## One piece of the edit tray (`ADR-0023`): a "when" picture (a condition) or a "do" arrow
## (an action), drawn as that half of a rule card. She drags it onto a rule, or taps it
## and then taps the rule.

const KIND_CONDITION := "condition"
const KIND_ACTION := "action"

## Which half this piece is, and the condition or action it stands for.
var kind: String
var key: String


func _init(
	piece_kind: String = KIND_CONDITION, piece_key: String = Rule.CONDITION_ONE_WAY_ON
) -> void:
	assert(piece_kind in [KIND_CONDITION, KIND_ACTION], "Unknown piece kind %s" % piece_kind)
	kind = piece_kind
	key = piece_key
	var shown := (
		Rule.new(piece_key, Rule.ACTION_TAKE_THAT_WAY)
		if piece_kind == KIND_CONDITION
		else Rule.new(Rule.CONDITION_ONE_WAY_ON, piece_key)
	)
	super(shown)
	half = HALF_WHEN if piece_kind == KIND_CONDITION else HALF_DO
	flips_on_click = false
	custom_minimum_size = Vector2(84, 76) if piece_kind == KIND_CONDITION else Vector2(76, 76)


## What a drop target receives: the piece's kind and key, and the half it fills.
func drag_data() -> Dictionary:
	return {"piece_kind": kind, "key": key, "half": half}


func _get_drag_data(_at_position: Vector2) -> Variant:
	if is_inside_tree():
		var preview := RulePiece.new(kind, key)
		preview.set_view(view)
		preview.size = custom_minimum_size
		set_drag_preview(preview)
	return drag_data()
