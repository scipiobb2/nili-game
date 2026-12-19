extends RuleCard
class_name RulePiece
## One piece of the edit tray (`ADR-0023`): a "when" picture (a condition) or a "do" arrow
## (an action), drawn as that half of a rule card. She drags it onto a rule, or taps it
## and then taps the rule.

const KIND_CONDITION := "condition"
const KIND_ACTION := "action"
## The code line's size in the Code view, and the room left round it.
const CODE_FONT_SIZE := 11
const CODE_MARGIN := 18.0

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
	custom_minimum_size = Vector2(_base_width(), HEIGHT)


## Pictures, symbols and words fit the card; in the Code view the card widens to its whole
## code line, so no name is cut off (play check, 2026-12-19).
func set_view(new_view: String) -> void:
	super(new_view)
	var width := _base_width()
	if new_view == VIEW_CODE:
		var line := "%s()" % key
		var text_width := (
			ThemeDB
			. fallback_font
			. get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, CODE_FONT_SIZE)
			. x
		)
		# The DO half's arrow tip takes a third of the height on the right.
		var tip := custom_minimum_size.y * 0.35 if kind == KIND_ACTION else 0.0
		width = maxf(width, text_width + CODE_MARGIN + tip)
	custom_minimum_size.x = width


func _base_width() -> float:
	return 84.0 if kind == KIND_CONDITION else 76.0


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
