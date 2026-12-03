---
title: Vision, what the game is and how it teaches
type: design
status: active
date_added: 2026-12-02
source: Raw/drive-2026-12-02/Nili game/Vision/Nili game vision.docx (ingested 2026-12-02)
---

# Vision

What the game is, how it teaches, and what it will and will not grow into. Every teaching
claim here is a hypothesis until a playtest settles it (core-rule 11).

## The game in one paragraph

A maze game where the hero gets to the exit because the player programs it. A cute animal
starts in a small maze, steered key by key. Mazes grow until steering by hand gets tedious,
so the player learns to plan moves, run them, fix them, and finally write rules. It sits
between block-coding puzzles (no typing, concrete blocks) and coding adventure games (story,
rewards, progression). The player sees Simulated Python (`ADR-0001`).

## Who it is for

The player first, then perhaps other young children (`ADR-0002`). The source suggests ages
6 to 10 as the wider band; that band is not decided (plan, Open decisions).

## The teaching spine

Four stages. Each one adds one idea and keeps everything before it.

| Stage | What the player does | The idea it teaches |
|---|---|---|
| 1. Manual | Presses an arrow; the hero moves at once. The log shows `move_left()` | Every action is a command with a name |
| 2. Recorder | Presses arrows to add moves to a queue, then presses Go | Plan first, run later. The key leap |
| 3. Editor | Gets a broken queue and fixes it: reorder, insert, delete | Debugging is programming |
| 4. Automation | Uses blocks that repeat and blocks that decide (`if`), tied to things she can see, such as signs | Abstraction and rules |

**Tedium is the motivation.** A new idea arrives when the old way gets annoying: a long
corridor makes "repeat" welcome. The player earns a new block because she wants it, not
because a tutorial names it.

**Order of ideas after the spine:** procedures ("a trick I can reuse"), then state
(a backpack, keys, counts), then, optionally, inheritance (a special hero whose moves
behave differently).

## Debugging is the curriculum

Failure must be visible and fixable, never a "syntax error".

- The block that is running is highlighted.
- A failed run stops on the failing block, with a "bonk" and a hint.
- Replay: the whole run, step by step, and back a few steps.
- Shown on the map: the path taken, bumps, signs read, which way each `if` went.
- Idea: a read-aloud button that speaks the program ("First, I move left..."), so the
  player spots her own bug.

## Concepts as things she can see

| Concept | In the game |
|---|---|
| A sequence of steps | A visible queue of action cards |
| An algorithm | A saved path, a plan to reuse |
| Debugging | A ghost of the hero replaying the run into the wall |
| A function | A trick or spell in a spellbook |
| A loop | A "repeat" box wrapping blocks |
| A variable | A backpack slot |

## What the game must do

- **Simulated Python.** Blocks stacked as lines, indentation for nesting, colons on control
  blocks. A read-only code view shows the same program as Python-like text.
- **One command, one tile.** Grid movement, with the same run every time for the same
  level and program (core-rule 9).
- **Manual and program modes.** Arrow keys teach the commands; program mode builds and runs.
- **A log.** Each step shows a friendly line and the command name.
- **Signs.** The hero reads them, and `if` reacts to them.
- **Few commands early.** About five command types at first, so the game never turns into
  a programming editor.

## Later, and only when the earlier stages are fun

- Sensors: `look_ahead()`, `can_move(direction)`.
- Markers the hero drops and finds again, to teach state.
- Generated mazes that grow with the player (a perfect maze, then about 10–15% of walls
  removed to make loops).
- Monsters with combat as rules, not reflexes: `if hp < 3: use_potion()`.
- Several heroes that share moves but differ in one, to teach inheritance.
- Flavour text for signs made on the dev machine by a small local model, saved as data.
  Nothing like that runs inside the game.

## Feel

It has to be fun before it teaches. Juice comes early: squash and stretch, footsteps, the
bonk, confetti on success. Failure is playful. Sound matters as much as art.

## Risks

| Risk | What we do |
|---|---|
| Building a programming editor instead of a game | Few commands; small playable steps |
| Too much too soon for the player | One idea per stage; hints; step-through; the read-aloud idea |
| Educational but not fun | Juice and story early; celebrate success |
| Python in the web build | Not done: Simulated Python only (`ADR-0001`) |

## Open

Real forks this source leaves open are listed in the plan's Open decisions
(`_meta/plans/bootstrap.md`). `/design` takes them up, and playtests settle them.
