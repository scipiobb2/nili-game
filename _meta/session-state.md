# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-19
- **Session:** 7 closed (2026-12-19). Next is session 8.
- **Working mode:** backlog mode (`_meta/vector-protocol.md`, Two shortcuts) and the
  capabilities roadmap `ADR-0040`. Pushes, money and anything hard to undo still stop.

## What is live

- Built in session 7: the rule editor at scale (4.21a, 4.21b; `ADR-0041`), capabilities
  4.22 random choice, 4.23 breadcrumbs, 4.24 the exit next to me, 4.25 facing and turns
  (`ADR-0042`); the round limit raised to 500 (4.28); a log per run, named by the id in
  the maze lab (4.29, `user://runs/`); the program kept between launches
  (`user://programs/current.json`).
- The owner played the editor and found it hard to use: the redesign is decided in
  `ADR-0043` (its own screen, slot first, explanations, on/off in words, repeat blocks
  one after another). The chalk order stays a puzzle (the owner's answer).
- Tests: `./game/run_tests.sh` (328, plus the hero library's Python check over 28 stored
  runs). Play checks: `play-check-editor.md`, `play-check-rules.md`,
  `play-check-random.md`, `play-check-maze.md`; records dated 2026-12-19.
- 19 commits from `093d301` are local, not pushed. The Codex push review covered up to
  `0852354` (`_meta/audits/push-review-2026-12-19-b/`, 20 findings, all fixed); the
  commits after it (4.28, 4.29, the program store, records) are not reviewed yet.

## Waiting on the owner

- **The push:** a yes for `093d301..HEAD` (core-rule 7), after a short Codex review of
  the commits since `0852354`.
- **Is the lamp the game's normal mode?** Blocks 4.20 and 4.26 wait on it (plan, Open
  decisions, with a recommendation). Play the maze lab's lamp first (4.12).
- Review the plan's "Taken on recommendation" list (`ADR-0041`, `ADR-0042`, the 4.21b
  split, details of 4.23 and 4.24). Art and sound sources (4.4). Her first playtest
  (4.1b) waits until the game is more mature.

## Recommended next

**Block 4.21d, at once, without asking again** (the owner, 2026-12-19): `/design` the
editor screen from `ADR-0043`, including where named programs are saved and loaded;
Codex design review; then build 4.21e (screen and repeat blocks; `ProgramStore` version
2) and 4.21f (test maze). Before a push, the short review above. Later: 4.30 (programs at
scale: save, load, analyse), 4.20 and 4.26 after the lamp decision.
