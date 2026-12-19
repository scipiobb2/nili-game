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
	[Rule.ACTION_TAKE_THAT_WAY, Card.ROLE_DO, SECTION_MOVE, "take it"],
	[Rule.ACTION_TURN_BACK, Card.ROLE_DO, SECTION_MOVE, "turn back"],
	[Rule.ACTION_STEP, Card.ROLE_DO, SECTION_MOVE, "step"],
	[Rule.ACTION_TURN_LEFT, Card.ROLE_DO, SECTION_MOVE, "turn left"],
	[Rule.ACTION_TURN_RIGHT, Card.ROLE_DO, SECTION_MOVE, "turn right"],
	[Rule.ACTION_STEP_TO_EXIT, Card.ROLE_DO, SECTION_MOVE, "step to the exit"],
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


## The card called `key`. Asking for a card that does not exist is a programmer error.
func card(key: String) -> Card:
	assert(_by_key.has(key), "No card %s" % key)
	return _by_key[key]


## Her words for card `key`; "?" for an empty half (`Rule.EMPTY`).
func words(key: String) -> String:
	if key == Rule.EMPTY:
		return "?"
	return card(key).words
