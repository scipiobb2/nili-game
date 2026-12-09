extends Control
class_name LogDetailCard
## The small card above the log strip that opens when she taps a cell (`ADR-0027`): what
## happened, in words and as code, and its cause. A rule shows as its own `RuleCard`, as it
## was when it fired; a key press shows as a key cap; a cell with no cause (a Go, the goal,
## a step of the bear's walk) shows no cause at all. Tapping the card closes it.

## Emitted when she taps the card, which closes it.
signal tapped

const WIDTH := 290.0
const PAD := 10.0
const LINE_HEIGHT := 22.0
const KEY_CAP_SIZE := 18.0

const RULE_CAUSE_LINE := "Because of rule %d"
const KEY_CAUSE_LINE := "Because of your key press"

var _lines := PackedStringArray()
var _cause := LogStrip.CAUSE_NONE
var _rule_card: RuleCard = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


## Shows one cell's details.
##
## Args:
##     details: What `LogStrip.details()` returns for the cell.
##     view: The program's view; the Code view turns the rule card to its code side.
func show_details(details: Dictionary, view: String) -> void:
	_cause = details["cause"]
	_lines = PackedStringArray([details["sentence"], details["code"]])
	if _cause == LogStrip.CAUSE_RULE:
		_lines.append(RULE_CAUSE_LINE % details["rule_number"])
	elif _cause == LogStrip.CAUSE_KEY:
		_lines.append(KEY_CAUSE_LINE)
	if _rule_card != null:
		remove_child(_rule_card)
		_rule_card.free()
		_rule_card = null
	var height := PAD * 2 + LINE_HEIGHT * _lines.size()
	if _cause == LogStrip.CAUSE_RULE and details["rule"] != null:
		_rule_card = _card_for(details["rule"], details["chained"], view)
		_rule_card.position = Vector2(PAD, height - PAD + 4)
		add_child(_rule_card)
		height += _rule_card.custom_minimum_size.y + 4
	size = Vector2(WIDTH, height)
	visible = true
	queue_redraw()


func lines() -> PackedStringArray:
	return _lines


func get_rule_card() -> RuleCard:
	return _rule_card


func _card_for(rule: Rule, chained: bool, view: String) -> RuleCard:
	var card := RuleCard.new(rule)
	card.flips_on_click = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.in_chain = chained
	var card_views := [RuleCard.VIEW_PICTURES, RuleCard.VIEW_SYMBOLS, RuleCard.VIEW_WORDS]
	card.set_view(view if card_views.has(view) else RuleCard.VIEW_PICTURES)
	if not card_views.has(view):
		card.flip()
	card.size = Vector2(WIDTH - 2 * PAD, card.custom_minimum_size.y)
	return card


func _gui_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and not event.pressed
	):
		accept_event()
		tapped.emit()


func _draw() -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = RuleCard.PAPER
	panel.set_corner_radius_all(6)
	panel.set_border_width_all(2)
	panel.border_color = RuleCard.INK
	draw_style_box(panel, Rect2(Vector2.ZERO, size))
	var font := ThemeDB.fallback_font
	for index in _lines.size():
		var baseline := PAD + LINE_HEIGHT * index + 16
		var font_size := 13 if index == 1 else 16
		var x := PAD
		if index == 2 and _cause == LogStrip.CAUSE_KEY:
			LogStrip.draw_key_cap_on(self, Rect2(x, baseline - 15, KEY_CAP_SIZE, KEY_CAP_SIZE))
			x += KEY_CAP_SIZE + 6
		draw_string(
			font,
			Vector2(x, baseline),
			_lines[index],
			HORIZONTAL_ALIGNMENT_LEFT,
			WIDTH - x - PAD,
			font_size,
			RuleCard.INK
		)
