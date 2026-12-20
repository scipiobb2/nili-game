---
title: ADR-0048 The helper that looks for the hero is a pet that walks and comes back
type: decision
status: accepted (taken on recommendation in backlog mode, owner to review)
date_added: 2026-12-20
---

# ADR-0048: The helper is a pet that walks and comes back

**Decision.** For block 4.20 (`design/exploring-in-the-dark.md`, section 2). The first
helper (catalogue entry L7) is a small animal she can watch. A rule's action,
`hero.send_pet()` with no argument, sends it the way the hero faces (`ADR-0042`). It walks
on while there is exactly one way on, so it follows bends, and stops on a dead end, a
crossroads, the exit, or after 5 steps; chalk is a wall to it, as to the senses. On each
tile it stands on it lights the tiles next to it (a reach of 1), then it runs back. What it
lit joins the hero's map in one `pet_returned` event naming the tiles it added
(`ADR-0047`). The hero does not move. If the way ahead is a wall or chalk, the pet does not
leave. A send that adds at least one tile counts as progress in all four places that judge
it: "repeat until stuck", the Go queue, the log strip (a pet cell) and the Python check
(catalogue X1). A send that adds nothing is no progress in any of them. One helper at a
time. It teaches a call with a side effect (it changes the shared map), not a function
that returns a value.

Which animal it is belongs to the story (open decision: story and characters). Range and
more helpers are unlocks for block 4.27.

**Why.** The owner, 2026-12-20: "spells, pets, whatever they can look for you,
investigate". A pet walking out and back shows the process: she sees where it went and
what it found, which is a call that goes away and changes shared data, made visible.
Whether she reads it that way is a hypothesis for play (core-rule 11). "Spell" already
means a function in the vision ("a trick or spell in a spellbook"), so one word keeps one
meaning.

**Alternatives weighed.**
- A spell that reveals an area at once: quicker, but she does not see how it found what it
  found, and it takes the vision's word for a function.
- Several pets at once: parallelism (S14), a bigger idea, and the screen gets busy.
- A report she must read ("dead end at 4 steps") instead of a map that grows: needs number
  cards and comparisons first (S8).

**Forecloses.** Nothing. Magic that reveals (E11) and a second pet stay open.

**Reversible?** Yes; nothing is built.

**Source.** The owner, 2026-12-20; `design/capabilities.md` L7 and S14; `design/vision.md`,
Concepts as things she can see.
