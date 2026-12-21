---
title: ADR-0036 A difficulty dial for generated mazes
type: decision
status: accepted (taken on recommendation, owner to review)
date_added: 2026-12-19
---

# ADR-0036: A difficulty dial for generated mazes

> **Amended 2026-12-20 by `ADR-0050`:** below difficulty 30 the goal is the dead end nearest the far corner, not the corner itself, so no part of the maze lies behind the flag. Maze settings version 2.

**Decision.** A generated level carries a `difficulty` from 0 to 100 (`LevelData`). It sets
the recipe and then picks a maze:

- The generator is a growing tree whose one number, the chance of carving on from the
  newest cell, runs from the backtracker's long corridors (1.0 at difficulty 0) to a
  branchier mix (0.5 at 100).
- From 30, the goal moves to the tile farthest from the start by walking.
- From 60, a maze with a decoy is preferred: a false branch at least 12 tiles deep that
  leaves the route at least 12 steps before the goal and at some tile comes within 4
  straight steps of it (it may pass the exit and then lead away, which misleads as well).
- `MazeMaker` makes 12 candidates from seeds drawn from the maze's seed, measures each
  (`MazeAnalyzer`: route length and how winding it is, choices on the route, deepest false
  branch, decoy depth, dead-end share), and keeps the one whose score is nearest the
  difficulty. A wanted decoy comes first; when none of the 12 has one, the nearest score
  wins and the lab's readout says "Decoy near the exit none".
- The three E1 mazes are set to 20, 50 and 80. A level without the field (`-1`) makes
  exactly the maze it made before, pinned by a golden test.
- Telemetry's `level_start` carries `maze_difficulty` beside `maze_seed`, since a seed
  alone no longer rebuilds a maze. A record without `maze_difficulty` (all records before
  2026-12-19) is read as `-1`, which rebuilds the maze played then, although the E1 levels
  now set a difficulty (tested on `e1_maze_1`). A newer maze is rebuilt from its seed, its
  difficulty, and the level file and `config/maze.tres` of the build its `app_version`
  names, since tuning the config changes which maze a seed and difficulty give.
- The maze lab lets the owner try the dial on the maze in front of them: "Easier" and
  "Harder" (or `[` and `]`) change the difficulty by 10 and remake the maze from the same
  seed, the hero back on the start; "Level's own" goes back; "Next maze" returns to the
  level's own too. Since block 4.13 (the owner, 2026-12-19: too many keys to remember) it
  is a panel of buttons behind a "Maze lab" button, the keys kept as shortcuts. Since block
  4.14 it also has "New maze" (a fresh seed at the lab's settings) and preset sizes from
  6 x 4 to 35 x 20, so telemetry's `level_start` also carries `maze_cols` and `maze_rows`. The
  difficulty buttons grey out on the win screen and in the map editor, which wait for her
  choice (requirement R10). It is the owner's tool: the controls hint does not name it,
  and `lab_button_visible` in `config/maze.tres` hides its button before she plays.

All tunables are in `config/maze.tres`; the score's caps and weights are first guesses.
The score measures the generator's formula; whether a higher score is harder for her is a
hypothesis for play (core-rule 11).

**Why.** The owner, 2026-12-19: even the biggest maze was "super clear how to solve". The
backtracker makes the fewest dead ends of the common methods, about 10% of cells, so the
eye follows one long corridor to a goal always in the far corner
(`design/maze-research.md`). The owner asked for longer, more complex false paths that
come near the goal, and a way to make a maze harder on a ladder.

Measured on 2026-12-19, 10 seeds each: on 21 x 12 the chosen maze's mean score was 27 at
difficulty 0, 51 at 50 and 88 at 100, with a decoy in 10 of 10 from 60. Small mazes
saturate: 10 x 6 tops out near 54, so size is part of difficulty. A 21 x 12 maze took
about 160 to 250 ms to make with 20 candidates on the desktop; 12 cuts that by about 40%.
The web build's time is not measured yet; the expectation that it stays quick is a guess
until a browser run records it.

**Alternatives weighed.**
- Keep the backtracker and only move the goal: longer routes, but still one obvious
  corridor, and no control over how often a decoy occurs (one can occur by chance).
- Swap in Prim's method: many short dead ends, which the eye rules out quickly, and no
  dial between the two.
- Carve decoys by hand after generating: more control, more code; picking among
  candidates reached decoys in every measured case from 60.
- Loops (braiding): left out on the owner's word, 2026-12-19. They change how the hero's
  rules behave ("at a dead end, turn back" rarely fires; a wall follower can circle), so
  where loops come in is for the teaching ladder (block 4.1x).

**Forecloses.** Nothing. Old seeds keep their mazes.

**Reversible?** Yes: set a level's difficulty back to -1.

**Source.** The owner, 2026-12-19: "make a specific maze just more difficult", the
research note, and "That's always recommended ... if you make any decisions, record them,
and I'll review them". Whether harder mazes are more fun for her is untested
(core-rule 11).
