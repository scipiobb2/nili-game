extends Resource
class_name ControlsConfig
## Feel tunables for controls and the bear's replay. Values live in `config/controls.tres`.

## Holding a move key: wait this long, then repeat the move every interval (seconds).
@export var move_repeat_delay: float = 0.25
@export var move_repeat_interval: float = 0.09
## During a Go: how long the pointer stays on each rule, and each move a rule makes takes
## (`ADR-0015`).
@export var rule_seconds_per_step: float = 0.35
## The bear's time per action at 1x speed, and the speeds the player can choose.
@export var bear_seconds_per_action: float = 0.15
@export var bear_speeds: Array[float] = [0.5, 1.0, 2.0, 4.0, 8.0]
