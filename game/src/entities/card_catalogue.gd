extends RefCounted
class_name CardCatalogue
## Every card built, once (`ADR-0041`, `design/rule-editor.md` section 6). The card box,
## the cards' Words view and the tests read this list, so a card cannot be named two ways.
## The order inside a section is the catalogue's (`design/capabilities.md`) and never
## changes when a card is added, so she finds a card where it was.

const STRUCTURE_REPEAT := "repeat"
const STRUCTURE_UNTIL_STUCK := "until_stuck"
const STRUCTURE_OTHERWISE := "otherwise"

const SECTION_AROUND_ME := "around_me"
const SECTION_MEMORY := "memory"
const SECTION_FACING := "facing"
const SECTION_MOVE := "move"
const SECTION_MARKS := "marks"
const SECTION_CHANCE := "chance"
const SECTION_LOOPS := "loops"
const SECTION_JOINS := "joins"
## Each section's heading, in her words.
const SECTION_WORDS := {
	SECTION_AROUND_ME: "Around me",
	SECTION_FACING: "Facing",
	SECTION_MEMORY: "Memory",
	SECTION_MOVE: "Move",
	SECTION_MARKS: "Marks",
	SECTION_CHANCE: "Chance",
	SECTION_LOOPS: "Loops",
	SECTION_JOINS: "Joins",
}
## Each tab's word: the drawer for that role.
const ROLE_WORDS := {
	Card.ROLE_WHEN: "When",
	Card.ROLE_DO: "Do",
	Card.ROLE_STRUCTURE: "Repeat & join",
}

## One sentence per card: what it does, shown before it is placed (`ADR-0043` point 3,
## `ADR-0044` point 1). Plain words; the card's own words say the rest.
const SENTENCES := {
	Rule.CONDITION_ONE_WAY_ON: "Only one way goes on from here, not counting the way back.",
	Rule.CONDITION_DEAD_END: "No way goes on from here: only the way back.",
	Rule.CONDITION_LEADS_NOWHERE: "At most one way out of this tile is open and not chalked.",
	Rule.CONDITION_AT_CROSSROADS: "Two or more ways go on from here.",
	Rule.CONDITION_EXIT_NEXT_TO_ME: "The exit is on a tile right next to me.",
	Rule.CONDITION_WALL_AHEAD: "A wall, the edge or chalk is in front of me.",
	Rule.CONDITION_WALL_LEFT: "A wall, the edge or chalk is on my left.",
	Rule.CONDITION_WALL_RIGHT: "A wall, the edge or chalk is on my right.",
	Rule.CONDITION_BEEN_HERE: "I have stood on this tile before.",
	Rule.CONDITION_EXIT_KNOWN: "My lamp has shown me the exit: it is on my map.",
	Rule.ACTION_TAKE_THAT_WAY: "Walk the one way on.",
	Rule.ACTION_TURN_BACK: "Walk back the way I came.",
	Rule.ACTION_STEP: "One step the way I face. A wall there makes a bump.",
	Rule.ACTION_TURN_LEFT: "Turn a quarter to the left, without moving.",
	Rule.ACTION_TURN_RIGHT: "Turn a quarter to the right, without moving.",
	Rule.ACTION_STEP_TO_EXIT: "Step onto the exit next to me.",
	Rule.ACTION_HEAD_FOR_EXIT:
	"One step towards the exit, the shortest way I know. Chalk counts as a wall.",
	Rule.ACTION_CHALK_HERE: "Mark this tile with chalk. Chalk counts as a wall.",
	Rule.ACTION_PICK_A_WAY: "Walk one of the ways on. With two or more, the dice choose.",
	STRUCTURE_REPEAT: "Run this block's rules a number of times.",
	STRUCTURE_UNTIL_STUCK: "Run this block's rules again and again, until a round changes nothing.",
	STRUCTURE_OTHERWISE: "Check this rule only if the rule above it said no.",
}
## One sentence per section, under its heading: the owner did not know what "Memory" meant.
const SECTION_SENTENCES := {
	SECTION_AROUND_ME: "What the tiles next to me are like.",
	SECTION_FACING: "What is in front of me, and on my left and right.",
	SECTION_MEMORY: "Where I have been, and what my lamp has shown me.",
	SECTION_MOVE: "Ways to walk and turn.",
	SECTION_MARKS: "Chalk I leave behind.",
	SECTION_CHANCE: "Let the dice choose.",
	SECTION_LOOPS: "Run rules more than once.",
	SECTION_JOINS: "Join a rule to the one above.",
}
## How a block runs, in words and a sentence (`ADR-0044`), by `RuleBlock.RUNS`.
const RUNS_WORDS := {
	RuleBlock.RUNS_ONCE: "Once",
	RuleBlock.RUNS_TIMES: "Repeat N times",
	RuleBlock.RUNS_UNTIL_STUCK: "Repeat until stuck",
}
const RUNS_SENTENCES := {
	RuleBlock.RUNS_ONCE: "Run this block's rules one time, top to bottom.",
	RuleBlock.RUNS_TIMES: "Run this block's rules a number of times.",
	RuleBlock.RUNS_UNTIL_STUCK:
	"Run this block's rules again and again, until a round changes nothing.",
}
const ON_OFF_SENTENCE := "On: Go checks this rule. Off: Go skips it."

