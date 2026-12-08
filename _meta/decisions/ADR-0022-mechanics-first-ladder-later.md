---
title: ADR-0022 Build every structure first; plan the teaching ladder once they can be played
type: decision
status: accepted
date_added: 2026-12-07
---

# ADR-0022: Build every structure first; plan the teaching ladder once they can be played

**Decision.**

- **The structures are built in this order,** after plain `if`s (`ADR-0014`) and Repeat ×N
  (`ADR-0021`):
  1. **"Repeat until nothing changes"** (`while`): no count to guess.
  2. **"Otherwise"** (`elif`, first match wins): only one rule acts per pass.
  3. **"End turn"**: built with the first named trick (a function). Before functions, rules
     inside a loop would end a pass with `continue`, not `return`.
- **This is a build order, not a teaching order.** Which structure she meets first, and
  what problem makes each one wanted, is planned separately once Repeat ×N, `while` and
  "otherwise" exist and the owner has played them. That planning may reorder all of them.
  "End turn" joins the ladder when functions are built (the owner, 2026-12-07,
  design-batch review finding 3).

**Why.** The owner, 2026-12-07: first have all the components and mechanics and see how
they work, then plan the proper ladder on its own. Judging a teaching order from paper,
before the pieces can be tried, is the guess core-rule 11 warns against.

The build order follows the outer-loop `/design`'s recommendation. Each structure answers
a problem the one before it creates: a fixed N is wrong on random mazes, so `while`; many
passes make clashing rules visible, so "otherwise" (for example, "take it" walks into a
dead end and "turn back" then fires in the same pass, so the hero steps in and straight
out). The games checked on 2026-12-07 add while loops after a fixed repeat (Code.org's
Course D, from a search snippet only). None of them taught "otherwise" or "end turn" to
young children, so there is no precedent for where those go.

**Consequences.**
- Each structure is built as its own card and its own block (plan, Phase 4).
- `design/curriculum.md` keeps one entry per rung. Rungs past Repeat ×N are listed as
  built mechanics with an open place in the ladder.
- A teaching-ladder `/design` block follows the structure blocks, after the owner has
  played them.
- The rule that every new mechanic gets at least two levels before the next one
  (`design/requirements.md`, Rule for content) applies when a mechanic is introduced to
  the player, after the ladder is planned. Prototypes the owner plays are exempt.
  Added after the design-batch review of 2026-12-07.

**Alternatives weighed.**
- "Otherwise" first: the clash exists today, without loops. But first-match changes the
  current puzzle (finding a rule order that seals a branch) before she has solved it.
- Decide only the next rung: leaves the card set past Repeat ×N without direction.

**Forecloses.** Nothing. The order can change at any block.

**Reversible?** Yes.

**Source.** The owner's answer to the second decision of the outer-loop `/design`,
2026-12-07.
