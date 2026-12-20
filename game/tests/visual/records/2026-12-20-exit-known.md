# Editor play check for the exit cards, 2026-12-20

Block 4.33: "exit known" and "head for the exit". Godot 4.7.2, 1600x900, the window in
front. The procedure gained one shot (01d) and one printed line.

## Printed lines

All matched the procedure, the new `WHEN CARDS condition exit_known=true` included, ending
`EDITOR CHECK DONE overlay=false hero=0,2`.

## Seen

- 01d: pass. When cards only, under "Around me", "Facing" and "Memory". Memory reads
  "Where I have been, and what my lamp has shown me." and holds "been here" and "exit
  known": walls left and right of the hero, the way back dashed, the flag two tiles off,
  top left, round a corner.
- 02: pass. Move ends with "step to the exit" (a straight arrow to a flag) and "head for
  the exit" (a route with one corner to a flag); the corner tells them apart without colour.
- The rest as in the record `2026-12-20-hero-map.md`.

## Found while building

- The "new" badge depends on the progress file the automated tests also write, so the
  printed line names whether the card is offered, not whether it is badged. In the owner's
  game the badge shows, since the owner's progress file has not seen these cards.
