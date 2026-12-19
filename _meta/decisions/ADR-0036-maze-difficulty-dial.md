---
title: ADR-0036 A difficulty dial for generated mazes
type: decision
status: accepted (taken on recommendation, owner to review)
date_added: 2026-12-19
---

# ADR-0036: A difficulty dial for generated mazes

**Decision.** A generated level carries a `difficulty` from 0 to 100 (`LevelData`). It sets
the recipe and then picks a maze:

- The generator is a growing tree whose one number, the chance of carving on from the
  newest cell, runs from the backtracker's long corridors (1.0 at difficulty 0) to a
  branchier mix (0.5 at 100).
- From 30, the goal moves to the tile farthest from the start by walking.
- From 60, a maze with a decoy is preferred: a false branch at least 12 tiles deep that
  leaves the route at least 12 steps before the goal and ends within 4 straight steps of
  it.
- `MazeMaker` makes 12 candidates from seeds drawn from the maze's seed, measures each
  (`MazeAnalyzer`: route length and how winding it is, choices on the route, deepest false
  branch, decoy depth, dead-end share), and keeps the one whose score is nearest the
  difficulty; a wanted decoy comes first.
- The three E1 mazes are set to 20, 50 and 80. A level without the field (`-1`) makes
  exactly the maze it made before, pinned by a golden test, so seeds already played and
  recorded rebuild the same maze.
- Telemetry's `level_start` carries `maze_difficulty` beside `maze_seed`, since a seed
  alone no longer rebuilds a maze.
- The maze lab (`[` and `]`, `I` for the readout) lets the owner try any difficulty on the
  maze in front of them; "Next maze" returns to the level's own. It is the owner's tool and
  the controls hint does not name it.

All tunables are in `config/maze.tres`; the score's caps and weights are first guesses.

**Why.** The owner, 2026-12-19: even the biggest maze was "super clear how to solve". The
backtracker makes the fewest dead ends of the common methods, about 10% of cells, so the
eye follows one long corridor to a goal always in the far corner
(`design/maze-research.md`). The owner asked for longer, more complex false paths that
come near the goal, and a way to make a maze harder on a ladder.

Measured on 2026-12-19, 10 seeds each: on 21 x 12 the chosen maze's mean score was 27 at
difficulty 0, 51 at 50 and 88 at 100, with a decoy in 10 of 10 from 60. Small mazes
saturate: 10 x 6 tops out near 54, so size is part of difficulty. A 21 x 12 maze took
about 160 to 250 ms to make with 20 candidates; 12 keeps "Next maze" quick on the web.

**Alternatives weighed.**
- Keep the backtracker and only move the goal: longer routes, but still one obvious
  corridor and no decoys.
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
