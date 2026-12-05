extends RefCounted
class_name Happening
## One entry of the player's log: a cause and its effects (`ADR-0017`). Causes now are a
## key press or a rule that fired; effects are moves (bumps included) and chalk marks.
## Later kinds (an enemy, a push, a pickup) are new cause or effect types; the shape stays.
##
## Built from the core's event stream, which also keeps every rule check. The player's log
## holds only what happened: a rule that held but did nothing is not a happening.

const CAUSE_KEY_PRESS := "key_press"
const CAUSE_RULE := "rule"


## One thing a cause did to the world.
class Effect:
	const KIND_MOVE := "move"
	const KIND_CHALK := "chalk"

	var kind: String
	## A move: the direction tried, whether the hero moved (false: a bump), and both tiles.
	var direction := Vector2i.ZERO
	var moved := false
	var from := GridPos.new()
	var to := GridPos.new()
	## A chalk mark: the tile marked.
	var tile := Vector2i.ZERO

	static func move(
		move_direction: Vector2i, did_move: bool, from_tile: GridPos, to_tile: GridPos
	) -> Effect:
		var effect := Effect.new()
		effect.kind = KIND_MOVE
		effect.direction = move_direction
		effect.moved = did_move
		effect.from = from_tile
		effect.to = to_tile
		return effect

	static func chalk(marked: Vector2i) -> Effect:
		var effect := Effect.new()
		effect.kind = KIND_CHALK
		effect.tile = marked
		return effect


var cause: String
## The rule that fired, numbered from 1 as the player sees it; 0 for a key press.
var rule_number: int
## The rule as it was when it fired (its condition and action names), so the cause stays
## true after the player reorders or edits the rules; empty for a key press.
var rule_condition := ""
var rule_action := ""
var effects: Array[Effect] = []


func _init(happening_cause: String, number: int = 0):
	cause = happening_cause
	rule_number = number


func is_rule() -> bool:
	return cause == CAUSE_RULE


## The player's log of the latest run in an event stream.
##
## Args:
##     events: Core events, such as `ManualPlay.get_events()` or a slice of new ones.
## Returns:
##     One happening per key press and per rule firing that changed something, in order.
##     A `run_started` event starts the list again.
static func from_events(events: Array[RunEvent]) -> Array[Happening]:
	var happenings: Array[Happening] = []
	var firing: Happening = null
	for event in events:
		var fields := event.get_fields()
		match event.kind:
			RunEvent.KIND_RUN_STARTED:
				happenings = []
				firing = null
			RunEvent.KIND_RULE_CHECKED:
				firing = null
				if fields["held"]:
					firing = Happening.new(CAUSE_RULE, fields["rule"])
					firing.rule_condition = fields["condition"]
					firing.rule_action = fields["action"]
			RunEvent.KIND_MOVE:
				var effect := Effect.move(
					RunEvent.direction_vector(fields["direction"]),
					fields["outcome"] == "moved",
					_to_pos(fields["position_before"]),
					_to_pos(fields["position_after"])
				)
				if fields.has("rule"):
					firing = _attach(happenings, firing, fields["rule"], effect)
				else:
					var press := Happening.new(CAUSE_KEY_PRESS)
					press.effects.append(effect)
					happenings.append(press)
			RunEvent.KIND_CHALK_MARKED:
				var tile: Dictionary = fields["tile"]
				firing = _attach(
					happenings, firing, fields["rule"], Effect.chalk(Vector2i(tile["x"], tile["y"]))
				)
	return happenings


## Adds `effect` to the firing of rule `number`, opening it in the log on its first effect.
static func _attach(
	happenings: Array[Happening], firing: Happening, number: int, effect: Effect
) -> Happening:
	if firing == null or firing.rule_number != number:
		firing = Happening.new(CAUSE_RULE, number)
	if firing.effects.is_empty():
		happenings.append(firing)
	firing.effects.append(effect)
	return firing


static func _to_pos(point: Dictionary) -> GridPos:
	return GridPos.new(point["x"], point["y"])
