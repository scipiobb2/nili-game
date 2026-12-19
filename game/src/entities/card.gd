extends RefCounted
class_name Card
## One card of the editor's card box (`ADR-0041`): what it is called in code, which half of
## a rule or which part of the program it goes in, the drawer section it sits in, and its
## words. A value: set once in `_init`.

## Where a card goes: a rule's WHEN half, its DO half, or round and between rules.
const ROLE_WHEN := "when"
const ROLE_DO := "do"
const ROLE_STRUCTURE := "structure"
const ROLES: Array[String] = [ROLE_WHEN, ROLE_DO, ROLE_STRUCTURE]

## The card's name in code: a condition or action of `Rule`, or a structure key.
var key: String
var role: String
## The drawer section it sits in (`CardCatalogue.SECTION_WORDS`).
var section: String
## Her words for it (`design/capabilities.md`, "In her words").
var words: String


func _init(card_key: String, card_role: String, card_section: String, card_words: String) -> void:
	assert(ROLES.has(card_role), "Unknown card role %s" % card_role)
	key = card_key
	role = card_role
	section = card_section
	words = card_words
