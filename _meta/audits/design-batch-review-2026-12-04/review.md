# Design-batch review, 2026-12-04

**Status:** closed. The first second-opinion review under core-rule 12 (`ADR-0020`).
Eight findings, all dispositioned as recommended, by the owner's answer "all as
recommended".

## The batch

The execution-model design and the decisions made while building blocks 4.1k and 4.1l:
ADR-0013 to ADR-0019, `design/curriculum.md`, and that day's sections of
`design/concept.md`, `design/visual-language.md` and `design/telemetry.md`. Brief:
`brief-2.txt` (from `_meta/review-briefs.md`).

## Run 1: blocked

No files were attached. `review.py` still told Codex its files come as snapshots, so
Codex refused to read the live project. Fixed in the tool (`~/.claude`, `f1f475a`; see
`_meta/audits/review-tool-live-read-2026-12-04/`).

## Run 2

- Target Codex, model `gpt-6.1-sol` (verified), effort `high` (configured). Kind
  `acceptance`. Codex session `01a24412-db9f-7db1-9260-877053022b84`. Evidence in `run-2/`.
- 29 files attached: the batch, `CLAUDE.md`, the core rules, every decision record and
  design note. Codex read all 29.

## Dispositions

| # | Finding | Disposition |
|---|---|---|
| 1 | How a pass ends was not written down; R7's stop-on-bump seemed to conflict | Fixed in records: ADR-0014 says reaching the goal ends the pass (as built and tested) and a rule's move never bumps; R7 marked as the recorder's |
| 2 | "Fires nothing" and "changes nothing" both recorded for the queue | Fixed in the plan: "changes nothing" means no move and no chalk mark |
| 3 | Rule-number badges mislead after reordering | Fixed in code and records: each rule cause keeps its condition and action as they were when it fired (`Happening.rule_condition`, `rule_action`; tested, seen to fail when removed); ADR-0017 and block 4.1p say so |
| 4 | The Child library calls methods it does not define | Deferred to block 4.1m, noted in the plan: likely a base class the Child view does not show |
| 5 | Telemetry paragraph could be read as stopping `auto_move` | Fixed: `auto_move` is still sent; only `rule_checked` and the `rule` field are not |
| 6 | R6 and the vision's "true or false in the log" contradict the new log | Fixed: both marked replaced, pointing to ADR-0019, ADR-0015 and ADR-0017; R6's note also pointed at the removed `ActionLog` (a dead pointer), now corrected |
| 7 | ADR-0016 states a child's preference as fact | Fixed: marked a hypothesis, with its playtest question |
| 8 | `hero.chalk_here()` on cards, `chalk_here()` in the log | Fixed in code: the strip's Code view uses `hero.` calls; tests and the golden file updated (diff reviewed: text only); play check run 8 shows the calls fit |
