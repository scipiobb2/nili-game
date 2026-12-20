# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-19
- **Session:** 7 closed (2026-12-19). Next is session 8.
- **Working mode:** backlog mode (`_meta/vector-protocol.md`, Two shortcuts) and the
  capabilities roadmap `ADR-0040`. Pushes, money and anything hard to undo still stop.

## What is live

- Session 7, the owner away, all taken on recommendation and listed in the plan's
  "Taken on recommendation": the rule editor at scale designed (`design/rule-editor.md`,
  `ADR-0041`, two Codex design reviews) and built (4.21a card box, 4.21b count chip and
  "new" badges); capabilities 4.22 random choice, 4.23 breadcrumbs, 4.24 the exit next to
  me, 4.25 facing and turns (`ADR-0042`).
- Commits from `093d301` to HEAD are local, not pushed. The Codex push review ran on them
  (`_meta/audits/push-review-2026-12-19-b/`): 20 findings, all fixed and recorded.
- Tests: `./game/run_tests.sh` (324, plus the hero library's Python check over 28 stored
  runs). Play checks: `play-check-editor.md`, `play-check-rules.md`,
  `play-check-random.md` (the new cards, dice, crumbs, facing), records dated 2026-12-19.

## Waiting on the owner

- **The push:** say yes to push from `093d301` to HEAD (core-rule 7). The push review
  covered up to `0852354`; the later commits (records, round limit, run log) need a short
  review first.
- **Is the lamp the game's normal mode?** Blocks 4.20 and 4.26 wait on it (plan, Open
  decisions, with a recommendation). Play the maze lab's lamp first (4.12).
- Review the "Taken on recommendation" list: `ADR-0041`, `ADR-0042`, the 4.21b split,
  the details of 4.23 and 4.24.
- Play the new cards; play the maze lab (4.12), the loop prototypes (4.1u to
  4.1w) and the "too late" mark. Art and sound sources (4.4). Her first playtest (4.1b)
  waits until the game is more mature.

## Recommended next

**Block 4.21d, at once:** the owner played the new editor at the end of session 7 and
found it hard to use; the redesign is decided (`ADR-0043`: its own screen, slot first,
explanations, on/off in words, repeat blocks one after another). The owner said to keep
going on it in session 8 without asking again: `/design` 4.21d, Codex review, then build
4.21e (screen and blocks) and 4.21f (test maze). 4.20 and 4.26 wait on the lamp decision.
Also done at the end of session 7, from the owner's last play: the round limit raised to
500 (4.28), a log per run named by the id in the maze lab (4.29); the chalk order stays a
puzzle (the owner's answer). The game now keeps the program between launches
(`user://programs/current.json`); named save and load belong to 4.21d, programs at scale
to 4.30.
