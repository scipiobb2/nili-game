# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-20
- **Session:** 8 closed (2026-12-19 and 2026-12-20). Next is session 9.
- **Working mode:** backlog mode (`_meta/vector-protocol.md`, Two shortcuts) and the
  capabilities roadmap `ADR-0040`. Pushes, money and anything hard to undo still stop.

## What is live

- Blocks 4.21d to 4.21g (`ADR-0044`, `ADR-0045`): the editor screen, the program as repeat
  blocks (`RuleBlock`), saved programs (`ProgramLibrary`, file version 2), the Test tab
  (`TestMaze`: Go, Step, Stop, Restart, New maze, speed, its own run log in
  `runs/editor_test/` with "Test run: <id>"), name and "Save" in the top bar, one layout,
  "Program: <name>" and "Switch" on the panel. The old in-column editor is removed.
- Tests: `./game/run_tests.sh` (363, plus the Python check over 33 stored runs).
- Reviews: `_meta/audits/design-batch-review-2026-12-19-d/`, `-2026-12-20/`, and push
  reviews `push-review-2026-12-20/`, `-b/`, `-c/`, all dispositioned. The last commit
  (`-c`'s fixes) is unreviewed: the next push review starts there.
- `run_tests.sh` now also parses every play-check driver.

## Waiting on the owner

- **Play the editor screen** (U17), and run the editor play check with the game window in
  front: its Test, Step and Switch steps are written, not yet run
  (`game/tests/visual/play-check-editor.md`; the driver waits 30 s for the window).
- **Is the lamp the game's normal mode?** Blocks 4.20 and 4.26 wait on it (plan, Open
  decisions). Play the maze lab's lamp first (4.12).
- Review the plan's "Taken on recommendation" list (`ADR-0044` points 3 to 16, `ADR-0045`
  details). Art and sound sources (4.4). Her first playtest (4.1b) waits.

## Recommended next

The owner's play of the editor screen and its play check, then fixes from it. After that:
4.30 (programs at scale), and 4.20 and 4.26 once the lamp is decided. The owner's earlier
notes in the plan: the previous run's id (4.29) and "go back once from a visited tile"
(4.20).
