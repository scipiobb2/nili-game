# Index

The longer map. `CLAUDE.md` is the short one.

## Governance (`_meta/`)

| File | What it holds |
|---|---|
| `brief.md` | The owner's words and the coverage checklist |
| `core-rules.md` | This project's own write rules |
| `vector-protocol.md` | How a verb enters: load, present, stop |
| `architecture.md` | Repository folders; deterministic core and Godot views; event log; code layout |
| `engineering-standard.md` | Godot version, commands, GDScript idioms, tests |
| `playtest-standard.md` | The lifecycle of one playtest |
| `release-standard.md` | Tagging, the web smoke test, rolling back |
| `planning-method.md` | Plans and blocks |
| `ingestion-standard.md` | How a source becomes a record |
| `ingestion-queue.md` | Sources waiting for `/ingest` |
| `review-briefs.md` | The questions a second-opinion review asks (core-rule 12) |
| `secrets-index.md` | Where credentials live, never their values |
| `doc-audit.md` | The `/audit-docs` manifest |
| `session-state.md` | The resume pointer, written by `/handoff` |
| `ingestion-log.md` | One row per ingested source |
| `decisions/` | One record per decided fork, `ADR-NNNN-<slug>.md`; `ls _meta/decisions` lists them |
| `plans/bootstrap.md` | The build plan and its blocks |
| `audits/` | Reviews and audits, one folder each with its evidence; the founding review is the single file `2026-12-02-founding-review.md` |
| `archive/2026-01-sprint-era/` | The old docs and agent files, superseded |

Design notes in `design/`: `vision.md`, `requirements.md`, `concept.md`, `curriculum.md`,
`visual-language.md`, `telemetry.md`, `research-notes.md`, `capabilities.md` (everything the
hero could sense, do and remember), `maze-research.md` (difficulty,
style and visibility of mazes).

`/playtest` creates `playtests/` with the first record. `/design` creates `design/levels/`
with the first hand-made level.

## Game (`game/`)

| Path | What it holds |
|---|---|
| `project.godot`, `export_presets.cfg` | Project settings and the web export preset |
| `main.tscn`, `src/views/game_root.tscn` | Entry scene and the game root |
| `src/` | Game code; its layout is set in `_meta/architecture.md` |
| `src/data/levels/` | Level resources |
| `tests/`, `run_tests.sh` | GUT tests and the script that runs them headless, with the hero library's Python check |
| `hero_library/` | The hero's library in real Python, shown in the Code view and run by a test (`ADR-0031`) |
| `addons/gut/` | GUT 9.7.1, unchanged from the release (`ADR-0007`) |

## Machinery

| Path | What it holds |
|---|---|
| `.github/workflows/ci.yml` | Tests and tab check on every push and PR |
| `.github/workflows/deploy-web.yml` | Web export to GitHub Pages on a `v*` tag |
| `tools/check_core_boundary.sh` | Fails if the core uses the scene tree, input or a clock |
| `tools/play.sh`, `tools/install_shortcut.sh` | Rebuild and play the game; the dock shortcut that runs it |
| `.agent-setup.json` | What is proven to work in each client |
| `.claude/skills/`, `.agents/skills` | Work verbs, shared by Claude Code and Codex |
