---
title: ADR-0013 Go runs the rules once; repeating is a card of its own
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0013: Go runs the rules once; repeating is a card of its own

> **Amended 2026-12-07 by `ADR-0021`:** the first repeat card is a fixed count, shown as
> `for _ in range(N):` around the rules; `while` is the rung after it. The rest stands.

**Decision.**

- One press of Go runs the hero's rule list once, top to bottom: one pass.
- Hand moves never run rules. A key press moves the hero one tile and nothing else.
- Nothing repeats in secret. Repeating arrives later as its own card, shown in code as a
  `while` loop, with its own picture and symbol.

**Why.** The owner's play of 2026-12-04 (`design/concept.md`). Go repeated the rules until
none moved the hero, up to 500 steps, while the Code view showed only `if` lines. And
rules ran after every hand move, so Up onto a chalked tile bounced straight back. The
owner's reading: one Go is one step of control flow, "if this, then this"; repeating is a
separate idea to introduce on purpose. With this decision the screen matches the code.
Pressing Go again and again is tedious, which is the reason to want the repeat card
(`design/vision.md`: loops come from tedium). That teaching claim is untested until a
playtest (core-rule 11).

**Alternatives weighed.**
- Go keeps looping, with `while not at_goal():` shown above the rules from the start:
  honest, but the loop is handed to her before she wants one.
- Keep the old behaviour and explain it better: the bounce and the hidden loop stay.

**Forecloses.** For this track, rules (`if`) come before repeat. That answers, here, the
vision's open question of which comes first. Hand-made levels could still order them
differently.

**Reversible?** Yes. The behaviour is a few lines in `game/src/logic/manual_play.gd`.

**Source.** The owner's answer "1" to decision A of the execution-model `/design`,
2026-12-04.
