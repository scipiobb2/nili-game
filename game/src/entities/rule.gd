extends RefCounted
class_name Rule
## One reflex rule: "if <condition>: <action>", switched on or off. The hero runs its rules
## each step, top to bottom (`RuleRunner`). Conditions sense only the tiles next to the
## hero (`ADR-0011`) and the tile it came from (`ADR-0030`); the map cards read what the
## hero's lamp has shown (`ADR-0047`).

const CONDITION_ONE_WAY_ON := "only_one_way_on"
const CONDITION_DEAD_END := "dead_end"
const CONDITION_LEADS_NOWHERE := "leads_nowhere"
## Two or more ways on (catalogue W4, block 4.22).
const CONDITION_AT_CROSSROADS := "at_crossroads"
## A crumb from an earlier visit is on this tile (catalogue W8, block 4.23).
const CONDITION_BEEN_HERE := "been_here"
## The exit is on a tile next to the hero (catalogue W10, block 4.24).
const CONDITION_EXIT_NEXT_TO_ME := "exit_next_to_me"
## A wall, the edge or chalk on the tile the hero faces, or on its left or right (catalogue
## W5 and W6, block 4.25).
const CONDITION_WALL_AHEAD := "wall_ahead"
const CONDITION_WALL_LEFT := "wall_left"
const CONDITION_WALL_RIGHT := "wall_right"
## The exit is on the hero's map: its lamp has shown it (block 4.33, `ADR-0047`).
const CONDITION_EXIT_KNOWN := "exit_known"
const CONDITIONS: Array[String] = [
	CONDITION_ONE_WAY_ON,
	CONDITION_DEAD_END,
	CONDITION_LEADS_NOWHERE,
	CONDITION_AT_CROSSROADS,
	CONDITION_BEEN_HERE,
	CONDITION_EXIT_NEXT_TO_ME,
	CONDITION_WALL_AHEAD,
	CONDITION_WALL_LEFT,
	CONDITION_WALL_RIGHT,
	CONDITION_EXIT_KNOWN,
]

const ACTION_TAKE_THAT_WAY := "take_that_way"
const ACTION_TURN_BACK := "turn_back"
const ACTION_CHALK_HERE := "chalk_here"
## One of the ways on, by the dice (catalogue D13, block 4.22).
const ACTION_PICK_A_WAY := "pick_a_way"
## Steps onto the exit next to the hero (catalogue D14, block 4.24).
const ACTION_STEP_TO_EXIT := "step_to_exit"
## One tile the way the hero faces, a bump when it is closed; a quarter turn without moving
## (catalogue D4 and D5, block 4.25).
const ACTION_STEP := "step"
const ACTION_TURN_LEFT := "turn_left"
const ACTION_TURN_RIGHT := "turn_right"
## One step along the shortest way to the exit over known tiles (block 4.33).
const ACTION_HEAD_FOR_EXIT := "head_for_exit"
const ACTIONS: Array[String] = [
	ACTION_TAKE_THAT_WAY,
	ACTION_TURN_BACK,
	ACTION_CHALK_HERE,
	ACTION_PICK_A_WAY,
	ACTION_STEP_TO_EXIT,
	ACTION_STEP,
	ACTION_TURN_LEFT,
	ACTION_TURN_RIGHT,
	ACTION_HEAD_FOR_EXIT,
]
## An empty half: a rule started from one card, the other half still to choose
## (`ADR-0041`). It is drawn as a dashed "?" and never runs.
const EMPTY := ""

## Actions that move the hero; a move ends the step.
const MOVING_ACTIONS: Array[String] = [
	ACTION_TAKE_THAT_WAY,
	ACTION_TURN_BACK,
	ACTION_PICK_A_WAY,
	ACTION_STEP_TO_EXIT,
	ACTION_STEP,
	ACTION_HEAD_FOR_EXIT,
]
## Actions that turn the hero without moving it (block 4.25).
const TURNING_ACTIONS: Array[String] = [ACTION_TURN_LEFT, ACTION_TURN_RIGHT]

var condition: String
var action: String
var enabled: bool
## "Otherwise" (`ADR-0025`): this rule joins the chain of the rule above it, `elif` in code.
var otherwise := false


func _init(rule_condition: String, rule_action: String, is_enabled: bool = true):
	assert(
		rule_condition == EMPTY or CONDITIONS.has(rule_condition),
		"Unknown condition %s" % rule_condition
	)
	assert(rule_action == EMPTY or ACTIONS.has(rule_action), "Unknown action %s" % rule_action)
	condition = rule_condition
	action = rule_action
	enabled = is_enabled


## Whether both halves are chosen. An unfinished rule is skipped by Go (`ADR-0041`).
func is_finished() -> bool:
	return condition != EMPTY and action != EMPTY


## Whether a Go runs this rule: switched on and finished.
func runs() -> bool:
	return enabled and is_finished()


func moves() -> bool:
	return MOVING_ACTIONS.has(action)


## The rule as Python, two lines: the hero is an object (`ADR-0018`). `chained` gives the
## `elif` of a rule in an "otherwise" chain (`ADR-0025`); the card back and the Code view
## both call this, so they cannot disagree. Only a finished rule has code; an unfinished
## one is a comment in the program (`RuleBook.to_python`).
func to_python(chained: bool = false) -> String:
	assert(is_finished(), "An unfinished rule has no code")
	return "%s hero.%s():\n    hero.%s()" % ["elif" if chained else "if", condition, action]


func duplicate_rule() -> Rule:
	var copy := Rule.new(condition, action, enabled)
	copy.otherwise = otherwise
	return copy
