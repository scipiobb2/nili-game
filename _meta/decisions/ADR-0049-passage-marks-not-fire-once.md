---
title: ADR-0049 Going back without looping: passage marks, not a rule that fires once
type: decision
status: accepted (taken on recommendation in backlog mode, owner to review; it weighs the owner's own idea)
date_added: 2026-12-20
---

# ADR-0049: Passage marks, not a rule that fires once

**Decision.** For block 4.20 (`design/exploring-in-the-dark.md`, section 4). To let her
write "if I come back to a place I know, go back and try something else" without breaking
the walks that must go back, the hero gets marks on passage entrances, counted 0, 1, 2
(catalogue K3), and Trémaux's method as cards:

- The game marks: each time the hero goes through a passage end, leaving or arriving, that
  end gets one more mark, up to 2. She reads marks; she does not write them.
- "I came into a known place by a new way" (`new_way_into_known()`), used with today's
  "turn back". A known place is a tile the hero has stood on before (a breadcrumb); a new
  way is a passage end with no mark before this arrival.
- "Take the least-used way" (`take_least_used_way()`): a passage with no mark, else one
  marked once, never one marked twice; ties by the shared way order up, right, down, left.
  When every way is marked twice it does nothing.
- "A way not yet taken leads off here" (W9): helpful, not needed for the method.

The program, in one "repeat until stuck" block: if came into a known place by a new way,
turn back; else, take the least-used way. The "else" needs a card that does not exist yet,
"last otherwise" (catalogue S16): today's "otherwise" (`ADR-0025`) always has a condition
of its own. Block 4.34 builds S16, and stores the program as a case that reaches the goal
on a fixed looped maze in both hero libraries. The marks are drawn at the passage
entrances. Ariadne's thread (K5, a stack) comes after, for "go back to the last crossroads
with a way not taken". The details are `design/exploring-in-the-dark.md`, section 4.

**What it promises.** Trémaux's method reaches a reachable goal when it runs from the start
of a run with no marks yet and nothing else moves the hero in between. Walking by hand
first can leave marks that defeat it (in a three-tile corridor, to the middle and back
marks the start's only way twice); block 4.34 tests that case separately. The game's own
limit of 500 rounds for "repeat until stuck" (`ADR-0024`) can stop a very large maze
first, so the cards promise the method, not that one Go always arrives.

**Why.** "Been here" (W8) is true both when the hero loops into a known place and when it
walks back from a dead end on purpose, so a tile-level memory cannot tell them apart. The
passage it came in by can, and Trémaux's rules use exactly that. The marks are drawn on
the board; whether she reads them as the reason the hero turned back is a hypothesis for
play (core-rule 11).

**The owner's idea, weighed.** A rule that fires once and is re-armed on an unmarked tile
(the owner, 2026-12-19). It would stop a loop in simple cases. Against it: the armed or
spent state is hidden inside the rule, so a misfire cannot be seen on the board; "re-armed"
is not an idea she meets again in programming; and where it should re-arm when two loops
share a tile is not clear (not tried). The owner asked for "a solid principle, neither too
easy nor too hard"; a known method with visible data is the safer reading of that.

**Alternatives weighed.**
- The fire-once rule (above).
- The thread first (K5): solves it too, but a stack she winds back is a bigger idea than a
  mark she reads.
- Only "been here" with a rule order puzzle: cannot work, for the reason above.

**Forecloses.** Nothing; the thread and the fire-once rule both stay possible later.

**Reversible?** Yes; nothing is built.

**Source.** Block 4.20's question from the owner's run of 2026-12-19;
`design/capabilities.md`, Solving methods, K3, K5, W8, W9, D7.
