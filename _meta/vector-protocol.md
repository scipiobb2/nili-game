---
title: Vector protocol, present-and-confirm on entry
type: note
status: active
date_added: 2026-12-02
source: the owner's household KB project (its portable vector protocol), adapted vectors only
---

# Vector protocol, present-and-confirm on entry

The rule **every work verb's entry obeys**: a verb **loads its context, presents the
choices, and stops.** It never picks work off a queue and just runs.

- Written once here, so each `SKILL.md` points at it instead of re-deriving it.
- It governs **entry**. `core-rules.md` governs **writes**.

## The rule

On entering a work verb (`/build`, `/design`, `/playtest`, `/ingest`):

1. **Load** that verb's context: its `SKILL.md` "Load" step.
2. **Present** its candidates: up to **10** items from its queue, **one line of status
   each** (what it is, and the next obvious action), with one recommended and why.
   The queue per verb:
   - `/build` -> the open blocks in `plans/bootstrap.md` (or the active plan it names)
   - `/design` -> open design questions in `design/` and the design blocks in the plan
   - `/playtest` -> playtests planned in the plan, and the last recorded one's follow-ups
   - `/ingest` -> files in `Input/` (**re-list it first**, it is the live truth), then the
     sources in `ingestion-queue.md`, in order
3. **Stop** for the owner's choice. Do not frame and build until they pick. This mirrors
   the global "don't auto-start unspecified work" rule.

## Two shortcuts past the stop

- **Named item.** The owner already chose, so skip the menu and do it: `/build 1.2`,
  `/design level-3`, `/ingest event_schema`.
  - Free text after the target is part of the instruction: `/build 2.1 keep the old tests`.
    Fold it in; never reduce the request to the bare id.
- **`auto-start`** (opt-in, default off). As an argument (`/build auto-start`) it means
  "take the top item without asking". **Report which item it took**, so a pick is never silent.
  - **Plan-wide**, the owner can switch it on for a whole plan; the plan's `You are here`
    says so and since when. Then go from block to block and record each decision as it is
    made. A verb marked manual-only stops the model from calling its skill, not from
    doing its steps: after `/start`, an owner's "go on" starts the recommended block by
    following that verb's `SKILL.md` (slip of 2026-12-20: the work stopped to ask for
    `/build`).
  - **Backlog mode** (the owner, 2026-12-08), on top of plan-wide auto-start: at each
    design fork, take the recommended option without asking. Record it as a decision
    marked "taken on recommendation (owner to review)" and list it under the plan's
    `Taken on recommendation`, so the owner reviews them together. A fork with no
    confident recommendation still stops: it becomes an open decision for the owner.
  - Plan-wide auto-start still stops for a choice about what the player meets; backlog
    mode takes those on recommendation too. Neither passes a stop for money, anything
    hard to undo, or a push (core-rule 7).

## Present the design before building

Present-and-confirm covers *how* as well as *which*. Before a non-trivial change, lay out
the work, its shape and the real choices, then stop. Scale it: a line for a small fix,
the full shape for a multi-file change.

- **Two stops, in order.** The entry menu (*which* item) first. The design fork (*how*)
  only after the owner picks. A single open item still gets presented as a one-line item
  first; never jump straight to a design question.
- **Real choice** (rival designs, a new dependency, format or surface, breaking a
  standard, hard to reverse) -> present it and stop. In backlog mode a reversible one is
  taken on recommendation instead (Two shortcuts).
- **Reversible detail** (naming, internal layout) -> just do it, and report it.
- **Two documents conflict** -> say which wins and why, and fix the other's wording.

## Boundaries

- **`/start`** is the switchboard one level up: it reports state and next blocks, starts no
  work, and does not re-reference this file.
- Present-and-stop governs **what to work on**. It relaxes no core rule and does not replace
  a verb's own mid-work pauses (`/ingest` pauses after each source; `/playtest` stops between
  preparing a session and recording it).
- **No hollow menus.** Presenting means loading the actual rows with real status, not
  "go look at the plan".
