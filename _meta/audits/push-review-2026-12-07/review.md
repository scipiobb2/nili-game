# Push review, 2026-12-07

**Status:** closed. Pushed `0889c4b..3689a6b` on 2026-12-07 with the owner's yes ("push
as recommended"), without a third review. Run 1: six findings, fixed.
Run 2 (follow-up on the fixes and block 4.1u): seven findings, fixed; its partial verdict
on run 1's finding 3 is its finding 4.

## Run 1: the commits since the last push (`0889c4b..4078e1a`)

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `acceptance`. Codex session
  `01a2537a-2cc0-77a1-807b-af13ecc55e8b`. Evidence in `run-1/`.
- Attached: `log.txt` and the diff split by area under the 65,536-byte read limit
  (`diff-views-core`, `diff-tests`, `diff-governance`, `diff-design`). Review evidence
  under `_meta/audits/` was left out of the diff and checked for privacy only.
- Brief: `brief.txt`. The target was announced only after launch, in the chat; noted
  here as a slip against `~/.claude/CLAUDE.md` § Independent governance reviews.
- Codex: no core nondeterminism; no player data in the changes or the 31 audit files.

| # | Finding | Disposition |
|---|---|---|
| 1 | Esc empties the queue but a held Space refills it | Fixed: Esc stops the hold first; new test holds Space through Esc |
| 2 | The lock test compares `to_python()`, which hides switched-off rules | Fixed: compares every rule's condition, action, switch and order, and the Repeat count, across seven attempted edits |
| 3 | The Enter test uses a fixed level, so replaying the same maze passes | Fixed: new campaign test asserts the level index moves to the next maze |
| 4 | The arrow test calls `step_selection` directly | Fixed: real key events through the focused list in the scene tree, checked after every key (Godot's own list selects a range on Shift+Down, which hid a missing handler when only the end state was checked) |
| 5 | The reorder tests accept a swap | Fixed: full order asserted after moves both ways and after a drop |
| 6 | No repeatable visual check for the tray, tap and drag; the screen map still listed menus | Fixed: `play_check_editor_driver.gd`, `play-check-editor.md`, record `records/2026-12-07-editor.md`; `game-screen-map.md` updated |

Each fix's test failed on a planted break and passed once restored (the arrow test only
after it checked every key). The run listed one further failing test,
`test_the_bear_signals_each_step_before_and_after_it`: a reporting artifact, since GUT
repeats the failures in a summary after its last test, which is that one; corrected
during run 2's fixes. Found while
making the visual check and fixed: an empty loop frame in the Code view, and the map
help not naming the keys.

## Run 2: focused follow-up (`4078e1a..c2428c5`)

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high`
  (configured). The pin moved from `gpt-6.1-sol` between runs 1 and 2, by `~/.claude`
  commit `b7bf0de`; the tool checked the run against the new pin. Kind `acceptance`.
  Codex session `01a25386-70f6-7e00-97c5-5a3b9457dcc2`. Evidence in `run-2/`; brief
  `followup-brief.txt`; attached `followup-log.txt` and two diff parts.
- Run 1's findings: 1, 2, 4, 5, 6 fixed; 3 partly (below, finding 4).

| # | Finding | Disposition |
|---|---|---|
| 1 | Esc cannot stop a Repeat started with the Go button while editing | Fixed: Esc is handled before the edit-mode check; test through the Go button |
| 2 | Clearing the rule book mid-Repeat crashes the next pass | Fixed: a new or cleared book ends the loop; test clears and replaces the book |
| 3 | A Repeat with no rule on finishes in one frame, unseen and unstoppable | Fixed: each pass start is a playback step; test stops a 20-pass empty loop after pass 1 |
| 4 | The next-maze test passes if the old maze stays on screen | Fixed: it checks the built world against the second level |
| 5 | The Repeat line counts up; the curriculum says it counts down; Code view shows no progress | Fixed: "left: 2" on the line and as a comment on the `for` line |
| 6 | The playback test checks core events, not the screen | Fixed: a timed test records the line on each pass and checks the hero and the strip against the core |
| 7 | The Repeat tests bypass the buttons | Fixed: a test presses "+ Repeat", "+", "-" and "Remove"; the visual driver clicks them |

Each fix's test failed on a planted break (six planted together) and passed once
restored. The editor play check matched on every line in two runs.
