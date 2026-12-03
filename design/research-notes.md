---
title: Research notes, what the early reports found
type: design
status: active
date_added: 2026-12-02
source: Raw/drive-2026-12-02/Nili game/Initial planning/ (ChatGPT report, Gemini report, initial planning prompt; ingested 2026-12-02)
---

# Research notes

Background from the two 2025 AI research reports that `design/vision.md` was merged from:
the games to learn from, the teaching theory behind the stages, and options weighed. This
is reference, not a decision; anything adopted moves into the vision, the requirements or a
decision record. Claims marked **re-check** are dated and must be verified before use.

## Games to learn from

| Game | What it shows | Lesson for us |
|---|---|---|
| Lightbot | Later puzzles teach loops and recursion without jargon | A puzzle can carry the idea; the word can come later |
| Blockly Maze (Google) | Shows the equivalent code next to the blocks | Our read-only code view does the same, in Python's shape |
| CodeMonkey | Moves from blocks to typed text (CoffeeScript, Python) | A bridge to typing is possible once blocks are mastered |
| Codemancer | Story-driven, ages 6–12 (re-check; from a blog) | Story carries motivation for this age |
| Robot Turtles (board game) | A human plays "the computer" | Physical metaphors work; it needs a second person, which a game removes |
| Human Resource Machine | Rich ideas, but dry and abstract | Charm and concrete visuals matter for children |
| Scratch | Open-ended, little structured progression | Our stages give the structure Scratch leaves out |
| CodeCombat | Adventure, but typing friction for young players | Blocks first; typing only much later |

## Teaching theory behind the stages

- **Concrete before abstract** (Piaget's concrete operational stage, roughly ages 7–11):
  every idea is tied to something visible.
- **Just beyond what she can do alone** (Vygotsky's zone of proximal development): each
  stage adds one step with support, such as hints, highlighting and step-through.
- **Master each idea alone before combining** (ChatGPT report): two levels per mechanic
  before the next (`design/requirements.md`, the content rule).

## Design ideas not yet adopted

Listed so they are not lost; each is open until `/design` or a playtest takes it up.

- **`if` grows in steps:** first react to a sign being there, then read its text, then
  `else`, then more conditions. An eye icon can stand for "see something".
- **How Read triggers in manual mode:** automatically when the hero walks up to a sign, or
  by pressing against it.
- **Repeat made visible:** the loop count counts down on screen each time round; tests
  cover 0 and 1 repetitions.
- **The hero's default when a program runs out at a junction:** the 2025 brief suggested a
  random choice, and turning round at a dead end. Random choice needs a seeded generator
  (core-rule 9).
- **Right-hand rule as a lesson:** perfect mazes can be solved by following one wall. The
  10–15% wall-removal pass in the vision makes loops that break this, so the two fight.
- **Doing it better, not just doing it:** a win screen with time and number of commands;
  a "fewest commands" goal. Leaderboards are out (no sharing, `design/requirements.md`).
- **Story:** a mascot or sidekick who gives a hint after a failed try; characters who
  introduce each idea; worlds such as "World 1: the training grounds".
- **Hints that grow:** after a set number of failed attempts, a gentle nudge, then a
  stronger one.
- **Maze size:** level 1 at 5x5, growing to 10x10 (ChatGPT) or 20x20 by level 10 (Gemini).
  Larger mazes need a scrolling camera (`Camera2D`) or a view centred on the hero.
- **A solver** (breadth-first search or Godot's `AStarGrid2D`) to check generated mazes are
  solvable, offer hints, or check a program will reach the goal.
- **A check before Run:** the program is validated first, for example `else` only after
  `if`.
- **Small cues:** highlight the tile the hero is about to step on; an icon over the hero
  while it reads; different animations for "thinking" and "acting".
- **Log notation:** `Momo.move_left()` instead of `move_left()`, so the log shows whose
  method runs, as the 2025 brief's "method in the class" idea suggests.
- **The Godot editor as a later lesson:** nodes and scripts show objects and classes.
- **Monsters:** turns alternate, hero then monster. A hit could send the hero back to the
  start rather than end the game.
- **Sandbox:** she designs a maze, then programs the solution (`ADR-0002` already says she
  may design levels).
- **Themed sign text** made offline by a local model, as packs ("today is pirate day").

## Practical notes

- **Free art and sound:** Kenney's 2D top-down tiles, freesound.org, OpenGameArt. Keep
  each asset's licence with it.
- **Readability:** a clear sans-serif font, ideally one designed for dyslexic readers;
  music with its own volume, apart from sound effects.
- **Input:** building programs needs a mouse; drag and drop could work with a finger; a
  gamepad matters if the game reaches Steam.
- **Steam polish, at the gate:** window and fullscreen options, perhaps key rebinding,
  Steamworks achievements, and a guide for teachers saying what each level teaches.

## Options weighed and not taken

Beyond `ADR-0001` and the vision's editor choice:

- **GDevelop:** for building games without code; wrong fit for a code-teaching game.
- **Python inside Godot (godot-python, py4godot):** real Python in the game, ruled out by
  `ADR-0001`. Re-check their status before any desktop "expert mode".
- **Scratch 3.0's editor in a desktop wrapper, or Blockly's Python generator:** web
  technology beside the engine, the same cost as Blockly (`design/vision.md`).
- **Godot's `GraphEdit` node graphs:** turn into spaghetti for children.
- **The Endless block-coding plugin:** an open issue (#196) on embedding it in a game.
  Re-check before reconsidering.
- **Real Python on the web (Pyodide):** about 10 MB more download (re-check the figure).

## Corrections to the reports

- Gemini says Godot 4 web builds need `SharedArrayBuffer`, which GitHub Pages breaks. Only
  threaded exports need it; ours has threads off (`_meta/architecture.md`). If threads are
  ever turned on, they need COOP and COEP headers or a service-worker workaround such as
  `coi-serviceworker.js`.
- Gemini says GDScript "compiles to C++". It does not; do not reuse the claim.
- ChatGPT's Godot names are from Godot 3 (`KinematicBody2D`, `yield`, `Navigation2D`);
  `TileMap` is replaced by `TileMapLayer` in Godot 4.
- Gemini recommends Godot 4.3 and `actions/checkout@v3`; the project runs 4.7.2 and v4.
- Gemini would put `.import` files in Git LFS; they are text and stay out, as
  `.gitattributes` has it.
