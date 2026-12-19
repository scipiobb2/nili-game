---
title: ADR-0040 The capabilities roadmap: build the catalogue step by step, UX first
type: decision
status: accepted (the owner, 2026-12-19)
date_added: 2026-12-19
---

# ADR-0040: The capabilities roadmap: build the catalogue step by step, UX first

**Decision.** The owner accepted the five recommendations at the end of
`design/capabilities.md`, and widened the scope:

1. **The first slice, in this order:** random choice at a crossroads (W4 with D13), then
   breadcrumbs (K1 with W8), then "the exit is next to me" with a step onto it (W10 with
   D14), then facing and turns (B1, W5, W6, D4, D5, with X1), then looking ahead (L2,
   then L1).
2. **Random device R3:** a coin for two ways and an equal spinner for three or more, each
   slice marked with its way's arrow; the owner's dice come later as an unlock. The rolls
   follow the catalogue's R rules: one way order shared by the game and both Python
   libraries, seeded draws both reproduce, each roll kept in the run's events.
3. **Looking ahead waits for the lamp:** whether cards may see past the neighbouring tiles
   (`ADR-0011`) is decided together with the lamp as the normal mode, in block 4.20.
4. **Facing yes:** the hero gets a visible facing and turns, which reopens `ADR-0010`
   (absolute moves only). Today's "ways on" cards stay; "left, ahead, right" cards come
   beside them. The details `ADR-0010` leaves open are decided in that block: the facing at
   the start, a blocked step, whether the arrow keys stay absolute.
5. **Prices later.**

Then the rest of the catalogue: "I don't see a big reason to leave things out." Each piece
is added so it can be played and checked, and retired later if it does not earn its place.

Two working rules come with it:

- **UX first.** Before the first capability, one `/design` settles how the rule editor
  scales to many cards: how cards are found and grouped, how loops and other structures
  are added (today's loop line in edit mode is uncomfortable, the owner, 2026-12-19), how
  a card takes a value, and how new cards appear. Not final art; a comfortable, intuitive
  way for the owner to test and for her to play.
- **A UX review after each step.** Every capability block closes with its screens checked
  for ease of use, not only correctness: the scripted play check against a UX checklist,
  and the owner's play when available.

Each capability is built as an owner prototype first; where she meets it is the teaching
ladder's question (4.1x).

**Why.** The owner, 2026-12-19: "let's do all of it kind of step by step", "we still need
some comfortable design", and "if we do something that doesn't make that much sense, we
can always retire it". Adding many cards to today's editor would make it harder to use
with each one, so its shape is settled once, first.

**Alternatives weighed.**
- Build the first slice into today's editor and redesign later: faster at first, but each
  card added before the redesign is reworked after it.
- Only the first slice, the rest left out: the owner prefers to try everything and retire
  what does not work.

**Forecloses.** Nothing; each capability can be retired.

**Reversible?** Yes.

**Source.** The owner's answer to the five open decisions in `design/capabilities.md`,
2026-12-19: "about your recommendations, yeah, we can do as recommended for a first step,
but then probably add all the other pieces".
