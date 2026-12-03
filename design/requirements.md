---
title: Requirements, what the game must do and how we know it does
type: design
status: active
date_added: 2026-12-02
source: _meta/archive/2026-01-sprint-era/docs/product/vision.md (ingested 2026-12-02)
---

# Requirements

The checkable version of `design/vision.md`: who uses the game, what it must do, the
success check for each requirement, and what it must not become. The plan decides when
each lands (`_meta/plans/bootstrap.md`). Targets are hypotheses until a playtest or
telemetry confirms them (core-rule 11).

## Who it serves

| Who | Wants | Status |
|---|---|---|
| **The player** (Nili, about 8 in December 2026; the band is 6 to 10) | Move a cute hero, solve puzzles, feel smart. "Fix my plan without feeling stupid." "Earn new powers because I want them." | Primary |
| **The parent** (the owner) | A game that is fun, safe, works on our device, and shows she is learning, without having to teach | Primary |
| **The builder** (the owner again) | Add and tune levels and hints fast, trust replays, ship web builds reliably | Primary |
| **An educator** | A predictable lesson arc in 20–30 minute sessions; reset levels for shared devices | Later (`ADR-0002`) |

## Goals and their measures

| Goal | Measure (from telemetry, `design/telemetry.md`) | Target |
|---|---|---|
| A quick first success | Median time to first win on level 1 | Under 5 minutes |
| Debugging is a normal habit | Share of attempts in levels 1–5 that use replay or step | At least 50% |
| The tutorial holds her | Completion rate across the tutorial levels | Not set; watch it |
| New levels without new code | A level is added as data alone | Every level |
| Runs smoothly | Frame rate on simple scenes | 60 FPS; 30 minimum on low-end devices |

## Must do: first milestone

Each requirement has the check that proves it.

| id | Requirement | Check |
|---|---|---|
| R1 | **Manual mode:** arrow keys move the hero at once, to teach rules and command names | A new player moves, bumps and reaches the goal on level 1 without the recorder |
| R2 | **Recorder:** inputs go into a visible queue; Go runs it | She builds a queue of 5 or more steps and runs it to the end |
| R3 | **One command, one tile** | Each step gives exactly one tile move or one named failure |
| R4 | **Deterministic** | The same level and program give the same event stream (core-rule 9) |
| R5 | **Highlight** the running step | Exactly one step is active and marked at any time |
| R6 | **Log** each step in words and as a command name (`move_left()`) | Every executed step adds one readable log line |
| R7 | **Stop on failure** with a pointer and a friendly hint | On a bump, the run stops within one step and points at that step |
| R8 | **Step-through** | She can advance one step at a time, with no timing involved |
| R9 | **A small command set** | About 5 commands; every first-milestone level is solvable with them |
| R10 | **Win with celebration** | Reaching the goal shows a distinct win screen with sound and effects |
| R11 | **Restart** | One key or click returns the level to its start |
| R12 | **Level select and progress** | Completed levels are marked; the next one is clearly unlocked |
| R13 | **Saved progress** | Progress survives a reload on the same device and browser |
| R14 | **A staged tutorial** | Levels 1–3 need no reading-heavy instructions |

## Must do: later

| id | Requirement | Check |
|---|---|---|
| R15 | **Replay** the last run | She rewatches it without re-entering the program |
| R16 | **Fix-the-program levels:** a prefilled program to repair | At least 2 such levels ship |
| R17 | **Edit** the program: reorder, delete, insert | Reordering steps changes the outcome she sees |
| R18 | **Repeat** | At least one level needs Repeat to meet a step limit |
| R19 | **Signs and Read** | At least one level has a sign with a readable message |
| R20 | **A simple `if`** ("if the sign says X") | A program behaves differently depending on the sign |

## Quality needs

- **Responsive:** see the frame-rate goal.
- **Reliable:** no crashes; a corrupted save is detected and recovered, not fatal.
- **Web-ready:** runs in a desktop browser with nothing to install and no heavy runtime.
- **Private:** the rules in `design/telemetry.md` and `ADR-0003`; telemetry can be turned
  off and reset.
- **Accessible:** a mute switch, a reduced-motion switch, readable fonts, and success and
  failure shown visually, never by sound alone.
- **For early readers:** symbols and short words, no long instructions.
- **Observable:** structured events for level start, program run, fail, replay and win.
- **Maintainable:** game rules and command execution are pure, tested logic
  (`_meta/architecture.md`).
- **Extensible:** levels are data, so new levels need no core changes.
- **Resettable:** an in-game "reset progress" clears local data.

## Must not become

- A general programming editor, or a full Python interpreter in the game.
- Reflex combat. Any combat comes late and runs on rules.
- Multiplayer, chat, or sharing levels between players: moderation and privacy risk for
  children.
- RPG systems such as gear stats or an inventory economy. Dungeon juice stays light.
- Inheritance and polymorphism mechanics before the late stages.

## The first session, as it should go

1. The game loads quickly. She sees the hero and one goal: reach the exit.
2. Arrow keys move the hero; walls stop it. The log shows `move_left()`.
3. The recorder appears: arrows now add blocks to a queue.
4. She presses Go. The hero runs the steps; the active step lights up.
5. The hero bumps a wall: the run stops and points at the step that caused it.
6. She deletes, reorders or re-records, runs again, and wins. Celebration.

**Moments that matter:** the first recorder moment ("plan first, then run"), the first
failure that feels fixable, and a win that feels like a party.

**Where it can go wrong:** a long queue loses her (group steps, highlight, read aloud);
later, an endless loop (a step limit and a friendly stop message).

**For the parent:** opens a link and it loads; no account, no chat, little text; settings
for sound and reduced motion; a progress screen; a clear way to turn off and reset
telemetry.

## What a level holds

Beyond `design/vision.md`, What the game stores: tutorial text, an optional prefilled
program for fix-the-program levels, and constraints such as a step limit.

## Disagreements recorded

- **First milestone size.** This source: a tutorial of 8–12 levels. The plan: design the
  first five (block 4.1). The plan stands for the first playtest; the full tutorial size
  is open.
- **Chromebooks.** This source makes Chromium on Chromebooks a priority, with a
  compatibility mode. `ADR-0002` dropped Chromebook support as a requirement. Which
  device she plays on is open.
- **Command set.** This source: move, turn, wait, read. The vision: Move, Turn, Wait,
  Attack, Read. Both cap it near five; the exact set is open with the turn question.

Open questions from this source are in the plan's Open decisions.
