# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-04
- **Session:** 2 closed (ran 2026-12-02 to 2026-12-04). Next is session 3.
- **Working mode:** the owner's keep-going rule (plan, You are here): block to block,
  decisions recorded as made, stop only for something important or the plan's end.

## What is live

- Plan `_meta/plans/bootstrap.md`: Phases 0–3 done (3.4 parked, `ADR-0009`); Phase 4 has
  experiments E1 (hand-over to the bear), E2 (corridor walker), E3 A–C (chalk rules, route
  cleaning, rule builder) and rule cards built. Decisions ADR-0005 to ADR-0012.
- The game: random mazes (seed kept), arrows to move, Space = Go (rules run), rule cards in
  Pictures, Symbols, Words or Code views, map cleaning at the exit, the bear's score.
  Play from the dock shortcut (`tools/play.sh`).
- Code: `game/src/` packages `entities/`, `logic/`, `data/`, `views/`, `config/`; example
  module `logic/manual_play.gd`. `./game/run_tests.sh`: 76 tests on GUT, two golden files,
  plus core-boundary, load-error, leak and format checks. CI green at the last push.
- Design: `design/concept.md` (the owner's loop and the experiments), `visual-language.md`,
  `vision.md`, `requirements.md`, `telemetry.md`, `research-notes.md`.
- Every queued source is ingested (`_meta/ingestion-log.md`). Codex reviewed the standing
  documents changed this session (`_meta/audits/rules-review-2026-12-02/`).

## Waiting on the owner

- Push: commits after `5776371` are local (core-rule 7); `git rev-list --count
  origin/main..HEAD` gives the number.
- Whether to allow pushes after each finished green block (a core-rule 7 change).
- The player's first playtest (4.1b): postponed until the game is more mature.

## Recommended next block

4.1h, picture cards in edit mode. Alternatives: 4.1i (icon log), 4.1j (icon test with the
player, cheap evidence).
