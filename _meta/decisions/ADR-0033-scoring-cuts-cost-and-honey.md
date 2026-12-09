---
title: ADR-0033 Cutting the route costs, stars stay the grade, honey jars add up
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

# ADR-0033: Cutting the route costs, stars stay the grade, honey jars add up

**Decision.** For block 4.1o, the owner's point 5 of 2026-12-04 (`design/concept.md`):

- **The sequence.** The hero reaching the goal records `level_win` and opens the map
  editor. When the bear's walk ends, the route is scored, jars are added and the win
  screen shows the result. A restart, or a new maze, before the bear's walk ends scores
  nothing and adds no jars.
- **The bear's cost** is its moves, plus `bump_cost` for each bump (as built), plus
  `cut_cost` for each successful Cut still applied when she hands the map over (new; 1 in
  `config/scoring.tres`). One Cut is one press of "Cut", whatever it removes, a bump-only
  stretch included; Undo takes one back. The count goes into the scorer, since the final
  route alone does not show how many Cuts made it.
- **Stars stay the grade of one maze**, from that cost: 3 when it equals the best possible
  route, 2 up to `two_star_ratio` times it, else 1. With today's settings a route that
  needed a Cut earns at most 2 stars, and only a clean walk earns 3. A Cut always lowers
  the cost when it removes more steps than `cut_cost` (true for every detour with today's
  settings); it earns another star only when it crosses a threshold. Example: best route
  20, a 6-step detour cut: cost 26 becomes 21, 2 stars either way.
- **Honey jars add up.** Each scored walk's stars become honey jars, added to a running
  total: a retry of the same maze earns again (2 stars, then 3 stars, makes 5 jars). The
  total is saved progress under requirement R13: a versioned file on the device; a
  missing or damaged file, or a missing field, counts as 0. It survives a relaunch. The
  in-game "reset progress" of the requirements clears it when that control is built.
  Nothing spends jars yet.
- **The win screen** shows the cost line by line (moves, bumps, Cuts, against the best),
  the stars, and the jars for this walk and in total.
- No timer (as built). Key presses are shown, not scored.
- **Telemetry** gains `bear_scored` when the bear's walk ends; its fields are in
  `design/telemetry.md`. The jars never depend on telemetry being on (core-rule 10).

**Why.** The owner: editing was free, which is unfair, and games need winning and rewards,
perhaps accumulated. Editing the route is the Editor stage of the teaching spine: fixing a
program. So a Cut costs something small and visible, and never the savings she has earned.
Jars that add up give the reward that accumulates; spending them (on a new card, a hat for
the bear) can come with the teaching ladder. All of this is a hypothesis until her
playtest (core-rule 11): does she try for 3 stars, does she still fix a detour when it
earns no star, and does the total matter to her?

**Alternatives weighed.**
- Pay for edits out of the saved total: closer to the owner's "pay points to edit", but it
  makes fixing a route, the thing the game teaches, cost what she earned before.
- A points number in place of stars: finer grading. Whether she reads one to three stars
  more easily than a number is a hypothesis; a playtest can ask her which of two results
  is better in each form.
- Score key presses too: rewards automation, which the owner's first brief asked for
  ("rules that save key presses earn points"), but it mixes two questions; the teaching
  ladder (4.1x) decides when rules should save presses.
- Jars only for a maze's best result: no farming by retries, but it needs a best per maze
  seed, and a retry that improves would earn little.

**Forecloses.** Nothing.

**Reversible?** Yes; the saved total is a small versioned file.

**Source.** Block 4.1o. Taken in backlog mode (`_meta/vector-protocol.md`).

*Amended 2026-12-08 after the design-batch review (`_meta/audits/design-batch-review-2026-12-08/`):
the sequence, what one Cut is, retries, saved-progress rules, the threshold example, and
telemetry moved to its home.*
