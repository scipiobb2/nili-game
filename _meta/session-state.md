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
- Block 3.4: where web telemetry goes.
- Block 1.4: installing `gdtoolkit` for the formatter.
- Block 4.1: the `/design` interview for the first five levels, with the open forks in the
  plan's Open decisions.

## Recommended next block

4.1, the design interview; 4.2 to 4.4 build on it.
