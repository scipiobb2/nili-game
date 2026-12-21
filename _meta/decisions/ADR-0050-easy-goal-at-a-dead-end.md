---
title: ADR-0050 An easy maze's goal is the dead end nearest the far corner
type: decision
status: accepted (the owner, 2026-12-20: "build the dead-end fix"); the details taken on recommendation (owner to review)
date_added: 2026-12-20
---

# ADR-0050: An easy maze's goal is the dead end nearest the far corner

**Decision.** Amends `ADR-0036`. Below `farthest_goal_from` (30), the goal is no longer the
far corner tile but the dead end nearest it: a floor tile with one open neighbour, the start
left out, nearest in steps across and down, ties to the first in reading order. From 30 up
nothing changes: the goal is the tile farthest from the start, which in a maze without loops
is always a dead end. So at every difficulty the whole maze lies before the flag.

The setting `easy_goal_at_dead_end` in `config/maze.tres` turns it on; off gives the far
corner again. The maze settings version is 2 (`MazeConfig.generator_version`): a seed makes
a different maze than under version 1, and run logs and telemetry name the version. Old
mazes made without a difficulty (`LevelData.LEGACY`) keep their corner goal; no shipped
level uses them.

**Why.** The owner, 2026-12-20, on run `a855cfaf` (`e1_maze_1`, difficulty 20): a part of
the maze lay after the flag, reachable only through it, which wastes the maze. Measured
over 200 seeds each: at difficulty 20, 173 mazes had floor behind the goal, 19% of the floor
on average and 49% at worst; at 50 and 80, none. In that run 14 of 119 floor tiles were
behind the flag. After the change: none in 600 mazes.

**Alternatives weighed.**
- The farthest tile at every difficulty: one rule, but it makes easy mazes harder, against
  `ADR-0036`'s easy end of the dial.
- Keep the corner and wall off the branch behind it: the space stays dead, only closed.

**Forecloses.** Nothing; the setting brings the corner back.

**Reversible?** Yes, by the setting.

**Source.** The owner, 2026-12-20: "look at this run and the map ... a whole portion of the
maze being after the endpoint", then "push, then build the dead-end fix".
