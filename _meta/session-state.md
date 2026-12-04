# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-02
- **Session:** 2 (one long session after the scaffold)
- **Where work happens:** `~/claude_projects/Nili game/`
- **Working mode:** the owner's keep-going rule (plan, You are here): block to block,
  decisions recorded as made, stop only for something important or the plan's end.

## What is live

- Phases 0–3 of `_meta/plans/bootstrap.md` are done except 1.4's formatter half and 3.4.
- Godot 4.7.2; tests run on GUT (`ADR-0007`); `./game/run_tests.sh` also checks the core
  boundary, failed script loads and leaks. 39 tests, two golden files.
- Code in `game/src/` packages `entities/`, `logic/`, `data/`, `views/`; example module
  `logic/manual_play.gd`. The core records a run's events; `TelemetrySink` writes them to
  `user://telemetry/`.
- Every queued source is ingested (`_meta/ingestion-log.md`): `design/vision.md`,
  `requirements.md`, `telemetry.md`, `research-notes.md`; ADR-0005 to ADR-0008; the release
  standard.
- Codex reviewed every standing-document change: `_meta/audits/rules-review-2026-12-02/`.
- The dock shortcut runs `tools/play.sh`.

## Waiting on the owner

- Push: commits since `e792c1c` are local (core-rule 7). `git rev-list --count
  origin/main..HEAD` gives the number.
- The E1 playtest with the player (block 4.1b).

## Since then, 2026-12-03

- Pushed; CI green with a new format job. ADR-0009 (telemetry local), ADR-0010 (absolute
  moves, a facing hero), ADR-0011 (visible maze). Formatter installed (`requirements.txt`).
- The owner's concept brainstorm is in `design/concept.md`. Experiment E1 (the hand-over)
  is built: play it from the dock shortcut.

- Later on 2026-12-03: E1 approved by the owner (her playtest postponed); E2 (corridor
  walker) and E3 A, B, C built: rules engine with chalk, route cleaning, rule builder.
  Mazes are random per play, with the seed kept.

## Recommended next block

The owner's next direction: more mechanics, the plan's 4.2 to 4.4, or maturing toward her
first playtest (4.1b).
