# Maze lab play check for the dead-end goal, 2026-12-20

`ADR-0050`: below difficulty 30 the goal is the dead end nearest the far corner. Godot 4.7.2,
1600x900, the window in front.

## Printed lines

All matched the procedure, ending `PLAY CHECK DONE at 1,3`.

## Seen

- m04 (difficulty 20): pass. The flag in the far corner, a dead end: its only open side is
  on its left (corrected after push review 2026-12-21, checked by rebuilding the maze: tile
  (41, 23), open only to the left), so nothing lies behind it. Score 42, 7 choices on the
  route, dead ends 6%.
- The rest as in `2026-12-20-hero-map.md`.

## Measured outside the check

A throwaway probe over 200 seeds of each E1 maze (`e1_maze_1` to `_3`) counted the floor
reachable only through the flag: 0 at difficulties 20, 50 and 80. Before the change it was
173 of 200 mazes at difficulty 20 (19% of the floor on average, 49% at worst).
