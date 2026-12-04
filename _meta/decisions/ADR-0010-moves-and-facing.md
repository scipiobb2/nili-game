---
title: ADR-0010 Absolute moves, and a hero that faces the way it last tried to go
type: decision
status: accepted
date_added: 2026-12-03
---

# ADR-0010: Absolute moves, and a hero that faces the way it last tried to go

**Decision.** Movement uses absolute commands: `move_up`, `move_down`, `move_left`,
`move_right`, matching the arrow keys (`ADR-0008`). There is no turn-and-forward
movement. The hero also has a **facing**: one of up, down, left, right. Every move
attempt turns the hero to face that direction, including a blocked one, so bumping into a
wall leaves the hero facing it.

**Why.** Absolute moves are the intuitive choice for an 8-year-old: arrow keys and commands
match one to one, and the recorder stage adds one idea, not two. The owner wants a world
where orientation matters later: pressing a button means facing it, reading a sign means
facing it, effects can come from the front, back or sides. Facing gives that without
making movement relative.

**What it enables later.** Interactions with the tile in front (press, read, open);
"walk into the button" works as a blocked move that leaves the hero facing it. Sensors
such as `look_ahead()` read the tile the hero faces.

**Alternatives weighed.**
- Turn and forward (Lightbot, Python's `turtle`): teaches relative direction, but breaks
  the arrow-key match and adds a known stumbling point at this age.
- Absolute moves with no facing: simplest, but forecloses front-facing interactions.

**Open.** When facing is built: with the first interaction that needs it, or with the
hero's art (block 4.4), whichever comes first. Its event fields are added then
(`design/telemetry.md`).

**Reversible?** Yes until levels rely on facing.

**Source.** The owner's answer to design question 1 on 2026-12-03. That a blocked move
also turns the hero is the agent's recommendation, a reversible detail.
