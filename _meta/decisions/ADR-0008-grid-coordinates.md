---
title: ADR-0008 Grid coordinates and move directions
type: decision
status: accepted
date_added: 2026-12-02
source: _meta/archive/2026-01-sprint-era/docs/adr/ADR-001-grid-coordinates.md (accepted in Sprint 1, 2026-01)
---

# ADR-0008: Grid coordinates and move directions

**Decision.** The grid uses screen coordinates with the origin at the top-left tile.

- `+x` is right and `+y` is down, as in Godot 2D.
- A tile is an integer `Vector2i(x, y)`. Start, goal and walls use the same space.
- Moves: `move_up` is `(0, -1)`, `move_down` is `(0, 1)`, `move_left` is `(-1, 0)`,
  `move_right` is `(1, 0)`.
- A grid of width 5 and height 4 has valid tiles `x` 0–4 and `y` 0–3. A move outside is
  blocked with the reason `OUT_OF_BOUNDS`, never wrapped or clamped.
- Any other offset, such as `(1, 1)` or `(2, 0)`, is not a move: the core blocks it with the
  reason `INVALID_DIRECTION` and the hero stays put. Added 2026-12-02, after a review found
  the core accepted diagonals and jumps; only the input layer had limited them.

**Examples.** The top-left tile is `(0, 0)`; its right neighbour is `(1, 0)`; the tile
below is `(0, 1)`. From `(2, 3)`, `move_left` then `move_up` lands on `(1, 2)`. A wall at
`(4, 1)` blocks `move_down` from `(4, 0)`.

**Why.** One convention for the core, the views and level data avoids mirrored axes and
off-by-one bugs, and matching Godot's own axes keeps the views simple.

**Where it lives.** `MovementService` and `GridWorld` in the core;
`ManualInputAdapter` maps actions to these offsets. Test fixtures and level data use
`Vector2i` literals in this space.

**Open.** Whether the hero also gets a facing direction for a Turn command (plan, Open
decisions). This record covers absolute moves only.

**Reversible?** Only at the cost of touching every level and test. Treat as fixed.

**Source.** The 2026-01 ADR-001, checked against the code on 2026-12-02: the offsets and
bounds rule match.
