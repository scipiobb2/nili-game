---
title: ADR-0035 A rule checked too early is marked "too late"
type: decision
status: accepted (owner prototype)
date_added: 2026-12-08
---

# ADR-0035: A rule checked too early is marked "too late"

**Decision.** During a Go, after each move the hero's rules make, every rule that already
said no in this pass and would say yes where the hero now stands is marked missed, once
per pass. The core records it as a `rule_missed` event (kept in the core's stream, like
`rule_checked`; not sent as telemetry). The playback shows it on that rule's card as a
hollow tick and the words "too late", replacing its "no"; the card stays dimmed. The Code
view ends that rule's line with `# no, then yes: too late`. It says what happened and never
how to fix it.

**Why.** The owner's play of 2026-12-08 (block 4.7): with the starter rules on, the hero
walked into a dead end and turned back without chalking, which looked like a bug. Rule 1
was checked one tile early, and rule 3 turned back in the same Go. The owner wanted an
indicator rather than automatic reordering, and asked that it stay hard enough. Whether it
helps her find a working order is untested (core-rule 11); when it fades is for the
teaching ladder (4.1x).

**Alternatives weighed.**
- Reorder the rules automatically, moves first: hides that order matters, and some
  actions belong before a move.
- Order hints per action, turning to a warning: helpful, but each action needs its own rule
  of thumb, and it hands her the answer.
- Marking only at the end of the Go: misses the owner's case, since the hero had already
  turned back out of the dead end.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's "yes, build the missed mark as a prototype", 2026-12-08, on the
recommendation in block 4.7.
