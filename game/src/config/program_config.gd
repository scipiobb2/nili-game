extends Resource
class_name ProgramConfig
## Limits on the player's program. Values live in `config/program.tres`.

## The most rounds a "repeat until stuck" loop may run before the game stops it with a
## note (`ADR-0024`): only a safety net against a program that never ends; raised from
## 30 to 500 by the owner, 2026-12-19, as random walks and memory need more rounds.
@export var round_limit: int = 500
## How many run logs stay on the device, newest kept (block 4.29, `RunLog`).
@export var run_logs_kept: int = 200
## The most lines one run's log may hold, so a long run cannot fill the disk.
@export var run_log_max_lines: int = 20000

## How many edits the rule editor's undo keeps (`ADR-0041`).
@export var undo_limit: int = 20
