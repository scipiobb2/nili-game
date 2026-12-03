---
title: Planning method, how work is planned here
type: note
status: active
date_added: 2026-12-02
---

# Planning method

Two sizes: a **block** and a **plan**. `vector-protocol.md` governs how a verb presents them.

## When a plan is needed

- A **block** for any piece of work a later session will pick up: one deliverable, one sitting.
- A **plan** for work across several sessions, or anything that restructures the game or the
  repository. Below a block, just do it: a plan for a one-line fix trains people to skip plans.
- A **spike** when a block depends on an unknown, such as whether a drag-and-drop editor
  feels right on a tablet: one question, a timebox set before starting (for example two
  hours), throwaway code in scratch space, and the answer recorded in the block. The code is
  not kept.

## A plan

Lives at `_meta/plans/<slug>.md`, with `status:` in its frontmatter. It carries:

1. **`## You are here`**, a short table of where it stands.
2. **The problem, as what breaks today,** with a real instance.
3. **The blocks,** ordered by what unblocks the most, each with a state:
   `open`, `ready`, `doing`, `done`, `parked`.
4. **Exit criteria,** written before the work, each naming the check that proves it.
5. **What is deliberately not in the plan,** and what would reopen each item.

## A block

One line in its plan, plus these when it is opened:

| Field | Says |
|---|---|
| Goal | what it delivers, and why now |
| Outputs | exact files or behaviour. A deliverable, never an activity |
| Tests | what shows it worked, and a planted break that shows the test can fail |
| Play check | for anything the player sees: what to look at in a build |
| Out of scope | what it must not change |

## Rules

- **A decided fork is a decision record.** Plans close; decisions stay.
- **A plan is not a rule.** Guidance that outlives the work moves to a standard.
- **The plan is not rewritten to match the outcome.** Corrections are appended.
- **A closed block keeps one or two lines** on what it changed.
- **The resume pointer lives in `session-state.md`,** never in a plan.
- **A closed plan moves to `_meta/plans/archive/`** with what it taught written first.
