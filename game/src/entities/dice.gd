extends RefCounted
class_name Dice
## The hero's dice for "pick a way" (`ADR-0040`, block 4.22): a seeded xorshift32 generator.
## The hero library's `hero_body.Dice` is the same generator in Python, line for line, so
## the game and both libraries make the same picks from the same seed (core-rule 9).
## Godot's own generator cannot be reproduced in Python, hence these few lines by hand.
##
## A value: a roll returns a new state in this object, but nothing outside it changes.

## xorshift32 never leaves a zero state, so seed 0 starts from this fixed word instead.
const ZERO_SEED_STATE := 2463534242
const WORD_MASK := 0xFFFFFFFF

var _state: int


func _init(seed: int = 0) -> void:
	_state = seed & WORD_MASK
	if _state == 0:
		_state = ZERO_SEED_STATE


## One roll: a whole number from 0 to `sides` - 1.
##
## Args:
##     sides: How many outcomes, at least 2.
## Returns:
##     The outcome.
func roll(sides: int) -> int:
	assert(sides >= 2, "A roll needs at least two sides")
	var x := _state
	x ^= (x << 13) & WORD_MASK
	x ^= x >> 17
	x ^= (x << 5) & WORD_MASK
	_state = x
	return _state % sides
