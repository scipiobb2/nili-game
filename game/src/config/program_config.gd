extends Resource
class_name ProgramConfig
## Limits on the player's program. Values live in `config/program.tres`.

## The most rounds a "repeat until stuck" loop may run before the game stops it with a
## note (`ADR-0024`).
@export var round_limit: int = 30
