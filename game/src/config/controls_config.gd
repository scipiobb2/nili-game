extends Resource
class_name ControlsConfig
## Feel tunables for controls and the bear's replay. Values live in `config/controls.tres`.

## Holding a move key: wait this long, then repeat the move every interval (seconds).
@export var move_repeat_delay: float = 0.25
@export var move_repeat_interval: float = 0.09
## The hero's time per tile when the reflex walks it.
@export var auto_seconds_per_tile: float = 0.05
## The bear's time per action at 1x speed, and the speeds the player can choose.
@export var bear_seconds_per_action: float = 0.15
@export var bear_speeds: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0]
