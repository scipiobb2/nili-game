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
| **An educator** | A predictable lesson arc in 20–30 minute sessions; reset levels for shared devices; sound off by default in classrooms | Later (`ADR-0002`) |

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
| R2 | **Recorder:** inputs go into a visible queue; Go runs it | She builds a queue of 5 or more steps and runs it to the end. Parked 2026-12-08 (`ADR-0029`) |
| R3 | **One command, one tile** | Each step gives exactly one tile move or one named failure |
| R4 | **Deterministic** | The same level and program give the same event stream (core-rule 9) |
| R5 | **Highlight** the running step | Exactly one step is active and marked at any time |
| R6 | **Log** each step in words and as a command name (`move_left()`) | Every executed step adds one readable log line. Replaced 2026-12-04 by `ADR-0019`: one strip cell per step, read as icons, words or code by the view switch |
| R7 | **Stop on failure** with a pointer and a friendly hint | On a bump, the run stops within one step and points at that step. For the recorder (block 4.2); a rule's move cannot bump (`ADR-0014`) |
| R8 | **Step-through** | She can advance one step at a time, with no timing involved |
| R9 | **A small command set** | About 5 commands; every first-milestone level is solvable with them |
| R10 | **Win with celebration** | Reaching the goal shows a distinct win screen with sound and effects. Since E1 the win screen follows the bear's walk (`ADR-0033`) |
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

## Acceptance details

Extra checks for the requirements above, from the old backlog's stories. A block that
builds a requirement uses these as its tests.

- **R1 Manual:** arrow keys and WASD both move; one press is one move attempt, and holding
  a key repeats the move at a steady pace (`config/controls.tres`; the owner's E1 feedback
  reversed the old no-repeat rule); a blocked move gives playful feedback, and the log still shows
  the attempted command. (Built: the golden test pins it.)
- **R2 Recorder** (parked 2026-12-08, `ADR-0029`)**:** a visible switch between manual and recorder; in recorder mode the hero
  does not move on arrow keys; steps show as icons with text labels; a step can be
  removed and the queue can be cleared, and the queue stays readable.
- **R3 and R4:** walking into a wall leaves the hero on the same tile with a "blocked"
  result that reaches the screen, never a silent failure.
- **R6 Log:** replaced by the log strip (`ADR-0019`, `game/src/views/ui/log_strip.gd`): while she plays, the newest cells show; after she scrolls back, older ones may; while the bear walks, its lit step stays in view (`ADR-0027`). Hidden cells sit behind "◀ N more" and "N more ▶" buttons. The old text panel (`ActionLog`) was removed in block 4.1l.
- **R7 Stop on failure, and Stop:** a Stop button halts a run and leaves the world
  consistent; a run past the step limit stops with a friendly message.
- **R10 Win:** the win screen offers "Play again (R)" and "Next maze (Enter)" and stays
  until she chooses. Neither button takes keyboard focus, so Space, her Go key, does
  nothing there (block 4.1r, 2026-12-07). "Play again" is not R15's rewatch.
- **R11 Restart:** the R key or the button resets to the exact start state, every time,
  and clears the log.
- **R12 Level select:** levels unlock in order; clicking a locked level explains what
  unlocks it.
- **R13 Saved progress:** settings (mute, reduced motion) survive a relaunch too; the save
  format has a version number; a corrupt save falls back to defaults.
- **R14 Tutorial:** each of levels 1–3 adds exactly one new mechanic and takes a
  first-time player under 3 minutes; tutorial text is short and supported by icons.
- **Levels as data:** a level's size, start, goal and walls match its file; a malformed
  level file gives a developer error, not a crash; at least 3 levels load from data.
- **R15 Replay:** a replay is clearly labelled as a replay, not a live run, and matches the
  original run exactly.
- **R17 Edit:** big drag targets and simple gestures; reordering can fix a broken level.
- **R18 Repeat:** a Repeat block with a count N runs its steps N times; the count is shown
  counting down as it runs; 0 and 1 repetitions behave as expected; Repeat holds nested
  steps; a Repeat that would pass the step limit stops with a friendly message.
- **R19 Read:** Read on a sign shows its message and records it in the log and the event
  stream; Read with no sign gives a friendly "nothing to read".
- **R20 `if`:** the condition is "the last sign read says X"; the log says, in friendly
  words, whether it was true.
- **Generated mazes (later):** a seed always gives the same maze for the same level,
  difficulty and `config/maze.tres` (`ADR-0036`); every generated maze is
  solvable, checked across many seeds; the imperfection setting adds loops without
  breaking solvability; a level is marked as generated or hand-made.
- **Juice and settings:** footsteps and animation on each move, unless muted or reduced;
  the bonk is never scary.

## Milestones and why in this order

The old spec's order, kept as reasoning for the plan:

1. **Toy, recorder and debugging basics:** manual mode, recorder, the deterministic run,
   highlight, log, stop on failure, step-through and replay, the tutorial, saves, web
   builds.
2. **Editing is programming:** reorder, delete, insert; more fix-the-program levels.
3. **Loops as a power-up:** Repeat, with levels whose tedium makes it welcome.
4. **Automation:** signs, Read, a simple `if`; sensors if needed.

Why: manual play and a deterministic grid come first because the recorder, replay and
debugging all rest on them. The recorder comes before the editor because "plan, then run"
is the key leap and shows what is special about the game. Debugging comes early because
it is the curriculum, not polish. Juice comes early because "educational but not fun" is
the usual way such games fail. Editing, loops and conditions wait until the core loop is
proven fun.

A demo that proves the recorder works: record 6 moves, press Go, watch the steps light
up, bump and stop, edit or clear, retry, win; progress is still there after a reload.

**Rule for content:** every new mechanic gets at least two levels before the next one is
added. It keeps the command set from outgrowing the levels.

## Quality needs

- **Responsive:** see the frame-rate goal.
- **Reliable:** no crashes; a corrupted save is detected and recovered, not fatal.
- **Web-ready:** runs in a desktop browser with nothing to install and no heavy runtime.
- **Private:** the rules in `design/telemetry.md` and `ADR-0003`; telemetry can be turned
  off and reset.
- **Accessible:** a mute switch, music with its own volume, a reduced-motion switch, a clear
  sans-serif font, and success and failure shown visually, never by sound alone.
- **For early readers:** symbols and short words, no long instructions.
- **Observable:** structured events for level start, program run, fail, replay and win.
- **Maintainable:** game rules and command execution are pure, tested logic
  (`_meta/architecture.md`).
- **Extensible:** levels are data, so new levels need no core changes.
- **Resettable:** an in-game "reset progress" clears local data.

## Needed as the game grows

- **A scrolling camera** once a maze is larger than the screen.
- **Hints that grow** after repeated failed attempts (`design/research-notes.md`).
- **Web focus:** the canvas takes keyboard focus on start (`html/focus_canvas_on_start`);
  a hint appears if it loses focus.
- **Input devices:** mouse to build programs; touch and gamepad are open (plan).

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
  Attack, Read. Both cap it near five. Settled for movement: four absolute moves, no Turn,
  and a facing (`ADR-0010`); the rest of the set is open.

Open questions from this source are in the plan's Open decisions.
