---
title: Telemetry, the event list and its rules
type: design
status: active
date_added: 2026-12-02
source: _meta/archive/2026-01-sprint-era/docs/event_schema.md (ingested 2026-12-02)
---

# Telemetry

What the game records, in what shape, and the rules for changing it. Why it exists and its
guardrails are `ADR-0003`; where the events come from is `_meta/architecture.md`, The event
log. Built so far: the local sink (`game/src/data/telemetry_sink.gd`), writing one file per
session to `user://telemetry/`.

## What it must answer

From `ADR-0003`: which programs children build, where they get stuck, and which ideas land.
Also: enough of each run to replay a bug. An event earns its place if it helps one of
those; nothing is recorded "just in case" for a public product.

## Rules

1. **No names, no free text, no fingerprints.** No names, emails, addresses, photos, voice,
   or text typed by the player. No raw user-agent strings or device-derived values.
2. **Random IDs only,** made by the game, never derived from the device.
3. **Never changes the game, never blocks it.** Sending is best effort; a lost event is a
   debug line, not an error the player sees (core-rule 10).
4. **Built from the deterministic run.** Run events come from the core's event stream:
   the same stream feeds replay and golden tests. The core does not read a clock, so the
   sink adds the timing field `t_ms` when it writes an event (core-rule 9).
5. **Room for consent.** Every event carries `telemetry_enabled`, and `consent_version` is
   reserved, so an on/off switch and a consent screen can come later without a schema
   change. Before any public release, children's privacy law (such as COPPA) is checked
   against this list (`ADR-0003`, Open).
6. **One place emits.** A single telemetry service enforces allowed fields, allowed enum
   values and a payload size limit.

## Identifiers

| Field | Lives for | Meaning |
|---|---|---|
| `player_id` | the install | Random UUID stored locally; changes only on "reset all data" |
| `session_id` | one launch | Groups the events of one play session |
| `attempt_id` | one level attempt | New on every level start or restart |
| `event_id` | one event | For removing duplicates |

If profiles arrive (several children on one device), `player_id` becomes the active
profile's id and a separate `install_id` is added.

## The envelope, on every event

| Field | Type | Notes |
|---|---|---|
| `event_name` | string | e.g. `manual_move` |
| `event_id` | UUID | |
| `schema_version` | int | Starts at 1; bumped only for a breaking change |
| `t_ms` | int | Milliseconds since `session_start`, from a steady clock, never wall-clock time. Added by the sink |
| `player_id`, `session_id` | UUID | |
| `app_version` | string | From the release tag (`deploy-web.yml` sets `config/version`); `dev` for a local build |
| `platform` | string | `web` or `desktop` |
| `telemetry_enabled` | bool | |
| `consent_version` | string | Empty until a consent screen exists |

Optional, for debugging: `build_sha` (short commit), `content_version` (level pack),
`locale` (coarse language code).

## Events

### Session

| Event | When | Fields |
|---|---|---|
| `session_start` | The game starts | `cold_start` (bool) |
| `session_end` | Quit or close, best effort | `reason`: `quit`, `crash`, `background`, `unknown` |

### Level attempt

| Event | When | Fields |
|---|---|---|
| `level_start` | A level begins or restarts | `level_id`, `attempt_id`, `entry`: `select`, `restart`, `next`; for a generated maze `maze_seed`, `maze_cols` and `maze_rows` (its size, which the maze lab can change; from 2026-12-19), `maze_version` (the version of the maze settings in `config/maze.tres`, `MazeConfig.generator_version`; from 2026-12-19), and `maze_difficulty` when it has one (`ADR-0036`): with the level file and the maze settings of that version, they rebuild the maze; no `maze_difficulty` means the old maze (`-1`), and no size means the level file's |
| `level_win` | The hero reaches the goal | `level_id`, `attempt_id`, `steps_taken`, `attempt_elapsed_ms` |
| `bear_scored` | The bear's walk ends and the route is scored (`ADR-0033`) | `level_id`, `attempt_id`, `stars` (1 to 3), `cuts`, `bear_cost`, `best_steps`; numbers and IDs only |
| `level_fail` | An attempt ends without a win | `level_id`, `attempt_id`, `attempt_elapsed_ms`, `reason`: `restart`, `quit`, `blocked_cap`, `other` (also when the maze lab remakes the maze under an unfinished attempt, from 2026-12-19) |

### Manual moves (high volume)

| Event | When | Fields |
|---|---|---|
| `manual_move` | Every arrow-key move attempt | `level_id`, `attempt_id`, `sequence_index`, `direction`: `up`, `down`, `left`, `right`; `outcome`: `moved`, `blocked`; `position_before` and `position_after` as `{x, y}`; `blocked_reason`: `wall`, `bounds`, `rule`, `unknown` |

| `auto_move` | Every move a rule makes during a Go (`ADR-0013`), with no key press; never a move of the editor's Test tab (Test runs, below) | The same fields as `manual_move` |

