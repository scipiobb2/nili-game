extends RefCounted
class_name HoldRepeat
## The timer behind a held key: one action on the press, then after a delay one every
## interval. Shared by the move keys and Space, so every held key keeps the same pace
## on every machine (the operating system's own key repeat is ignored).

var _held := false
var _held_for := 0.0
var _repeats_sent := 0


## Starts a new hold. The press itself is the caller's first action.
func start() -> void:
	_held = true
	_held_for = 0.0
	_repeats_sent = 0


func stop() -> void:
	_held = false


func is_held() -> bool:
	return _held


## Advances the hold and says how many repeats fell due in this tick.
##
## Args:
##     delta: Seconds since the last tick.
##     delay: Seconds from the press to the first repeat.
##     interval: Seconds between repeats after the first.
##
## Returns:
##     The number of repeats to act on now; 0 when not held.
func tick(delta: float, delay: float, interval: float) -> int:
	if not _held:
		return 0
	_held_for += delta
	if _held_for < delay:
		return 0
	# The first repeat falls at the delay, then one per interval after it.
	# A small tolerance keeps float rounding (0.2 + 0.05 + 0.1 < 0.35) from dropping a repeat.
	const TOLERANCE := 0.000001
	var due := int(floor((_held_for - delay) / interval + TOLERANCE)) + 1
	var new_repeats := due - _repeats_sent
	_repeats_sent = due
	return maxi(new_repeats, 0)
