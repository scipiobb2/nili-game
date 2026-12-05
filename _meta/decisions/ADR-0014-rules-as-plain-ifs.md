---
title: ADR-0014 By default every rule runs, in order, as a plain if
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0014: By default every rule runs, in order, as a plain if

**Decision.**

- In one pass (`ADR-0013`), the rules run top to bottom. Each rule checks its condition
  where the hero stands at that moment. Every rule whose condition holds acts. No rule
  ends the pass early.
- The Code view shows exactly that, as plain Python:
  ```python
  if hero.leads_nowhere(): hero.chalk_here()
  if hero.only_one_way_on(): hero.take_that_way()
  if hero.dead_end(): hero.turn_back()
  ```
  The `hero.` calls follow `ADR-0018` (the library is a class).
- Other ways to combine rules ("end turn" as `return`, "otherwise" as `elif`, repeat as
  `while`) are not rejected. They are structures the player earns later, one at a time.
  Their order is an open design question (`_meta/plans/bootstrap.md`, Open decisions).

**Why.** The owner, 2026-12-04: all three structures are valid code and worth teaching.
The default should be the most natural reading for a layman: one rule acts, then the
next, then the next. Rules that contradict each other are the player's to notice and fix.

**Consequences.**
- Reaching the goal ends the pass: the run is over, so later rules are not checked (built
  and tested in block 4.1k, `test_reaching_the_goal_ends_the_pass_and_is_recorded`). A
  rule's move never bumps, because "take it" and "turn back" move only onto an open
  tile; stop-on-bump (`design/requirements.md`, R7) belongs to the recorder. Added after
  the design-batch review of 2026-12-04.
- One Go can move the hero several tiles. Showing each rule as it runs is required, not
  optional (the next decision of the same `/design`).
- The E3 starter order (chalk, take it, turn back) no longer seals a dead branch: the hero
  enters the dead end and turns back in the same pass, before the chalk rule runs again.
  A chalk rule straight after the walker restores the seal: chalk it, take it, chalk it,
  turn back seals a two-tile branch in two Gos. Both are tested since block 4.1k
  (`game/tests/unit/test_rules.gd`, `test_the_e3_starter_order_no_longer_seals_a_branch`
  and `test_a_chalk_rule_after_the_walker_seals_the_branch`).
- The old behaviour, where a move ended the pass, is replaced (block 4.1k).

**Alternatives weighed.**
- One move per turn, shown as `return`: keeps the E3 starter rules working, but adds an
  idea before she needs it. Kept as a later structure.
- First match wins (`if`/`elif`): the classic lesson, but chalking takes a whole Go and a
  chalk rule keeps matching a tile it already marked. Kept as a later structure.

**Forecloses.** Nothing. Each structure is a different way to run the same rules.

**Reversible?** Yes.

**Source.** The owner's answer to decision B of the execution-model `/design`,
2026-12-04 (`design/concept.md`).
