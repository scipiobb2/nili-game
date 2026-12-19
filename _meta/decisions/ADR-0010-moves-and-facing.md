---
title: ADR-0010 Absolute moves, and a hero that faces the way it last tried to go
type: decision
status: accepted
date_added: 2026-12-03
---

# ADR-0010: Absolute moves, and a hero that faces the way it last tried to go

> **Amended 2026-12-08 by `ADR-0030`:** the rules no longer read facing. Their "way back"
> is the tile the hero came from, so a bump changes nothing for them. Facing still follows
> every attempt and waits for interactions with the tile in front.
>
> **Reopened in part 2026-12-19 by `ADR-0040`:** the owner chose a visible facing with
> turns and "left, ahead, right" cards beside the "ways on" cards. "No turn-and-forward
> movement" no longer holds once that block is built; absolute moves stay for now, and
> whether the arrow keys stay absolute is decided in that block.
>
> **Amended 2026-12-19 by `ADR-0042`** (block 4.25): the arrow keys stay absolute; the start
> faces its first open way; "step" and "turn left/right" cards exist; the facing shows as
> a nose on the hero.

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

**Open.** Facing is stored and follows every attempt (built 2026-12-03); no rule reads it since `ADR-0030`. Showing it on the hero comes with the
hero's art (block 4.4) or the first interaction with the tile in front. Its event fields are added then
(`design/telemetry.md`).

**Reversible?** Yes until levels rely on facing.

**Source.** The owner's answer to design question 1 on 2026-12-03. That a blocked move
also turns the hero is the agent's recommendation, a reversible detail.
