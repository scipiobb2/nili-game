---
title: ADR-0046 The remembered lamp is the game's normal mode
type: decision
status: accepted (the owner, 2026-12-20); the first rungs' full map taken on recommendation (owner to review)
date_added: 2026-12-20
---

# ADR-0046: The remembered lamp is the game's normal mode

**Decision.** What the player sees is, by default, the remembered lamp of `ADR-0038`: the
lamp lights the tiles near the hero, and lit tiles stay on the map, dimmed, once it moves
on. The game opens in it; the full map is one click away (the maze lab's "Full map"
button, or `V` twice), so the change can be taken back. The sight she picks is kept when
she moves on to the next maze. This amends `ADR-0011` ("the player sees the whole maze"):
the hero still senses only its neighbours (until `ADR-0047` is built); the player now sees
what the lamp has shown, not the whole maze.

Taken on recommendation (owner to review): the first rungs of the teaching ladder keep the
full map, because solving a hard maze by eye is the fun `ADR-0011` was chosen for. Which
rung first turns the lamp on is the teaching ladder's question (block 4.1x). The lamp's
size stays the maze lab's current default.

How block 4.31 built it, taken on recommendation (owner to review), 2026-12-20:
- One setting, `start_sight` in `config/maze.tres` (0 full map, 1 remembered lamp, 2 lamp
  only), is what the game opens in. Switching the game back is that one line.
- No level is a first rung yet: today's levels are the E1 mazes the owner plays everything
  on. So the game launches in the lamp, and changing levels keeps the selected sight, until
  the teaching ladder (4.1x) marks its first rungs, which then get a per-level choice. A per-level setting now would be read by no
  level.
- The editor's Test tab keeps the full map: it is for seeing what a program does, not for
  exploring.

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
  planning a route the player can see; a dark first maze may make that harder (a
  hypothesis for play).
- The lamp alone, without remembering: harder still, and it puts memory on the player
  before the hero has any.

**Forecloses.** Nothing. The full map stays one click away, and `ADR-0038`'s later
mechanisms (fading memory, scouts, a found map) stay open for block 4.20.

**Reversible?** Yes. Levels designed for the dark would need a look again if it were
reversed.

**Not a teaching claim.** Whether the dark helps her learn is a hypothesis until a recorded
playtest (core-rule 11).

**Source.** The owner, 2026-12-20, answering the plan's open decision "Is the lamp the
game's normal mode?" (asked 2026-12-19).
