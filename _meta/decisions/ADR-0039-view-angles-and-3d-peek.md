---
title: ADR-0039 View angles in 2D, and a 3D peek, as owner prototypes
type: decision
status: accepted (owner prototype; the owner's yes to the recommendation)
date_added: 2026-12-19
---

# ADR-0039: View angles in 2D, and a 3D peek, as owner prototypes

**Decision.** The maze lab's "View" row offers four views. The default stays Top, so
`ADR-0037`'s top-down point of view is unchanged for her until play says otherwise.

- **Top:** the board as before.
- **Tilted:** squashed top to bottom (`tilted_squash`, 0.62), walls standing up
  (`wall_height`, 0.45 of a tile).
- **Diamond:** turned 45 degrees and squashed (`diamond_squash`, 0.55), walls standing up.
- **3D peek:** the same maze built from blocks in Godot's 3D, with a camera that circles
  it. Drag to turn, the wheel to come closer. The hero is a ball that follows the 2D hero
  live. It shows no chalk, route, lamp or bear, and it covers the board while shown.

The 2D angles are one linear map applied to the board (`ViewAngle`), so the hero, chalk,
route, fog and dashed way back turn with it. Only standing walls need their own drawing:
the Blocks look draws each wall as a block, darker sides and a lighter top, far walls
first (`BlockWallPainter.paint_raised`). The line looks stay flat and turn with the view.
Walls the lamp hides are not drawn, so their tops never show through the fog. The hero
is always drawn on top, even behind a wall.

The arrow keys keep moving along the grid. In the Diamond view a compass beside the
"Maze lab" button names where each key goes on screen ("Up" points up and to the right).
All of it is drawing only: the core, the rules and the run do not change (core-rule 9).

**Why.** The owner, 2026-12-19: a view other than from above makes mazes "more cool and
interesting and not that easy", and they asked for a sneak peek of 3D. They agreed to the
recommendation: 2D angles first, as about one block of work; 3D only as a peek, since a full
3D game means rebuilding the hero, bear, chalk, route, fog and way back in 3D (several
blocks). Whether an angle makes a maze harder or more fun for her is a hypothesis for play
(core-rule 11), as is whether grid-aligned keys in the Diamond view confuse her.

**Alternatives weighed.**
- Full 3D now: the real thing, but several blocks before knowing angles are worth it.
- Arrow keys that follow the screen in the Diamond view: each key would sit between two
  grid directions, so a press is ambiguous.
- Walls standing up for the line looks too: strokes with height need their own geometry;
  left until a look calls for it.

**Forecloses.** Nothing; Top is the default and every view is drawing only.

**Reversible?** Yes.

**Source.** The owner, 2026-12-19: "I agree with all the recommendations ... let's start
with the 2D angles", and "show me an example of the 3D ... a sneak peek".
