---
title: ADR-0042 Facing and turns: the start faces its first open way, keys stay absolute, a turn is progress and a bump is not
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-19
---

# ADR-0042: Facing and turns

**Decision.** For block 4.25 (catalogue B1, W5, W6, D4, D5, X1), the details `ADR-0010`
left open when `ADR-0040` reopened it:

1. **The arrow keys stay absolute.** Up moves up, whatever the hero faces. Only the new
   cards are relative: "wall ahead", "wall on my left", "wall on my right", "step",
   "turn left", "turn right". The "ways on" cards stay as they are.
2. **The start facing** is the first open way from the start in the shared order up,
   right, down, left (`RuleRunner.WAY_ORDER`), up when the start is closed in. A restart
   faces it again. Every move attempt still turns the hero to that way, a bump included
   (`ADR-0010`).
3. **A blocked step is a bump.** "Step" into a wall or the edge leaves the hero where it
   is, facing the wall, with a bump in the log, as an arrow key would. Chalk does not
   block a step (point 5). Corrected 2026-12-19 after the push review, which found this
   point and point 5 disagreeing; the game and both libraries already did point 5, and a
   stored case now pins it.
4. **What counts as progress (X1)** for "repeat until stuck" and for dropping the Go
   queue: a move that happened, a chalk mark, a turn. A bump does not. The hero library's
   `stuck()` counts the same way.
5. **Senses treat chalk as a wall**, as every rule sense does (`ADR-0034`): "wall ahead"
   is true in front of a chalked tile. "Step" itself is not blocked by chalk, as the
   player's own moves are not.
6. **The facing shows** as a dark nose on the hero's rim; card pictures draw the hero
   facing up with its nose.

**Why.** Absolute keys keep the arrow-key match that `ADR-0010` chose for her age. A start
facing that points into the maze makes "step" do something at once, where "always up"
would often face a wall in a corner start. Counting a bump as progress would let "step
into a wall" loop until the round limit; not counting it lets "repeat until stuck" end
where nothing happens, which is what its name says.

**Alternatives weighed.**
- Arrow keys turn and step, as in Lightbot: one way of moving, but it breaks the key
  match and adds relative movement to hand play before she has met it on a card.
- The start always faces up: one rule to learn, but "wall ahead" is true at the start of
  many mazes for no reason she can see.
- A bump counts as progress: no change to the old code path, but a stepping program into
  a wall would only stop at the round limit.

**Forecloses.** Nothing; each point is reversible.

**Questions for play.** Does she read the nose as the way the hero faces? Does she mix up
"turn back" (the way she came) and "turn left/right" (relative)?

**Source.** Block 4.25, taken in backlog mode (`_meta/vector-protocol.md`) while the owner
was away, 2026-12-19.
