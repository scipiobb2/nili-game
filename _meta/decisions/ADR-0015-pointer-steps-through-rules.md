---
title: ADR-0015 During a Go, a pointer steps through every rule
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0015: During a Go, a pointer steps through every rule

**Decision.**

- During a Go, a pointer moves down the rules one at a time, like a debugger's current
  line.
- A rule whose condition holds shows a tick and the word "yes", then its action plays on
  the maze. A rule whose condition fails dims and shows a cross and "no". Then the
  pointer moves on.
- Meaning never rests on colour alone: the tick, the cross and the word carry it.
- The core records each check as an event (for example "rule 3 checked, did not hold").
  The views only play those events back, so the simulation stays deterministic and
  replay and telemetry see what she saw.
- The pace has a speed control, like the bear's.

**Why.** Under plain `if`s (`ADR-0014`) one Go can move the hero several tiles. Without a
visible pointer the order of rules, and why a rule did nothing, cannot be seen. The owner
chose this on 2026-12-04, with one concern: where it is drawn (below).

**Open: where it is drawn.** The owner, 2026-12-04: the rule panel may not have room for
many rules, and may not be visible enough. The program might need its own area beside the
maze, with a view for designing, one for running and perhaps one for the bear's replay.
That layout is the next decision of this `/design`; this record covers only the pointer.

**Alternatives weighed.**
- Only the rules that act flash: faster, but skipped rules stay invisible.
- A thought bubble over the hero with the acting rule: keeps eyes on the maze, but hides
  the order. It may be added on top later.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer to decision C of the execution-model `/design`,
2026-12-04.
