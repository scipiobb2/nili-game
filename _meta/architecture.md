---
title: Architecture, how the game and the repository are shaped
type: note
status: active
date_added: 2026-12-02
---

# Architecture

How the game is built and where each kind of thing lives. Engineering standards are
cited from `~/.claude/CLAUDE.md` § Code and `engineering-standard.md`, never restated.
Parts marked **target** are decided but not built yet; `plans/bootstrap.md` schedules them.

## The repository

| Folder | Holds | In git |
|---|---|---|
| `game/` | The Godot project: code, scenes, levels, tests, export presets | yes |
| `.github/workflows/` | CI (tests on every push and PR) and the web deploy | yes |
| `design/` | Game knowledge: vision, curriculum, levels, telemetry events | yes |
| `playtests/` | One dated record per playtest | after the repo is private |
| `_meta/` | Governance: rules, standards, plans, decisions, audits, archive | yes |
| `Raw/`, `Input/` | Source originals and the intake queue | never |

## The game: a deterministic core and Godot views

The one boundary that matters. Everything the game decides lives in the **core**; everything
the player sees or touches lives in the **views**.

- **Core.** The grid, the level, the hero's state, the program the player built, the
  interpreter that runs it, and the result of each step. Plain GDScript classes. No `Node`,
  `SceneTree`, `Input`, frame time, wall clock or unseeded randomness. Runs headless, so
  every rule is testable without a scene.
- **Views.** Scenes, UI, input, tweens, particles, sound. They read core state and call
  core methods. A view never changes core state directly, and an animation never changes
  an outcome (the "bonk" plays after the core has already said the move was blocked).

Why it matters here: replay, step-through debugging, tests and telemetry all need the same
level and program to give the same run.

## The event log (target)

One stream of events per run, made by the core as plain data: the program as it was when
Go was pressed, each step taken, each blocked move, each sign read, the end result.

- The **replay and step-through** views read it.
- The **telemetry sink** sends or saves it (`ADR-0003`, event list in `design/telemetry.md`
  once ingested).
- **Golden tests** compare a run's events with a stored expected stream.

The core only produces events. Sending, saving and showing them are view or data concerns.

## Code layout under `game/src/` (target)

Today the code uses `domain/`, `app/` and `adapters/`, with a use-case class and a DTO
(a data-transfer object, a plain copy of state passed between layers) around 550 lines.
The owner approved on 2026-12-02 replacing that with packages named for the game, per
`~/.claude/CLAUDE.md` § Code:

| Package | Holds | Example |
|---|---|---|
| `entities/` | Values and things with fields, with their own behaviour | `GridPos`, `Level`, `Hero`, `Program` |
| `logic/` | Rules and services over entities | movement, interpreter, run |
| `views/` | Scenes, UI, input, animation, audio | `WorldView`, `HeroView`, action log |
| `data/` | Loading levels, saves, the telemetry sink | level `Resource` loader |
| `config/` | Tunables a person adjusts | tile size, step speed, step limit |
| `utils/` | Small single-theme helpers, only when reused | — |

The use-case and DTO layer goes. Tests are pinned before anything moves
(`~/.claude/CLAUDE.md` § Refactoring).

## Levels are data

A level is a Godot `Resource` (`game/src/adapters/resources/demo_level.tres` today): size,
walls, start, goal, later signs and allowed blocks. Levels stay data so they can be made
without code, by the owner or by the player.

## Platforms

- **Web** is the playtest channel. It uses the Compatibility renderer with thread support
  off (`game/export_presets.cfg`), so it needs no special server headers.
- **Desktop** is the release target for Steam. No desktop export preset exists yet; it
  arrives with the Steam gate.
- Hosting for test builds is open (bootstrap Phase 1).
