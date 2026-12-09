---
title: ADR-0029 Queuing plain moves in advance is parked, not a core stage
type: decision
status: accepted
date_added: 2026-12-08
---

# ADR-0029: Queuing plain moves in advance is parked, not a core stage

**Decision.** The Recorder stage as first planned (press arrows to fill a queue, the hero
does not move, then Go runs the queue) is parked. It is a mechanism the game may add
later, not a core stage. Block 4.2 and requirement R2 are parked with it. Where the
player meets planning ahead, if at all, is for the teaching ladder (block 4.1x).

**Why.** The owner, 2026-12-08: it is "a mechanism that we might want or not", and it does
not contradict the game, since she can always move by hand. The owner's hypothesis, to be
tested in play: moving by hand may come to feel like wasted time or points, which would
make setting moves in advance, perhaps at a price, worth having.

**Alternatives weighed.**
- Build block 4.2 now and place it in the ladder: sequences before rules, as
  `design/vision.md` planned. Costs a new mode before the ladder is known.
- Count the bear's replay (E1) as the Recorder stage and close 4.2: no planning ahead at
  all, and requirement R2 would have to be rewritten.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer to the open decision raised by the governance revisit
(`_meta/plans/bootstrap.md`, Open decisions, 2026-12-08).
