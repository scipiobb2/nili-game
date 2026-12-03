---
title: Architecture, how the game and the repository are shaped
type: note
status: active
date_added: 2026-12-02
---

# Architecture

How the game is built and where each kind of thing lives. Engineering standards are
cited from `~/.claude/CLAUDE.md` § Code and `engineering-standard.md`, never restated.
This file defines the intended architecture; `plans/bootstrap.md` tracks implementation.

## The repository

| Folder | Holds | In git |
|---|---|---|
| `game/` | The Godot project: code, scenes, levels, tests, export presets | yes |
| `.github/workflows/` | CI (tests on every push and PR) and the web deploy | yes |
| `tools/` | Developer scripts, such as the desktop shortcut installer | yes |
| `design/` | Game knowledge: vision, curriculum, levels, telemetry events | yes |
| `playtests/` | One dated record per playtest | after the repo is private |
| `_meta/` | Governance: rules, standards, plans, decisions, audits, archive | yes |
| `Raw/`, `Input/` | Source originals and the intake queue | never |

## The game: a deterministic core and Godot views

The one boundary that matters. Everything the game decides lives in the **core**; everything
the player sees or touches lives in the **views**.

- **Core.** The grid, the level, the hero's state, the program the player built, the
  interpreter that runs it, and the result of each step. Plain GDScript classes. No `Node`,
  `SceneTree`, `Input`, frame time, wall clock or unseeded randomness. Randomness, when
  needed, comes from a seeded generator the caller passes in. Runs headless, so every rule
  is testable without a scene.
- **Views.** Scenes, UI, input, tweens, particles, sound. They read core state and call
  core methods. A view never changes core state directly, and an animation never changes
  an outcome (the "bonk" plays after the core has already said the move was blocked).
  The world is drawn with simple rectangles (`WorldView._draw`); tile art and a
  `TileMapLayer` replace them when levels get art.
- **Restart** restores a stored copy of the level's start state, so new state, such as an
  inventory, resets with it.

Why it matters here: replay, step-through debugging, tests and telemetry all need the same
level and program to give the same run.

## The event log

One stream of events per run, made by the core as plain data: the program as it was when
Go was pressed, each step taken, each blocked move, each sign read, the end result.

- The **replay and step-through** views read it.
- The **telemetry sink** sends or saves it (`ADR-0003`; the event list is `design/telemetry.md`).
- **Golden tests** compare a run's events with a stored expected stream.

The core only produces events. Sending, saving and showing them are view or data concerns.

## Code layout under `game/src/`

Packages are named for the game, per `~/.claude/CLAUDE.md` § Code (approved by the owner
on 2026-12-02):

| Package | Holds | Example |
|---|---|---|
| `entities/` | Values and things with fields, with their own behaviour | `GridPos`, `Level`, `Hero`, `Program` |
| `logic/` | Rules and services over entities | movement, interpreter, run |
| `views/` | Scenes, UI, input, animation, audio | `WorldView`, `HeroView`, action log |
| `data/` | Loading levels, saves, the telemetry sink | level `Resource` loader |
| `config/` | Tunables a person adjusts | tile size, step speed, step limit |
| `utils/` | Small single-theme helpers, only when reused | — |

Moving code into this layout follows `~/.claude/CLAUDE.md` § Refactoring: behaviour is
pinned by tests before anything moves.

## Levels are data

A level is a Godot `Resource`: size, walls, start, goal, signs and allowed blocks. Levels
stay data so they can be made without code, by the owner or by the player.

## Platforms

- **Web** is the playtest channel. It uses the Compatibility renderer with thread support
  off (`game/export_presets.cfg`), so it needs no special server headers.
- **Desktop** is the release target for Steam, behind the Steam gate (`ADR-0002`).
