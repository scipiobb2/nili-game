---
title: ADR-0020 The other model reviews each design batch and each push
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0020: The other model reviews each design batch and each push

**Decision.** Beyond governance reviews (`~/.claude/CLAUDE.md` § Independent governance
reviews), the model that did not write the work gives a second opinion at two points:

1. **The close of each `/design` session:** the batch of new or changed decision records
   and design notes, checked for contradictions with each other and with earlier
   decisions, gaps, and claims stated as settled that a playtest has not settled.
2. **Before each push:** the commits since the last push, checked for correctness, tests
   that assert too little, and drift from the engineering standard. The findings go to the
   owner with the push request.

- Claude-authored work goes to Codex; Codex-authored work goes to Claude.
- Each run uses `review.py` with kind `acceptance` and a brief from
  `_meta/review-briefs.md`, and keeps its evidence in `_meta/audits/`, like a governance
  review.
- Findings are dispositioned (fixed, kept with a reason, or brought to the owner) before
  the batch closes or the push happens.

**Scope.** This project only (the owner, 2026-12-04). Promote it to `~/.claude/CLAUDE.md`
for every dual project once it has shown how often it fires and what a run costs.

**Why.** The owner, 2026-12-04: the point of running two models is a second opinion, not
only on governance. These two points are where a mistake gets expensive: decisions get
built on, and a push goes public.

**Alternatives weighed.**
- A review after every build block: earlier catches, but about twice the runs (each can
  take up to 15 minutes) and it interrupts the block-to-block working mode.
- Reviews only on request: cheapest, but the second opinion then depends on remembering.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer "as recommended" on 2026-12-04.
