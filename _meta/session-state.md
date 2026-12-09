# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-09
- **Session:** 5 closed (2026-12-08 to 2026-12-09). Next is session 6.
- **Working mode:** backlog mode (`_meta/vector-protocol.md`, Two shortcuts). Pushes, money
  and anything hard to undo still stop for the owner.

## What is live

- Session 5: the governance revisit (Phase 6); then blocks 4.1p, 4.1q, 4.1m, 4.1n, 4.1o,
  and from the owner's play 4.6 (edit tray, Code tab) and 4.7 (the "too late" mark).
  Decisions `ADR-0028` to `ADR-0035`; reviews in `_meta/audits/` dated 2026-12-08.
- Pushed to `1b208d7` on 2026-12-09 after the third Codex push review; CI green. Later
  commits need a push review and the owner's yes. Commits need no ask (core-rule 7).
- Tests: `./game/run_tests.sh` (it also runs the hero library's Python check). Play checks:
  `game/tests/visual/`; the editor check needs a visible window.
- Saved progress: `user://progress/progress.json`. Tests and play checks use
  `user://test_progress`; a scratch copy shares the real `user://`, so breaks must not
  reach the default. Its 2 jars (2026-12-08 21:52, written by no test) are most likely
  the owner's own play; kept.
- Codex reviews: model and time limit in `review.py`'s config; briefs in
  `_meta/review-briefs.md`.

## Waiting on the owner

- Play the loop prototypes (4.1u–4.1w) and the "too late" mark: 4.1x waits for it.
- Review the plan's Taken on recommendation list (`ADR-0027`, the governance revisit's
  three, `ADR-0030` to `ADR-0033`).
- Art and sound sources (plan, Open decisions): block 4.4 waits for them.
- The session "Define second-opinion points in existing projects": answers on eight
  projects; its Commerce branch is unmerged.
- Her first playtest (4.1b): postponed until the game is more mature.

## Recommended next

Every block that does not wait on the owner is done. Next: 4.1x, the teaching ladder,
once the owner has played; then 4.1z and 4.5 (Mini).
