# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-08
- **Session:** 5 closed (2026-12-08). Next is session 6.
- **Working mode:** backlog mode since 2026-12-08 (`_meta/vector-protocol.md`, Two
  shortcuts). Pushes, money and anything hard to undo still stop for the owner.

## What is live

- Session 5: Phase 6, the governance revisit (`_meta/audits/governance-revisit-2026-12-08/`);
  the Recorder stage parked by the owner (`ADR-0029`); then, in backlog mode, the browsable
  log strip (4.1p, `ADR-0027`), the way back from the tile the hero came from (4.1q,
  `ADR-0030`), the hero's library in real Python with its check (4.1m, `ADR-0031`), the
  Code view's pointer and a first Workshop layout (4.1n, `ADR-0032`), and scoring with
  honey jars (4.1o, `ADR-0033`). Two design-batch reviews in
  `_meta/audits/design-batch-review-2026-12-08/`.
- Commits are made without asking (core-rule 7, 2026-12-07); pushes still need the yes.
- Tests: `./game/run_tests.sh` (it prints the count; it also runs the hero library's
  Python check). Play checks: `game/tests/visual/`, two drivers; the editor check refuses
  below 20 fps, so keep its window visible.
- Saved progress: honey jars in `user://progress/progress.json` (its 2 jars, written 2026-12-08 21:52 by no test, are most likely the owner's own
  play; kept). Tests and play checks
  write to `user://test_progress` instead; a break run in a scratch copy shares the real
  `user://` folder, so it must not reach the default.
- Pushed on 2026-12-08 after the third Codex push review (`_meta/audits/push-review-2026-12-08-c/`);
  later commits, if any, need a Codex
  push review and the owner's yes.
- Codex reviews: model and time limit are in `review.py`'s config; how to brief one is
  `_meta/review-briefs.md`.

## Waiting on the owner

- Review the decisions under Taken on recommendation in the plan: `ADR-0027`, the
  governance revisit's three, `ADR-0030` to `ADR-0033`.
- A push of the local commits, after their Codex push review.
- Play the loop and chain prototypes (4.1u–4.1w): the teaching ladder `/design` (4.1x)
  waits for that play.
- Art and sound sources (plan, Open decisions): block 4.4 (effects and first sounds)
  waits for them.
- The session "Define second-opinion points in existing projects": answers on eight
  projects; its Commerce branch is unmerged.
- The player's first playtest (4.1b): postponed until the game is more mature.

## Recommended next

Every backlog block that does not wait on the owner is done; block 4.7 (the "missed" mark, `ADR-0035`) is built as an
owner prototype to play. Next: the Codex push review
of the local commits, then 4.1x once the owner has played the loop prototypes. After 4.1x:
4.1z (pictures for the loop cards) and 4.5 (Mini).
