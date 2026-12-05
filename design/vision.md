---
title: Vision, what the game is and how it teaches
type: design
status: active
date_added: 2026-12-02
source: Raw/drive-2026-12-02/Nili game/Vision/Nili game vision.docx (ingested 2026-12-02)
---

# Vision

What the game is, how it teaches, and what it will and will not grow into. Every teaching
claim here is a hypothesis until a playtest settles it (core-rule 11). The source called
the game "Code Crawler / Maze Coder"; its name is open (plan, Open decisions).

## The game in one paragraph

A maze game where the hero reaches the exit because the player programs it. A cute animal
starts in a small maze, steered key by key. Mazes grow until steering by hand gets tedious,
so the player learns to plan moves, run them, fix them, and finally write rules. The player
sees Simulated Python (`ADR-0001`).

## Who it is for

Nili first: she was about 8 in December 2026. She plays, tests, and may design levels
(`ADR-0002`). The source aims at ages 6 to 10, with its examples pitched at 7; whether the
game serves that whole band is open (plan, Open decisions).

What her age means for the design: every idea is tied to something she can see, one new
idea arrives at a time, and reading stays short.

## Where it sits among other games

- **Already exists:** block puzzles that move an agent through a maze (sequences, simple
  loops and conditions); adventure games where you type real code; logic-first
  programming puzzles with little charm.
- **What we copy:** build with blocks and run at once; highlight the block that is
  running; failure is a bonk into a wall, never a syntax error; celebrate success.
- **What is ours:** a Python-like block language with a code view; debugging and replay
  as part of the fun; dungeon-crawler juice (sound, particles, a hero with feelings,
  things to collect); automation rules that arrive slowly, not an auto-battler on day one.

The strongest version is a bridge between block coding (no typing, concrete) and coding
adventures (story, rewards, progression), not a full RPG.

## The teaching spine

Four stages. Each one adds one idea and keeps everything before it.

| Stage | What the player does | The idea it teaches |
|---|---|---|
| 1. Manual ("remote control") | Presses an arrow; the hero moves at once. The log shows `move_left()` | Every action is a command with a name; the grid's rules |
| 2. Recorder | Presses arrows to add moves to a queue, then presses Go | Plan first, run later. The key leap |
| 3. Editor | Gets a broken queue, or sees why a run failed, and fixes it: reorder, insert, delete | Debugging is programming, with no new language yet |
| 4. Automation | Uses blocks that repeat and blocks that decide (`if`), tied to things she can see, such as signs and monsters | Abstraction and rules |

**Tedium is the motivation.** A new idea arrives when the old way gets annoying: a long
corridor makes "repeat" welcome. The player earns a new block because she wants it, like a
power-up, not because a tutorial names it.

**Order of ideas:** sequences, loops (from tedium), conditions (from signs and sensors),
procedures ("a trick I can reuse"), state (a backpack, keys, counts, "move X steps"),
and, optionally, inheritance: a cursed dog whose moves are reversed overrides the normal
hero's movement. Where repeat and `if` fall relative to each other is open: the source
says both.

## Concepts as things she can see

| Concept | In the game | Why it works |
|---|---|---|
| A sequence of steps | A visible queue of action cards | The program counter becomes something she can watch |
| An algorithm | A saved path, a plan to reuse | A plan, not maths |
| Debugging | A ghost of the hero replaying the run into the wall | Failure is physical and visible |
| A function | A trick or spell in a spellbook | Learning a new ability |
| A loop | A "repeat" box wrapping blocks | Shows both scope and repetition |
| A variable | A backpack slot | Data is something she can hold |

## Debugging is the curriculum

Failure must be visible and fixable.

- The block that is running is highlighted, and so is the hero's tile.
- A failed run stops on the failing block, with a bonk and a hint.
- Replay: the whole run, step by step, and back a few steps along a timeline.
- Shown on the map: the path taken (a ghost trail), bumps, signs read, which way each `if`
  went (true or false in the log; for rules, replaced 2026-12-04: the yes or no shows on
  each card as the pointer passes, `ADR-0015`, and the log keeps only what happened,
  `ADR-0017`).
- A read-aloud button that speaks the program ("First, I move left..."), so she spots her
  own bug without being told the answer.

## What the game must do

- **Simulated Python.** Blocks stacked as lines, indentation for nesting, colons on control
  blocks. A read-only code view shows the same program as Python-like text.
- **One command, one tile.** Grid movement; the same level and program always give the
  same run (core-rule 9).
- **Two modes.** Manual mode (arrow keys) teaches the commands; program mode builds and
  runs a program.
- **A log.** Each step shows a friendly line and the command name.
- **Signs.** The hero reads them, and `if` reacts to them.
- **Mazes that grow.** Larger mazes make hand-steering tedious on purpose.
- **A small first command set,** about five. The source listed Move, Turn, Wait, Attack,
  Read. Movement is absolute (`move_up`, `move_down`, `move_left`, `move_right`), with no
  Turn; the hero faces the way it last tried to move, for later interactions with the tile
  in front (`ADR-0010`).

## How the player builds programs

- **Chosen: our own line-based block editor in Godot.** A vertical list of lines, each line
  one block, indentation shown as space before the block. She drags blocks from a toolbox;
  a placeholder shows where the block will land; she can reorder, insert and delete.
  Nesting inside repeat and `if` comes later. This fits the Python look and the game's art.
