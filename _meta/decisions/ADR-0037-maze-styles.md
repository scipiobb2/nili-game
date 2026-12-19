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
A new design is a new file listed in the maze lab's `STYLE_PATHS`; a look no painter draws
also needs a `MazeStyle.Painter` entry, a `WallPainter` subclass and a case in
`WallPainter.for_style`.

A style changes only the drawing: every walkable tile and every move stays as it was, so
the hero's rules and chalk work unchanged. Each look keeps walls and floor far apart in
lightness, checked in greyscale for all four looks (`game/tests/visual/play-check-maze.md`).
The level stays in Blocks; `M` in the maze lab switches looks. Which level uses which look
is for the teaching ladder (4.1x) and the art sources.

**Now and later, from the research's catalogue (`design/maze-research.md`).**
- Now: the style format and four drawn-by-code looks.
- Next, when wanted, as a style: patterned or op-art walls.
- Next, when wanted, as a generator change, not a style, since they change which tiles are
  walkable: a picture mask (the maze fills an outline) and sparse decoy islands.
- With art (the plan's open decision on art sources, block 4.4): themed paths such as
  roads, pipes and rivers with scenery, and tiles drawn in a `TileMapLayer`.
- Later, each its own decision: new shapes (hex cells, rings, bridges, floors, one-way
  doors, teleports). Corrected 2026-12-19 on the owner's challenge: the rules are already
  relative to the hero ("one way on", "dead end", "take it", "turn back", "chalk it"), so
  they work on any shape unchanged. The cost is elsewhere: the world model stores walls as
  tiles of a square grid and needs cells and links; four arrow keys cannot name six
  directions; and the log strip, the Code view's `hero.move_up()`, the bear's route and the
  rule-card pictures name compass directions. Block 4.17.
- Point of view stays top-down for these prototypes: it is the maze-book standard and
  fits plan-then-run. That isometric or three-quarter views would hide tiles she needs to
  plan is a hypothesis, not a finding (core-rule 11). Since 2026-12-19 the maze lab also
  offers Tilted and Diamond views and a 3D peek for the owner to try (`ADR-0039`); Top
  stays the default.

**Why.** The owner, 2026-12-19: the clean drawing makes mazes easy, maze books look more
interesting and harder, and they want a stack of designs and a way to deliver them.

**Alternatives weighed.**
- Look and maze in one file per level: couples a drawing to a level and repeats it.
- Shader or texture looks now: need art and tools the project has not chosen.
- Hex or bridge mazes first: the most different, but they need a new world model,
  controls for more ways than four, and new pictures (block 4.17), before any of it plays.

**Forecloses.** Nothing; the old look is the Blocks file.

**Reversible?** Yes.

**Source.** The owner, 2026-12-19, and "That's always recommended ... record them, and
I'll review them".
