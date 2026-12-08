# Push review, 2026-12-08

**Status:** open. Run 1's ten findings are fixed; a focused follow-up on the fixes and on
block 4.1y (committed after run 1's snapshot) comes next.

## Run 1: the commits since the last push (`3689a6b..737994f`)

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high`
  (configured; applied effort is not independently reported). Kind `acceptance`. Codex
  session `01a257f2-047a-78d2-8ee4-725b757b8db6`. Evidence in `run-1/`; brief `brief.txt`;
  attached `log.txt` and two diff parts.
- Codex: no determinism or player-privacy violation, audit evidence included.

| # | Finding | Disposition |
|---|---|---|
| 1 | A waiting Go wipes the round-limit note | Fixed: hitting the round limit drops the waiting Gos, so the note stays and control returns; test with one Go waiting |
| 2 | A flipped chained card's back says `if`, the Code view `elif` | Fixed: `Rule.to_python(chained)` is the one formatter for both; test |
| 3 | A Go started in the editor shows no checks, skips or round count | Fixed: edit cards show the checks; the preview carries the notes and count; test |
| 4 | `rules_changed` telemetry misses "otherwise" and the loop card | Fixed: fields `otherwise`, `loop`, `repeat_count`, all from fixed lists, added to the sink's allowlist and `design/telemetry.md`; test |
| 5 | The round-limit test injects the event instead of running the wiring | Fixed: a ring level through the Go button, with the config limit checked, then a small limit and the exact note |
| 6 | A switched-off rule can show an "otherwise" tag | Fixed: `continues_chain` needs the rule on; its switch is kept; test |
| 7 | `is_stuck()` is false after an ordinary Go that changed nothing | Fixed: tracks whether a pass ran; test |
| 8 | The lock test misses the "until stuck" switch | Fixed: tried while locked and compared |
| 9 | The chain test covers one skipped rule | Fixed: `if`, `elif`, `elif`, `if`: both skips, then the next check |
| 10 | The plan says "one rule per pass" for "otherwise" | Fixed: "per chain", the old wording marked superseded |

Also fixed in this round, from the owner's play of 2026-12-08: stepping down the map list
did not scroll it (at line 34 it still showed lines 6 to 20). Selecting in multi-select
mode does not move Godot's current line, so `ensure_current_is_visible` did nothing; the
list now scrolls to the stepped line. A test steps to line 80 of a list that shows fewer.

Each fix's test failed on a planted break (ten breaks, in two batches) and passed once
restored. Suite: 156. The editor play check refused to run (2 fps, window throttled); it
is due with the window visible.
