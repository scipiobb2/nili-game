---
title: ADR-0017 The player's log records causes and their effects
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0017: The player's log records causes and their effects

**Decision.**

- The player's log holds only things that happened. Each entry is one **cause** with
  its **effects**:
  - causes now: a key press, a rule that fired (by its number). Later: an enemy, a trap.
  - effects now: a move, a chalk mark, a bump. Later: a push, a pickup, a hit.
- Causes are first-class. A later mechanic can act on causes without touching moves, for
  example an enemy whose disease removes every firing of one kind of rule, with its
  effects.
- The bear reads only the effects: its route is the moves, whatever caused them.
- New kinds of cause or effect are added as new types; the entry's shape stays.
- **Two layers.** The core's internal event stream keeps everything, including every rule
  check that did not hold. It drives the pointer (`ADR-0015`), replay and telemetry. The
  player's log is built from it and holds only what happened.
- **First view:** the icon strip under the maze shows each effect with its cause as a
  badge, a key cap for a key press or the rule's number (`ADR-0019`).

**Why.** The owner, 2026-12-04: the move and the rule that made it are two separate
things, because later they can be changed separately (an enemy affecting rules, the bear
changing moves). Pushes, pickups and fights will join them. Internal checks belong to the
software, like telemetry, not to the game's log. Before this, a move carried only a flag,
manual or automatic (`game/src/entities/run_event.gd`); nothing said which rule made it.

**Consequences.**
- A rule cause keeps the rule's number, condition and action as they were when it fired,
  so a badge stays true after she reorders or edits the rules; the details of block 4.1p
  show them (design-batch review, 2026-12-04).
- The route and the map editor (`game/src/entities/route.gd`) read moves out of the
  entries instead of a flat move list.
- The entry's field names cross into telemetry, so they get a test on their keys
  (`~/.claude/CLAUDE.md` § Refactoring).
- Built in the same block as the pointer: both need the core to record which rule fired.

**Alternatives weighed.**
- Each move carries a `cause` field: simpler, but a cause with several effects, or none,
  has no home, and removing causes means editing moves.
- Every rule check in the player's log: the full trace, but long, and it buries the
  bear's route. It may come back later as a trace view in the Workshop layout
  (`ADR-0016`).

**Forecloses.** Nothing. Entries flatten back into a plain move list.

**Reversible?** Yes, while the shape stays inside the game; once telemetry data is kept
with it, old records keep the shape they were written in.

**Source.** The owner's answer to decision E of the execution-model `/design`,
2026-12-04.
