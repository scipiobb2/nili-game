---
title: ADR-0030 A rule's "way back" is the tile the hero came from, not its facing
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

# ADR-0030: A rule's "way back" is the tile the hero came from, not its facing

**Decision.** For block 4.1q:

- The rules' "way back" is the tile the hero last stepped off: the opposite of its last
  move that succeeded. "Ways on" are the open, unchalked neighbours except that tile, and
  "turn back" steps onto it.
- A bump changes nothing for the rules. Facing still follows every attempt, a bump
  included (`ADR-0010`), and is kept for interactions with the tile in front; no rule reads
  it now.
- Before the first move there is no way back, so every open side counts, as before. A
  rule whose condition holds but whose action is "turn back" then shows "yes", and the
  hero stays put: no move and no bump enter the log. The hero library's `back()` follows
  the same case (`ADR-0018`).
- The board shows the way back: the tile the hero came from gets a dashed outline, the
  same dashed square the rule cards draw for "the way back" (`design/visual-language.md`).
  During a playback it follows what is shown, not the core's end state: each successful
  move shown outlines that move's starting tile; bumps and chalk leave it; a restart
  clears it.

*Amended 2026-12-08 after the design-batch review (`_meta/audits/design-batch-review-2026-12-08/`):
added the playback timing and the "turn back" case with no way back.*

**Why.** The owner's report of 2026-12-07: after a bump Up in a left-right corridor, "one
way on: take it" said no, because the bump had turned the hero and both corridor sides
counted. Nothing on screen explains that: the hero is a plain circle. The tile she came
from is something she can see on the board and on the card, and it is the input maze
methods use (Trémaux's rule, `design/concept.md`). Whether she reads the dashed tile as
"the way back" is untested until a playtest (core-rule 11).

**Alternatives weighed.**
- A bump does not turn the hero: one idea fewer, but it undoes `ADR-0010`'s "walk into the
  button" for later interactions.
- Keep facing as the input and draw it on the hero: a bump would still change which exits
  count; the hero's art is block 4.4.

**Forecloses.** Nothing. A later rule that reads facing ("the way ahead") can still come.

**Reversible?** Yes.

**Source.** Block 4.1q, the owner's note of 2026-12-07. Taken in backlog mode
(`_meta/vector-protocol.md`).
