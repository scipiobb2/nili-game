---
title: ADR-0047 What the lamp has shown is what the hero knows
type: decision
status: accepted (taken on recommendation in backlog mode, owner to review)
date_added: 2026-12-20
---

# ADR-0047: What the lamp has shown is what the hero knows

**Decision.** For block 4.20 (`design/exploring-in-the-dark.md`, section 1). The hero keeps
a map of every tile its lamp has lit on this run, walls included. The remembered lamp on
screen draws that map. The lamp's reach (1, 2, 3 or 5 steps of walking) is the hero's
range. Only the lamp and the pet (`ADR-0048`) add tiles to the map; every card about a
tile not next to the hero reads the map and adds nothing. A remembered tile stays known
after the lamp moves on. Where the map does not know, the card answers "no", and its
sentence says "that I know of". The player's view (full map, remembered lamp, lamp only)
changes only what is drawn, never what the hero knows.

The map lives in the core beside the breadcrumbs, so runs stay deterministic (core-rule 9).
It changes only by core events in the run's event list, each naming the tiles it made
known: the run's start, each move that lands, the pet's return, a reach change, and a
restart or new maze (which starts an empty map). A reach change is accepted only between
Gos. The playback reveals tiles with the event that found them. The reach at the start is
in the run log's header, and the local run log, not telemetry, is what replays the map
exactly. Both hero libraries keep the same map, and stored cases compare every known tile
and what it is after each event (`ADR-0031` widened). The order and the checks are
`design/exploring-in-the-dark.md`, section 1. This answers `ADR-0038`'s later question
"whether the hero's rules may read what the player has seen": yes, because the two are the
same map.

Until block 4.32 is built, today's behaviour holds: the lamp is drawing only and the rules
sense only the neighbouring tiles (`ADR-0011`, `ADR-0038`).

**Why.** Since `ADR-0046` the player sees the remembered lamp. If the hero knew less (its
four neighbours), the memory and looking cards would have nothing on screen to point at.
If it knew more (the whole maze), the dark would hide nothing from the program. One map
makes the board an honest picture of the hero's memory.

**Alternatives weighed.**
- The hero senses only its neighbours, as today, and the lamp stays drawing only: simplest,
  but "a dead end ahead" would have to see through the dark the player sees.
- Cards see the real maze within a fixed distance, apart from the lamp: two ranges to learn,
  and the screen would not show what a card can know.
- The map follows the player's view: switching to the full map would change a run, which
  breaks replay and makes the view a cheat.

**Forecloses.** A card that knows a far tile the hero has never lit. A later item (a map
found in a chest, `design/maze-research.md`) would add to the map, not bypass it.

**Reversible?** Yes, before the cards that read the map are built (block 4.32 onward).
After, each such card would need a new meaning.

**Hypothesis.** Whether she reads the dark as "the hero does not know" is for play
(core-rule 11).

**Source.** Block 4.20's questions; the owner, 2026-12-20, on how far you can look and send.
