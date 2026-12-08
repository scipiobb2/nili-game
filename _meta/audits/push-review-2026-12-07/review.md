# Push review, 2026-12-07

**Status:** open. Run 1's six findings are fixed; a focused follow-up on the fixes and on
block 4.1u (committed after run 1's snapshot) comes next.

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
after it checked every key). Under the five breaks planted together one further test
failed, `test_the_bear_signals_each_step_before_and_after_it`; it passes on the clean
suite (two runs, 127 of 127), and which break caused it was not traced. Found while
making the visual check and fixed: an empty loop frame in the Code view, and the map
help not naming the keys.
