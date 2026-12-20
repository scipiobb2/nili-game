---
title: ADR-0046 The remembered lamp is the game's normal mode
type: decision
status: accepted (the owner, 2026-12-20); the first rungs' full map taken on recommendation (owner to review)
date_added: 2026-12-20
---

# ADR-0046: The remembered lamp is the game's normal mode

**Decision.** What the player sees is, by default, the remembered lamp of `ADR-0038`: the
lamp lights the tiles near the hero, and lit tiles stay on the map, dimmed, once it moves
on. The full map stays one switch away (`V` in the maze lab), so the change can be taken
back. This amends `ADR-0011` ("the player sees the whole maze"): the hero still senses
only its neighbours; the player now sees what the lamp has shown, not the whole maze.

Taken on recommendation (owner to review): the first rungs of the teaching ladder keep the
full map, because solving a hard maze by eye is the fun `ADR-0011` was chosen for. Which
rung first turns the lamp on is the teaching ladder's question (block 4.1x). The lamp's
size stays the maze lab's current default.

**Why.** The owner, 2026-12-20: "let's make the lamp thing the normal mode. And we can
always switch back." Hiding the maze is what a paper maze cannot do (block 4.20), and in
the dark the memory and looking-ahead cards have a point: "a new tile seen", "a crossroads
not yet explored", "look ahead" mostly repeat what the player already sees on a full map.

**What it unblocks.** Block 4.20 (memory, data structures and exploring in the dark) and
block 4.26 (looking ahead) waited on this decision. Block 4.31 makes the lamp the default
where she plays.

**Alternatives weighed.**
- Keep the full map as the default and the lamp as a twist on some levels (`ADR-0011`'s
  "Forecloses: nothing"): keeps solving by eye, but leaves the memory cards without a
  reason on most levels.
- The lamp everywhere, the first rungs included: simpler, but the first rungs teach
  planning a route the player can see; a dark first maze makes that harder.
- The lamp alone, without remembering: harder still, and it puts memory on the player
  before the hero has any.

**Forecloses.** Nothing. The full map stays one switch away, and `ADR-0038`'s later
mechanisms (fading memory, scouts, a found map) stay open for block 4.20.

**Reversible?** Yes. Levels designed for the dark would need a look again if it were
reversed.

**Not a teaching claim.** Whether the dark helps her learn is a hypothesis until a recorded
playtest (core-rule 11).

**Source.** The owner, 2026-12-20, answering the plan's open decision "Is the lamp the
game's normal mode?" (asked 2026-12-19).