Since block 4.1k the core's stream also holds `rule_checked` events (one per rule checked
during a Go, `ADR-0015`), and a rule's `move` and `chalk_marked` events carry the rule's
number in `rule`. `auto_move` is still sent as above; what is not sent is the
`rule_checked` events and the `rule` field: no question in "What it must answer" needs
them yet. Adding them is a change to this list. The same holds for `pass_started` (one per
pass of a loop run, `ADR-0021`, `ADR-0024`) `loop_limit_reached` (a "repeat until
stuck" run stopped at the round limit, `ADR-0024`), `block_started` (a block of the program begins, `ADR-0044`) and `rule_skipped` (a rule in an
"otherwise" chain not checked, `ADR-0025`). The hero's map events, `map_grew` and
`reach_changed` (block 4.32, `ADR-0047`), are not sent either: the local run log replays the
map exactly, and telemetry gains them only for a named learning question.

Both positions are sent so a run can be rebuilt even when an event is lost.
In the core's event stream both are `move` events; the field `source` (`manual` or `auto`)
tells them apart, and the sink names them.
`blocked_reason` maps from the code's `MoveResult.BlockReason`: `WALL` is `wall`,
`OUT_OF_BOUNDS` is `bounds`; `INVALID_DIRECTION` (an offset that is not one step, a
programming error player input cannot cause) is `unknown`. `rule` is reserved for later
blocking rules.

### Program runs (to define with Phase 3 and the recorder)

The source predates the recorder. The core's event stream already names what a run holds:
the program as it was when Go was pressed, each step, each blocked move, each sign read,
and the result (`_meta/architecture.md`). Their telemetry events and fields are defined
when Phase 3 builds the stream, and added here.

### Candidates from the old backlog

Event names the old stories proposed. None is adopted yet; each is checked against "What
it must answer" when its feature is built. Recorder: `record_mode_enter`,
`queue_step_added`, `queue_step_removed`, `queue_cleared`, `program_run_start`,
`program_run_stop`, `program_run_complete`, `program_run_step_limit_hit`. Debugging:
`execution_failed_wall`, `debug_step`, `replay_start`, `replay_end`. Editing and loops:
`queue_step_reordered`, `queue_step_inserted`, `repeat_added`, `repeat_limit_hit`. Signs:
`sign_read`, `read_nothing`, `if_evaluated`. Levels and progress: `level_loaded`,
`level_load_error`, `level_select_open`, `level_locked_clicked`, `progress_reset`,
`tutorial_hint_used`. Settings: `settings_changed`, `telemetry_enabled`,
`telemetry_disabled`. Generation: `maze_generated`, `maze_generation_failed`.

### Rules (experiments E2, E3)

| Event | When | Fields |
|---|---|---|
| `rules_changed` | The player switches, edits, adds, removes or reorders a rule, or changes a loop card or an "otherwise" switch; from block 4.21e, any change to what runs, block edits, loading a saved program and undo included (`ADR-0044`) | `rules`: the rules that run, in order (switched on and finished; a rule with an empty half is left out, `ADR-0041`), as `condition->action` names from the fixed lists; `otherwise`: for each of them, whether it continues a chain (`ADR-0025`); `loop`: `none`, `repeat` or `until_stuck`; `repeat_count`: N for Repeat ×N, else 0 (push review, 2026-12-08). From block 4.21e (`ADR-0044`), `blocks`, on every event from that build and absent only in older records: one entry per block of the program, its `runs` (`once`, `times`, `until_stuck`), `count` (N or 0) and `rules` (how many of the rules that run are in it), all describing what runs once locks apply; with two or more blocks `loop` is `blocks` and `repeat_count` 0, with one both keep their meaning. A record over the sink's size limit is still dropped, never the program |
| `log_cell_opened` | The player taps a cell in the log strip to see its details (`ADR-0027`, block 4.1p) | `kind`: `move`, `bump`, `chalk`, `goal`, `go`, `turn_left` or `turn_right` (block 4.25); `cause`: `key`, `rule` or `none`. Nothing else: no rule content, no position |

### Errors

| Event | When | Fields |
|---|---|---|
| `error` | A handled, non-fatal error | `code` and `context` from fixed lists; `details` only from allowed fields |
| `crash` | Once crash reporting exists | Defined then; no personal data, no free text |

## Example measures

- **Time to first win:** first `level_win.t_ms` minus first `level_start.t_ms` for a level.
- **Completion rate:** `level_win` count over `level_start` count, per level.
- **Bump rate:** blocked `manual_move` events over all `manual_move` events, per level or
  attempt.

## Changing the schema

- Prefer adding new optional fields.
- Never rename an event. If its meaning changes, add a new event name.
- Never reuse an enum value with a different meaning.
- A breaking change bumps `schema_version`, and both versions are read during the move.

## Test runs (`ADR-0045`)

The editor screen's Test tab runs the program on a play of its own. No telemetry event
records it: no `level_start`, move, `level_win` or `level_fail`. It never starts, ends or
changes the maze's attempt. Edits made on the screen still send `rules_changed`. Since
2026-12-20 a test run has a run log of its own (Run logs, below), its header marked
`"context": "editor_test"`, naming the maze it ran on.

## Run logs (block 4.29)

Apart from telemetry, the game keeps one local file per run, `user://runs/run-<id>.jsonl`,
named by the short id the maze lab shows, so the owner can point at a run. It holds the
maze's level, seed, size and difficulty, the program as the Code view prints it, and the
run's core events. It is never sent and is not telemetry (`ADR-0003`); it holds no free
text and nothing about the player.
