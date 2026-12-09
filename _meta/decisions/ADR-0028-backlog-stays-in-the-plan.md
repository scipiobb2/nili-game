---
title: ADR-0028 The backlog stays in the bootstrap plan until the plan closes
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

# ADR-0028: The backlog stays in the bootstrap plan until the plan closes

**Decision.** No `_meta/system-backlog.md` yet. The open Phase 4 blocks of
`_meta/plans/bootstrap.md` stay the backlog. New Phase 4 blocks are numbered 4.5 onward,
since the 4.1 letters ran out at 4.1z. When the plan closes, its open blocks move to
`_meta/system-backlog.md` (an archetype file that appears only once the work needs it).

**Why.** Creating it now means changing where `/build`, `/start` and
`_meta/vector-protocol.md` look for open work, in the middle of Phase 4. When the plan
closes, the move is needed anyway.

**Alternatives weighed.**
- Create `system-backlog.md` now and move the open blocks: one home for owner notes and
  bugs from today, at the cost of rewiring three files mid-phase.
- Keep lettering past z (4.1aa): no rewiring, but ids get hard to read and say aloud.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The governance revisit, 2026-12-08 (Phase 6,
`_meta/audits/governance-revisit-2026-12-08/report.md`). Taken in backlog mode
(`_meta/vector-protocol.md`).
