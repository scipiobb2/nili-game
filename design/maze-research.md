---
title: Maze research, difficulty, style and visibility
type: design
status: active
date_added: 2026-12-19
source: three research passes on 2026-12-19, asked by the owner (mazes feel too easy and too plain); web sources cited inline
---

# Maze research: difficulty, style and visibility

The owner, 2026-12-19: even the big mazes are "super clear how to solve", and the clean
drawing makes them easier. Wanted: harder mazes on a dial (easy first, harder later), a
stack of 10 to 20 maze-book designs, and a look at limiting what the player sees.

This is reference, not a decision. Anything adopted moves into a decision record or the
plan. Claims marked **guess** are the researchers' judgement, not a source. Adopted on
2026-12-19: `ADR-0036` (difficulty), `ADR-0037` (looks), `ADR-0038` (the lamp).

## Three separate dials

| Dial | What it changes | Touches |
|---|---|---|
| **Difficulty** | The maze graph: branches, dead ends, decoys, loops, where the goal is | `MazeGenerator` only |
| **Style** | How the same graph is drawn, or a new graph shape | `WorldView` (skin) or the core (new shape) |
| **Visibility** | What the player sees of the maze | `WorldView`, and `ADR-0011` (the player sees the whole maze), amended by `ADR-0046` (the remembered lamp is the default, 2026-12-20) |

## Why the mazes were easy (before 2026-12-19)

