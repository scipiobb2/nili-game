# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-07
- **Session:** 3 closed (ran 2026-12-04 to 2026-12-07). Next is session 4.
- **Working mode:** the owner's keep-going rule (plan, You are here); every design fork is
  interviewed; each push needs the owner's yes (core-rule 7) and a review (core-rule 12).

## What is live

- Plan `_meta/plans/bootstrap.md`: Phase 4 has E1–E3, rule cards, and blocks 4.1k (rules
  run once per Go as plain ifs, a pointer, a cause-and-effect log) and 4.1l (Column
  layout, log strip, one speed control, a visible Go queue) built. Decisions ADR-0013 to
  ADR-0020; the curriculum's first entry in `design/curriculum.md`.
- The game: Space runs the rules once and plays the pass back; key presses run no rules;
  rule edits lock during a playback; Space presses queue and drop when nothing changes.
- Tests: `./game/run_tests.sh`, 105 passing. Play check: `game/tests/visual/` (a driver
  takes screenshots of the real window; procedure and dated records there).
- Second opinions (`ADR-0020`, core-rule 12): Codex reviews each design batch and each
  push, with briefs from `_meta/review-briefs.md`. The first of each closed on
  2026-12-04, with records in `_meta/audits/`. Codex reads the whole project with its
  own tools; the review tool was fixed in `~/.claude` (`f1f475a`).
- Pushed to GitHub up to `0889c4b` on 2026-12-07; the handoff commit after it is local.

## Waiting on the owner

- The outer-loop design: the queue as the loop that hands control between player and
  program (seeing, pausing and cancelling it, holding Space, a set count, running N
  passes without playback), with the order of later structures (plan, Open decisions).
- The session "Define second-opinion points in existing projects" waits for answers on
  eight other projects; its Commerce branch is unmerged.
- The player's first playtest (4.1b): postponed until the game is more mature.

## Recommended next block

A `/design` session on the outer loop and the ladder of structures: block 4.1h (picture
cards in edit mode) builds on its answer. Alternatives: 4.1m (the hero's library in real
Python, independent), 4.1p (a browsable log strip).
