---
title: Curriculum, what each mechanic teaches and how the player meets it
type: design
status: draft
date_added: 2026-12-04
---

# Curriculum

One entry per mechanic or concept, in the order the player meets them. Every entry is a
hypothesis until a playtest settles it (core-rule 11). Decisions live in their records;
this file says what they teach.

## Rules, first rung: plain `if`s, run once per Go

Settled by the execution-model `/design` of 2026-12-04: `ADR-0013` to `ADR-0018`. The
owner's play that started it is in `design/concept.md`.

- **The concept it teaches:** a program is a list of instructions run in order, top to
  bottom. Each rule is `if condition: action`. Every rule whose condition holds acts,
  checked where the hero stands at that moment. One Go runs the list once.
- **The concept it assumes:** moving the hero by hand with the arrow keys, and that the
  bear repeats the route (E1).
- **How she meets it:** she switches rules on, or builds them from cards, and presses Go.
  A pointer steps down the cards: "yes" with a tick, then the hero acts; "no" with a
  cross. Pressing Go again and again to cross a long corridor is the tedium that will make
  repeat welcome later.
- **Blocks allowed:** the three conditions (one way on, dead end, leads nowhere) and the
  three actions (take it, turn back, chalk it). No step limit at this rung: one Go is one
  pass.
- **Failure:** rules that contradict each other both act; that is hers to notice. A rule
  that never fires shows "no" every time. The E3 starter order no longer seals a dead
  branch under plain `if`s (`ADR-0014`, tested); finding an order that does, a chalk rule
  straight after the walker (chalk it, take it, chalk it, turn back), is the first puzzle.
- **What to watch in a playtest:** does she follow the pointer, and can she say why a rule
  did nothing? Does she reorder rules on purpose? Does pressing Go repeatedly make her ask
  for something that repeats?

## Next rungs (open)

After plain `if`s she earns "end turn" (`return`), "otherwise" (`elif`) and repeat
(`while`), each from a problem that makes it wanted. Their order is an open decision
(`_meta/plans/bootstrap.md`, Open decisions). The queue of Gos (block 4.1l) may be the
bridge to repeat: pressing Space N times is a count she sets by hand.