Until 2026-12-19, `game/src/logic/maze_generator.gd` was a recursive backtracker on a square
grid, start top-left, goal bottom-right; what it does now is `ADR-0036`. That algorithm gives the fewest dead ends (about 10% of cells)
and long winding corridors, so the eye follows the one long river to the exit
([Pullen](https://www.astrolog.org/labyrnth/algrithm.htm),
[Buck](http://weblog.jamisbuck.org/2011/2/7/maze-generation-algorithm-recap)).

## Difficulty: what drives it

Sources agree on the drivers: the number of decisions on the true route, the length of
the false branches, how winding the route is, and decoys near the goal
([1986 report](https://apps.dtic.mil/sti/pdfs/ADA170651.pdf);
[McClendon 2001](https://archive.bridgesmathart.org/2001/bridges2001-213.html);
[Pullen](https://www.astrolog.org/labyrnth/algrithm.htm)). Primary children aged 7 to 12
solve by ruling out dead ends, simulating a path and recording decisions
([Azbuki study](https://journals.azbuki.bg/mathinfo/the-maze-solving-strategies-of-primary-school-students/pdf),
from a search summary). No child-specific difficulty model was found.

### Generator levers

- **Growing tree** with one number, the chance of taking the newest cell versus a random
  one: 1.0 behaves like the backtracker (long rivers), 0.0 like Prim's (many short dead
  ends). One dial, seeded, deterministic.
- **Goal at the farthest cell** by path length (two breadth-first searches).
- **Decoys near the goal:** a long dead end that ends within a few cells of the goal.
  Generate and check, or extend a dead end by carving. **Guess:** this costs the solver
  the most time.
- **Braiding:** knock out a share of dead ends to make loops. Loops can defeat wall
  following. Trémaux's method still solves them, but it counts how often each passage was
  walked; the game's chalk today is one mark per tile, which cannot tell a first walk from
  a second, so loops would need a richer mark. It can also make a maze easier, since fewer
  dead ends need ruling out (**guess**; no data).
- **Generate and select:** derive N seeds from the maze's seed, score each, keep the one
  nearest a target difficulty. Stays deterministic.

### Metrics a generator can compute (proposed by the research)

All from the grid graph. Thresholds are **guesses** to tune by play. The shipped measures
differ in detail (raw counts against caps, a decoy of depth 12 within 4 steps, start and
goal left out of dead ends); their single definition is `game/src/logic/maze_analyzer.gd`
with `game/src/config/maze.tres`.

| Id | Metric | Definition |
|---|---|---|
| M1 | Tortuosity | Route length / Manhattan distance start to goal |
| M2 | Decisions | Route cells with at least one side exit, per 100 route cells |
| M3 | Deepest false branch | Largest side branch, as a share of all cells |
| M4 | Decoy near goal | A side branch of depth at least 10 that comes within 3 cells of the goal (yes/no, or its depth) |
| M5 | Dead-end density | Dead-end cells / all cells |

A difficulty score is a weighted sum of the normalised metrics; no published weights exist.

## Style: the catalogue

Source for the classes: Walter Pullen's Think Labyrinth
([classification](https://www.astrolog.org/labyrnth/algrithm.htm),
[maze types](https://www.astrolog.org/labyrnth/maze.htm)). **Skin** keeps the square grid
and the hero's up/right/down/left; **shape** changes the neighbours. The rules are relative to the
hero and work on any shape; the world model, the controls and the pictures must change (`ADR-0037`).

| Style | Class | Why it is harder or more fun |
|---|---|---|
| Thick walls, wall-as-art (hedge, brick) | Skin | Paths and walls look alike ([Phillips](https://en.wikipedia.org/wiki/Dave_Phillips_(maze_designer))) |
| Op-art, patterned walls | Skin | Pattern camouflages corridors |
| Wobbly, hand-drawn walls | Skin | Hides the grid's regularity |
| Picture or shape mask (an animal, a word) | Skin | The reveal; cells outside the mask are wall |
| Themed path: road, river, pipe, vine, with scenery | Skin | Clutter hides edges; **guess:** best fun for effort with children |
| Shaded walls with height | Skin | Mostly decoration |
| Sparse, unconnected islands | Skin | Decoys |
| Braid (loops) | Skin in drawing, but changes how rules behave | Defeats wall following |
| Weave (bridges over and under) | Shape | A crossing tile holds two passages |
| Several floors with stairs | Shape | Adds up and down |
| Hex cells | Shape | 6 neighbours |
| Triangle cells | Shape | 3 neighbours, facing flips |
| Circular rings | Shape | Variable neighbours |
| Crack, organic, Voronoi | Shape | No grid at all |
| Wrap-around edges | Shape | Edges join |
| One-way doors, teleports | Shape | Directed links; a rule to learn |
| Unicursal labyrinth | Not a puzzle | One path, no choices |

**Point of view (low confidence, no sources):** top-down is the maze-book standard and
fits plan-then-run. Isometric and three-quarter views hide tiles behind walls; that this
adds difficulty but hides what a child needs to plan is a **hypothesis** for play.

## Visibility: the dial

Roughly from full sight to least. The first five each leave the player to remember more
(a **hypothesis**, not measured); scouts give some sight back, at the cost of storing what
they report
([Nystrom on field of view](https://journal.stuffwithstuff.com/2015/09/07/what-the-hero-sees);
[roguelike tutorial](https://tomassedovic.github.io/roguelike-tutorial/part-4-fov-exploration.html)):

1. **Full map** (today).
2. **Permanent reveal:** a tile, once seen, stays drawn (an auto-map).
3. **Hand-drawn map:** the player maps it ([Etrian Odyssey](https://retronauts.com/article/611/etrian-odyssey-v-a-diy-tribute-to-the-art-of-game-mapping?amphtml=1)).
4. **Fading memory:** seen tiles dim over time unless marked.
5. **Light radius or line of sight** at the hero; a radius of 1 is what the hero already senses.
6. **Scouts:** a tool looks a few steps ahead and reports back.

No study of children under partial top-down view was found; that evidence has to come
from our own play. Young children often cannot retrace a 12-turn route on the first try
([Lingwood et al. 2017](https://discovery-pp.ucl.ac.uk/id/eprint/1576523/1/Lingwoodetal2017JECP.pdf),
from a search summary).

**Fit with what she programs (reasoning, not sourced):** wall following needs no map at any
level. Chalk becomes wanted under fading memory or a small radius with loops. A map
dictionary becomes wanted when scouts report back, or when the display forgets. With
permanent reveal the game holds the map for the player, so only the hero lacks one.

## Gaps

- McClendon's and Kim and Crawfis's formulas were not read in full.
- Maze-book artists beyond Dave Phillips (Roger Moreau, Christopher Berg) were not found.
- Whether braiding or partial visibility is fun for her: only play can say.
