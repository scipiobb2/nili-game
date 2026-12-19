---
title: ADR-0037 Maze looks are style files over the same grid
type: decision
status: accepted (taken on recommendation, owner to review)
date_added: 2026-12-19
---

# ADR-0037: Maze looks are style files over the same grid

**Decision.** How a maze is drawn is a `MazeStyle` file in `data/styles/`: floor and wall
colours, grid lines, and which `WallPainter` draws the walls, with its stroke width and
wobble. Two painters exist: blocks (each wall tile a square, the old look) and lines
(strokes through the wall tiles' centres, joined to their neighbours, with an optional
hand-drawn wobble fixed by position). Four looks ship: Blocks, Lines, Hedge and Sketch.
A new design is a new file, or a new painter subclass when no painter draws it.

Every look is a skin: it keeps the square grid and its four ways, so the hero's rules and
chalk work unchanged. Each look keeps walls and floor far apart in lightness, checked in
greyscale (`game/tests/visual/play-check-maze.md`). The level stays in Blocks; `M` in the
maze lab switches looks. Which level uses which look is for the teaching ladder (4.1x) and
the art sources.

**Now and later, from the research's catalogue (`design/maze-research.md`).**
- Now: the style format and four drawn-by-code looks.
- Next, when wanted: a picture mask (the maze fills an outline), patterned or op-art
  walls, sparse decoy islands. All are skins; the mask is a generator change.
- With art (the plan's open decision on art sources, block 4.4): themed paths such as
  roads, pipes and rivers with scenery, and tiles drawn in a `TileMapLayer`.
- Much later, each its own decision: new shapes (hex cells, rings, bridges, floors,
  one-way doors, teleports). Each changes what "the way ahead" means for the rules.
- Point of view stays top-down: it fits plan-then-run, and isometric or three-quarter views
  hide tiles she needs to plan.

**Why.** The owner, 2026-12-19: the clean drawing makes mazes easy, maze books look more
interesting and harder, and they want a stack of designs and a way to deliver them.

**Alternatives weighed.**
- Look and maze in one file per level: couples a drawing to a level and repeats it.
- Shader or texture looks now: need art and tools the project has not chosen.
- Hex or bridge mazes first: the most different, but they change the rules engine and
  what she programs, which belongs to the teaching ladder.

**Forecloses.** Nothing; the old look is the Blocks file.

**Reversible?** Yes.

**Source.** The owner, 2026-12-19, and "That's always recommended ... record them, and
I'll review them".
