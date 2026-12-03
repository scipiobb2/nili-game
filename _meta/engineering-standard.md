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

- **Godot 4.5.1**, the same version CI uses (`barichello/godot-ci:4.5.1` in
  `.github/workflows/`). Locally at `~/.local/bin/godot`, installed 2026-12-02 from the
  official release with its SHA-512 checked.
- The version is written in three places: the two workflow files and `game/project.godot`
  (`config/features`). A mismatch is a finding.
- The newest release on 2026-12-02 was 4.7.2. Upgrading is a Phase 1 decision.

## Commands

- Tests: `./game/run_tests.sh` from the repository root. It imports the project, then runs
  every `test_*.gd` under `game/tests/`. Green means the whole suite and the line
  `All tests passed`.
- Baseline on 2026-12-02: 20 tests pass, with an ObjectDB leak warning at exit (Phase 1).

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
  A formatter (gdtoolkit's `gdformat`) is a Phase 1 decision.
- **Small scenes,** composed, rather than one large `.tscn`. Do not rename or reorder nodes
  without need: scene files merge badly.
- **Cache node references** (`@onready`); do not allocate per frame in `_process`.
- **`project.godot` and `export_presets.cfg`** change only when the block needs it, and the
  close names why.
- **Export output** (`game/build/`) is never hand-edited.

## Tests

- Kinds: `game/tests/unit/`, `game/tests/integration/`, and `game/tests/regression/` for
  golden runs once the event log exists.
- The runner is hand-written (`game/tests/test_runner_core.gd`). The global rule prefers an
  established library; GUT or gdUnit4 is a Phase 1 decision.
- Test levels are synthetic. No test data names or describes a real child.

## The example to copy

None yet. Phase 2 names one once the code is reshaped, and keeps it compliant.
