---
title: Engineering standard, how code is written here
type: note
status: active
date_added: 2026-12-02
---

# Engineering standard

`~/.claude/CLAUDE.md` § Code, § Refactoring and § Registers are the authority. This file
adds only what is local: the stack, its idioms, and its checks. A rule stated both there
and here is a finding.

## Environment

- **Godot 4.7.2**, the same version CI uses (`barichello/godot-ci:4.7.2` in
  `.github/workflows/`). Locally at `~/.local/bin/godot`.
- The version is written in three places: the two workflow files and `game/project.godot`
  (`config/features`). A mismatch is a finding.
- Changing the version is a decision; `ADR-0001` (Version) records the current one.
- Each version installs side by side in `~/.local/opt/godot/<version>/`, from the official
  release with its SHA-512 sum checked; `~/.local/bin/godot` is a link to the one in use.
  Upgrading or rolling back is repointing the link.
- Exporting locally needs matching export templates (Editor, Manage Export Templates).
  CI's image includes them.
- The web export preset is named exactly `Web`, matching `EXPORT_PRESET` in
  `deploy-web.yml`. `export_presets.cfg` is committed; export secrets would go in
  `.godot/export_credentials.cfg`, which `.gitignore` keeps out.

## Commands

- Play: the "Nili game" dock shortcut runs `./tools/play.sh`, which rebuilds the import
  cache and starts the game. Its log is `~/.local/state/nili-game/play.log`. The shortcut
  is installed by `./tools/install_shortcut.sh`.
- Editor: `~/.local/bin/godot --path game -e` from the repository root.
- Core boundary: `./tools/check_core_boundary.sh` fails if `entities/` or `logic/` use the
  scene tree, input, a clock, unseeded randomness or `await`. `run_tests.sh` runs it first.
- Tests: `./game/run_tests.sh` from the repository root. It runs the hero library's Python
  check (`game/tests/regression/test_hero_library.py`, `ADR-0031`), imports the project,
  then runs every `test_*.gd` under `game/tests/`. Green means the whole suite and the line
  `All tests passed`.
- Play check: the visual tests in `game/tests/visual/`. A driver script opens the real game
  window, sends key presses and saves screenshots; its procedure says what each shot must
  show, and `game-screen-map.md` maps the screen's controls and states. Each run leaves a
  dated record in `records/`.

## GDScript idioms for the global rules

The principle is global; this is how it reads in GDScript.

| Global rule | Here |
|---|---|
| The class is the default container | One `class_name` per script, named like the file (`movement.gd` holds `Movement`) |
| Frozen values | Core values extend `RefCounted`, set fields in `_init`, and return new values rather than mutating |
| Type hints | Static typing everywhere: typed variables, parameters, returns, typed arrays |
| Docstrings | `##` doc comments on classes and non-trivial methods |
| No magic values | Tunables in `config/`; level facts in level `Resource`s |
| Domain exceptions | GDScript has none. Expected failures are result values (`MoveResult`); programmer errors use `assert` or `push_error` |
| Logging | One logger in `views/` or `data/` writing to `user://`; the core logs nothing and returns results |
| Fakes over patching | Collaborators come in through `_init`, so a test passes a fake |
| Collaborators | Signals carry view events; autoloads only for true cross-cutting services (save, audio, scene flow) |

## Godot habits

- **Indentation is tabs**, Godot's default. CI rejects spaces in leading indentation.
- **`gdformat` formats our code** (gdtoolkit, pinned in `requirements.txt`, installed in
  `.venv`): `.venv/bin/gdformat game/src game/tests`. CI's format job checks it, and
  `run_tests.sh` does when `.venv` exists. `game/addons/` is vendored and skipped by both
  checks.
- **Small scenes,** composed, rather than one large `.tscn`. Do not rename or reorder nodes
  without need: scene files merge badly.
- **Cache node references** (`@onready`); do not allocate per frame in `_process`.
- **`project.godot` and `export_presets.cfg`** change only when the block needs it, and the
  close names why.
- **Export output** (`game/build/`) is never hand-edited.

## Tests

- Kinds: `game/tests/unit/`, `game/tests/integration/`, and `game/tests/regression/` for
  golden runs.
- The framework is GUT, kept in `game/addons/gut` (`ADR-0007`). A test file is
  `test_*.gd`, `extends GutTest`, with `before_each()` and `after_each()` for setup. To
  upgrade GUT, replace the folder with the release matching the pinned Godot version.
- Golden runs live in `game/tests/regression/` with their expected output in `golden/`.
  After an intended change, regenerate with `NILI_REGENERATE_GOLDEN=1 ./game/run_tests.sh`;
  the run fails on purpose, then rerun without it and review the diff.
- Test levels are synthetic. No test data names or describes a real child.

## The example to copy

`game/src/logic/manual_play.gd` (`ManualPlay`) is the module new code copies: one
`class_name` per file named like it, collaborators passed to `_init`, typed signatures,
`##` doc comments with Args and Returns on the non-trivial method, copies returned so
callers cannot change core state, and no `Node`, `Input` or clock. A change that makes it
drift is fixed first.