- **Rejected for the game: Blockly.** A mature block editor, but it is web technology, and
  embedding it in Godot complicates both desktop and web builds. It could still serve a
  separate web version or a level-authoring tool.
- **Rejected: Godot block-coding plugins.** They save time, but need adapting to sit inside
  the game, and add a maintenance risk.
- **Rejected: a separate web editor feeding the game.** Fastest to iterate on the editor,
  but the two halves can drift apart in behaviour, and offline packaging gets harder.

## How programs run

- A program is never arbitrary text. The editor produces a structured program, and our own
  interpreter runs it one command at a time (`_meta/architecture.md`).
- Each command remembers which line it came from, so the editor can highlight it.
- The interpreter can pause between commands for animation and teaching.
- A step limit stops endless loops.

## What the game stores

- **A level:** grid size, seed, difficulty settings, signs and their messages, start, goal,
  and later monster rules. Levels are data (`_meta/architecture.md`).
- **Progress:** levels unlocked, blocks earned (repeat unlocked, `if` unlocked).
- **A replay:** the program, the seed and the starting state, so a replay stays valid.

## Other needs

- **Runs in a desktop browser** with nothing to install, and stays light: no heavy runtime
  inside the web build.
- **Fast to change and try:** quick exports, easy playtests.
- **Juice that feels finished:** particles, bounce and squash, a hero that reacts; sound
  for footsteps, bonks and success.
- **Easy to maintain:** a deterministic core, levels in config, a save and replay format
  that stays stable.

## Feel

It has to be fun before it teaches; edtech that feels like homework fails. Juice comes
early: squash and stretch, footsteps, the bonk, confetti on success. Failure is playful.
Sound matters as much as art: footsteps, bonks and success stingers. Placeholder and free
tile art first, consistent art later.

## Growth path

The source's order of building, for reference; the plan owns the actual blocks
(`_meta/plans/bootstrap.md`).

1. **The toy.** Fun with no code: grid, arrow keys, a maze with an exit and a win screen,
   the action log, juice.
2. **The recorder.** A side panel with the queue, Go, replay and line highlighting.
3. **The editor.** Reorder, insert, delete; broken programs to fix; repeat as the first big
   abstraction.
4. **The automation.** Signs, read, `if`; the log shows true or false; sensors if needed.
5. **The dungeon.** Generated mazes at scale, then enemies and loot, which lead to state
   and variables.

## Later, and only when the earlier stages are fun

- Sensors: `look_ahead()`, `at_junction()`, `can_move(direction)`.
- Markers: `drop_marker()`, `is_marker_here()`, to teach state and memory.
- Generated mazes: a recursive backtracker (always solvable), then 10–15% of the
  remaining walls removed to make loops. When these arrive next to hand-made levels is
  open.
- Monsters with combat as rules, not reflexes: `if hp < 3: use_potion() else: attack()`.
- Several heroes that share moves but differ in one: a scout jumps, a knight attacks, the
  cursed hero moves backwards.
- Sign text and other flavour written on the dev machine by a small local model (for
  example through Ollama), saved as data the game loads. No model runs inside the game.
- Python for the developer's tools: level generation, content, build scripts.
- A desktop-only expert mode with real Python, as a later decision (`ADR-0001`).

## Risks

| Risk | Impact | What we do |
|---|---|---|
| Building a programming editor instead of a game | Medium–high | About five commands early; small playable steps |
| Too much too soon for her | High | One idea per stage; hints; step-through; read-aloud |
| Educational but not fun | High | Juice and story early; collectibles; celebrate success; playful failure |
| Python in the web build | High | Not done: Simulated Python only (`ADR-0001`) |
| Older browsers (old Chromebooks, WebGL2 quirks) | High in the source | 2D only, light web build. `ADR-0002` dropped Chromebook support as a requirement |
| A difficulty curve that is off | High | Watch for drop-off at levels 2–3; playtest and instrument completion; change levels fast |
| Replays that differ from the run | High | Deterministic steps, fixed seeds, determinism tests (core-rule 9) |
| Drag and drop too fiddly | Medium | Big targets, simple gestures, maybe a tap-to-move editing mode |
| Signs too wordy for early readers | Medium | Icons and short words; read-aloud later |
| Generated mazes boring or too hard | Medium | Start hand-made; add the generator later, with limits |
| Web builds breaking often | Medium | Pinned versions, CI checks, smoke tests |
| Assets slowing the repo | Low | Placeholders first, Git LFS, size budgets for sound and images |

## Concept in progress

The owner's brainstorm of 2026-12-03 reshapes the core loop: hard mazes by hand, a route
handed to a character who walks it back, rules that save key presses. It is in
`design/concept.md`, undecided.

## How it looks

The visual language (pictures first, rules as assembled cards, conditions drawn as the
situation) is in `design/visual-language.md`, draft.

## Research behind it

The games to learn from, the teaching theory, and design ideas not yet adopted are in
`design/research-notes.md`.

## Requirements

The checkable list, with a success check per requirement, is `design/requirements.md`.

## Open

The forks this source leaves open are in the plan's Open decisions
(`_meta/plans/bootstrap.md`). `/design` takes them up, and playtests settle them.
