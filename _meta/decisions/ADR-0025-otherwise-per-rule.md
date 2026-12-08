---
title: ADR-0025 "Otherwise" is a switch on each rule; a skipped rule shows "skipped"
type: decision
status: accepted
date_added: 2026-12-07
---

# ADR-0025: "Otherwise" is a switch on each rule; a skipped rule shows "skipped"

**Decision.**

- Every rule has an "otherwise" switch (`ADR-0022`, block 4.1w). A switched-on rule joins
  the chain of the rule above it: it is checked only if no rule earlier in that chain
  held. A rule without the switch starts a new chain. In code a chain is `if` followed by
  `elif` lines:
  ```python
  if hero.only_one_way_on(): hero.take_that_way()
  elif hero.dead_end(): hero.turn_back()
  if hero.leads_nowhere(): hero.chalk_here()
  ```
- The first switched-on rule of the program always starts a chain, whatever its switch
  says, so the code never begins with `elif`. Switched-off rules are not part of any
  chain.
- During a Go a rule that is not checked, because an earlier rule in its chain held,
  shows a dash and the word "skipped", and the pointer still stops on it. The core records
  it as an event; the Code view ends its line `# skipped`.
- In play mode a card in a chain carries a small "otherwise" tag; in edit mode the switch
  sits beside Up, Down and Delete.

**Why.** The owner's answer "2, as you recommended" (2026-12-07). It is how Python works,
and switching every rule gives the whole-program "only one rule acts" as a special case.
The "skipped" mark shows what `elif` means: once one rule in a chain acts, the rest are not
even asked. Whether she reads it so is untested until a playtest (core-rule 11).

**Alternatives weighed.**
- One switch for the whole program ("only one rule acts"): simplest, but all or nothing.
- An "otherwise" piece dragged between two cards: more like building, but more drag code
  and hard to aim between cards.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer to the "otherwise" question of block 4.1w, 2026-12-07.
