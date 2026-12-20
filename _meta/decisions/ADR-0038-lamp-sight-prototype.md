---
title: ADR-0038 A lamp that limits what the player sees, as an owner prototype
type: decision
status: accepted (owner prototype, taken on recommendation, owner to review)
date_added: 2026-12-19
---

# ADR-0038: A lamp that limits what the player sees, as an owner prototype

> **Amended 2026-12-20 by `ADR-0046`:** the game opens in the remembered lamp, not the full map. **Superseded in part by `ADR-0047` (block 4.32, built 2026-12-20):** the lamp's memory is in the core and is what the hero knows, so "a view matter only" below no longer holds for the remembered tiles. `ADR-0047` answers the later question "whether the hero's rules may read what the player has seen". The view switch itself stays drawing only.

**Decision.** The maze lab's `V` switches what the player sees between the full map (the
default, `ADR-0011` unchanged), a lamp whose lit tiles stay on the map dimmed once it moves
on, and a lamp that shows only what it lights now. `L` steps the lamp's size through
1, 2, 3 and 5 (`config/maze.tres`). The lamp lights every floor tile within that many steps
of walking, so light follows corridors and never shines through a wall, plus the walls
touching them. The exit lights the whole maze, so the map editor and the bear's walk work
as before; a restart forgets what the lamp showed. Changing the mode or size keeps what was
seen and the exit's light.

It is a view matter only (`Sight` in `views/world/`, `Lamp` in `logic/`): the core, the
hero's rules and the run do not change, so determinism holds (core-rule 9). No level
turns it on.

**Now and later, from the research (`design/maze-research.md`).**
- Now: the full map, the remembered lamp and the lamp alone, for the owner to play.
- Later, once the owner has played it: fading memory (seen tiles fade unless chalked),
  scouts that look ahead and report back, a map as something found or drawn, and whether
  the hero's rules may read what the player has seen. Each changes what she needs to
  program, so each is for the teaching ladder (4.1x) and a decision of its own.

**Why.** The owner, 2026-12-19: limiting what you see changes a maze even when it is
small, and the lamp's size or tools to look ahead are mechanisms worth trying. Playing it
is cheaper than arguing it: the owner's play settles controls and build order, not
teaching claims (core-rule 11).

**Alternatives weighed.**
- Change `ADR-0011` now, so mazes are dark by default: decides a core teaching question
  before anyone has played it.
- Light by straight distance: shines through walls, which reads wrong in a maze.
- Light by line of sight: shows long corridors but needs a ray cast per tile; walking
  distance is simpler and close enough to try.
- Build fading or scouts now: they need rules for what the hero knows, which is the
  ladder's question.

**Forecloses.** Nothing.

**Reversible?** Yes; the default stays the full map.

**Source.** The owner, 2026-12-19, on "whether it's always a full information game or
not", and "That's always recommended ... record them, and I'll review them".
