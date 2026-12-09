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
| `decisions/` | ADR-0001 engine, ADR-0002 goal, ADR-0003 telemetry, ADR-0004 governance, ADR-0005 repo and hosting, ADR-0006 player details, ADR-0007 test framework, ADR-0008 grid coordinates, ADR-0009 telemetry stays local, ADR-0010 moves and facing, ADR-0011 visible maze, ADR-0012 rule cards, ADR-0013 Go runs once, ADR-0014 rules as plain ifs, ADR-0015 pointer steps through rules, ADR-0016 three program layouts, ADR-0017 log of causes and effects, ADR-0018 hero library in real Python, ADR-0019 log strip follows the view, ADR-0020 second-opinion points, ADR-0021 Go queue and first repeat card, ADR-0022 mechanics first, ladder later, ADR-0023 cards drag or tap, ADR-0024 repeat until stuck, ADR-0025 otherwise per rule, ADR-0026 Go shows it ran, ADR-0027 log strip scrolls and opens |
| `plans/bootstrap.md` | The build plan and its blocks |
| `audits/` | The founding review and the scaffold review |
| `archive/2026-01-sprint-era/` | The old docs and agent files, superseded |

Design notes in `design/`: `vision.md`, `requirements.md`, `concept.md`, `curriculum.md`,
`visual-language.md`, `telemetry.md`, `research-notes.md`.

Created later by the verb that first needs them: `session-state.md` (`/handoff`),
`ingestion-log.md` (`/ingest`), `design/` files (`/ingest`, `/design`), `playtests/`
(`/playtest`).

## Game (`game/`)

| Path | What it holds |
|---|---|
| `project.godot`, `export_presets.cfg` | Project settings and the web export preset |
| `main.tscn`, `src/adapters/scenes/game_root.tscn` | Entry scene and the game root |
| `src/` | Game code; its layout is set in `_meta/architecture.md` |
| `src/adapters/resources/demo_level.tres` | Demo level |
| `tests/`, `run_tests.sh` | GUT tests and the script that runs them headless |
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
