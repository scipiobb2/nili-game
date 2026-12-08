# Push review, 2026-12-08

**Status:** closed. Pushed `3689a6b..26a9ed9` on 2026-12-08 with the owner's yes ("push
as recommended"), without a third review. Run 1: ten
findings, fixed. Run 2 (follow-up on the fixes, block 4.1y and the scroll fix): nine
findings, fixed; its two partial verdicts on run 1 are its findings 1 and 3.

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

## Run 2: focused follow-up (`737994f..d242a39`)

- Target Codex, model `gpt-6.2-astra` (verified), effort `high` (configured). Kind
  `acceptance`. Codex session `01a257f8-f9e5-7820-bf57-c92b20790ec2`. Evidence in `run-2/`;
  brief `followup-brief.txt`; attached `followup-log.txt` and two diff parts.
- Run 1's findings: 2, 3, 4, 6 to 10 fixed; 1 and 5 partly (below, findings 1 and 3).

| # | Finding | Disposition |
|---|---|---|
| 1 | Held Space restarts a loop the round limit stopped | Fixed: the limit also ends the hold; test holds Space through the limit |
| 2 | Shift-click after stepping with the keys selects one line | Fixed: with a keyboard selection, the list handles Shift-click itself and stretches from the keys' line. Godot 4.7.2 has no `set_current` (checked in its class list), so the suggested fix was not available. Test; the scroll test also steps back up |
| 3 | The round-limit test sets the core and emits the signal directly | Fixed: the scene takes a `program_config` before it starts; the test supplies 5 and presses the real Go button |
| 4 | The no-rules hint stays after a rule is switched on | Fixed: cleared on the next rule change that leaves a rule on; test |
| 5 | A dropped-queue note replaces the no-rules hint | Fixed: both are shown; test |
| 6 | The Go-cell tests miss a rule that says no and a chalk-only Go | Fixed: exact strip checks for both |
| 7 | The editor playback test accepts any badge | Fixed: a chain under "until stuck" run from the editor: the skipped card, its pointer, `# skipped` and the round in the preview |
| 8 | The flipped-card test supplies `in_chain` itself | Fixed: it flips the card the panel built |
| 9 | Telemetry trusts rule names | Fixed: a name off the fixed lists drops the event; test |

Each fix's test failed on a planted break (ten breaks together) and passed once restored.
Suite: 161. Pushing without a third review is the owner's call: the review policy asks for
one focused follow-up, not an author and judge loop.
