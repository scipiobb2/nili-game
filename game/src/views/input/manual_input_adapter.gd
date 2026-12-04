extends Node
class_name ManualInputAdapter
## Turns key presses into move attempts. Holding a move key repeats the move at a steady
## pace (the owner's E1 feedback, 2026-12-03): one move on the press, then after
## `repeat_delay`, one every `repeat_interval`. The operating system's own key repeat is
## ignored, so the pace is the same on every machine.

signal move_attempted(direction: Vector2i)
signal restart_requested

const _ACTION_TO_DIRECTION := {
	"move_up": Vector2i(0, -1),
	"move_down": Vector2i(0, 1),
	"move_left": Vector2i(-1, 0),
	"move_right": Vector2i(1, 0),
}

## Seconds before a held key starts repeating, and between repeats (`config/controls.tres`).
@export var repeat_delay: float = 0.25
@export var repeat_interval: float = 0.09

var _held_action := ""
var _held_for := 0.0
var _repeats_sent := 0


func _ready() -> void:
	var config: ControlsConfig = load("res://src/config/controls.tres")
	if config != null:
		repeat_delay = config.move_repeat_delay
		repeat_interval = config.move_repeat_interval


func _unhandled_input(event: InputEvent):
	if not (event is InputEventKey) or event.echo:
		return

	if not event.pressed:
		if _held_action != "" and event.is_action_released(_held_action):
			_held_action = ""
		return

	if event.is_action_pressed("restart"):
		restart_requested.emit()
		_mark_as_handled()
		return

	for action in _ACTION_TO_DIRECTION.keys():
		if event.is_action_pressed(action):
			move_attempted.emit(_ACTION_TO_DIRECTION[action])
			_held_action = action
			_held_for = 0.0
			_repeats_sent = 0
			_mark_as_handled()
			return


func _process(delta: float) -> void:
	tick_repeat(delta)


## Advances the hold timer and emits repeats that fall due. Public so tests drive time.
##
## Args:
##     delta: Seconds since the last tick.
func tick_repeat(delta: float) -> void:
	if _held_action == "":
		return
	_held_for += delta
	if _held_for < repeat_delay:
		return
	# The first repeat falls at the delay, then one per interval after it.
	# A small tolerance keeps float rounding (0.2 + 0.05 + 0.1 < 0.35) from dropping a repeat.
	const TOLERANCE := 0.000001
	var due := int(floor((_held_for - repeat_delay) / repeat_interval + TOLERANCE)) + 1
	while _repeats_sent < due:
		_repeats_sent += 1
		move_attempted.emit(_ACTION_TO_DIRECTION[_held_action])


func _mark_as_handled():
	if get_viewport():
		get_viewport().set_input_as_handled()