## Every card as [key, role, section, words], in drawer order.
const CARDS := [
	[Rule.CONDITION_ONE_WAY_ON, Card.ROLE_WHEN, SECTION_AROUND_ME, "one way on"],
	[Rule.CONDITION_DEAD_END, Card.ROLE_WHEN, SECTION_AROUND_ME, "dead end"],
	[Rule.CONDITION_LEADS_NOWHERE, Card.ROLE_WHEN, SECTION_AROUND_ME, "leads nowhere"],
	[Rule.CONDITION_AT_CROSSROADS, Card.ROLE_WHEN, SECTION_AROUND_ME, "crossroads"],
	[Rule.CONDITION_EXIT_NEXT_TO_ME, Card.ROLE_WHEN, SECTION_AROUND_ME, "exit next to me"],
	[Rule.CONDITION_WALL_AHEAD, Card.ROLE_WHEN, SECTION_FACING, "wall ahead"],
	[Rule.CONDITION_WALL_LEFT, Card.ROLE_WHEN, SECTION_FACING, "wall on my left"],
	[Rule.CONDITION_WALL_RIGHT, Card.ROLE_WHEN, SECTION_FACING, "wall on my right"],
	[Rule.CONDITION_BEEN_HERE, Card.ROLE_WHEN, SECTION_MEMORY, "been here"],
	[Rule.CONDITION_EXIT_KNOWN, Card.ROLE_WHEN, SECTION_MEMORY, "exit known"],
	[Rule.ACTION_TAKE_THAT_WAY, Card.ROLE_DO, SECTION_MOVE, "take it"],
	[Rule.ACTION_TURN_BACK, Card.ROLE_DO, SECTION_MOVE, "turn back"],
	[Rule.ACTION_STEP, Card.ROLE_DO, SECTION_MOVE, "step"],
	[Rule.ACTION_TURN_LEFT, Card.ROLE_DO, SECTION_MOVE, "turn left"],
	[Rule.ACTION_TURN_RIGHT, Card.ROLE_DO, SECTION_MOVE, "turn right"],
	[Rule.ACTION_STEP_TO_EXIT, Card.ROLE_DO, SECTION_MOVE, "step to the exit"],
	[Rule.ACTION_HEAD_FOR_EXIT, Card.ROLE_DO, SECTION_MOVE, "head for the exit"],
	[Rule.ACTION_CHALK_HERE, Card.ROLE_DO, SECTION_MARKS, "chalk it"],
	[Rule.ACTION_PICK_A_WAY, Card.ROLE_DO, SECTION_CHANCE, "pick a way"],
	[STRUCTURE_REPEAT, Card.ROLE_STRUCTURE, SECTION_LOOPS, "repeat"],
	[STRUCTURE_UNTIL_STUCK, Card.ROLE_STRUCTURE, SECTION_LOOPS, "until stuck"],
	[STRUCTURE_OTHERWISE, Card.ROLE_STRUCTURE, SECTION_JOINS, "otherwise"],
]

var _cards: Array[Card] = []
var _by_key := {}


func _init() -> void:
	for spec in CARDS:
		var card := Card.new(spec[0], spec[1], spec[2], spec[3])
		assert(not _by_key.has(card.key), "Card %s is listed twice" % card.key)
		_cards.append(card)
		_by_key[card.key] = card


## Every card, in drawer order.
func all() -> Array[Card]:
	return _cards.duplicate()


## The cards of one drawer, in order.
func for_role(role: String) -> Array[Card]:
	var cards: Array[Card] = []
	for card in _cards:
		if card.role == role:
			cards.append(card)
	return cards


## The sections of one drawer, in the order their first card comes.
func sections_for(role: String) -> Array[String]:
	var sections: Array[String] = []
	for card in for_role(role):
		if not sections.has(card.section):
			sections.append(card.section)
	return sections


## Whether a card called `key` exists.
func has(key: String) -> bool:
	return _by_key.has(key)


## The card called `key`. Asking for a card that does not exist is a programmer error.
func card(key: String) -> Card:
	assert(_by_key.has(key), "No card %s" % key)
	return _by_key[key]


## The sentence that explains card `key`.
func sentence(key: String) -> String:
	assert(SENTENCES.has(key), "Card %s has no sentence" % key)
	return SENTENCES[key]


## Her words for card `key`; "?" for an empty half (`Rule.EMPTY`).
func words(key: String) -> String:
	if key == Rule.EMPTY:
		return "?"
	return card(key).words
