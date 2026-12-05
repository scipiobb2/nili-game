# Second-opinion review, 2026-12-04

**Status:** closed. One run, no findings.

## What changed

The owner's decision of 2026-12-04 (`ADR-0020`): beyond governance, the other model
reviews each `/design` batch and each push.

- `_meta/core-rules.md`: core-rule 12, Second opinion.
- `_meta/review-briefs.md` (new): the design-batch and push briefs.
- `.claude/skills/design/SKILL.md`, Close: the batch review step.
- `.claude/skills/handoff/SKILL.md`, step 7: the push review before any push.
- `CLAUDE.md`: points to core-rule 12 beside the governance reviews.
- `_meta/decisions/ADR-0020-second-opinion-points.md` (new).

## Run 1

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `PROJECT`. Author
  Claude. Second CLI launch of the session; no native subagents.
- Codex session `01a2440b-e6b3-7de2-944f-29bd5a1e75af`. Evidence in `run-1/`.
- 6 whole files, listed above.

Verdict: all 6 clean. Kept as the reviewer noted: the router's note on how this project
differs from another, the phase pointer in core-rule 7, the `/design` first-run note, and
ADR-0020's cost of the per-block alternative.

## After the run

The owner chose the scope while the run was going: this project only. ADR-0020 gained a
**Scope** paragraph saying so, after the snapshot. It states where the rule applies and
changes no rule; judged not material, so no follow-up run.

## Run 2 (2026-12-04, later)

`_meta/review-briefs.md` changed after run 1: the reviewer reads the whole project with its
own tools, attached files are snapshots with read proof, and both briefs say so. The
first design-batch run had been blocked by the tool, fixed in `~/.claude` (`f1f475a`; see
`_meta/audits/review-tool-live-read-2026-12-04/`).

- Target Codex, model `gpt-6.1-sol` (verified), effort `high` (configured). Kind `scope`,
  level `PROJECT`. Codex session `01a2441a-b6cc-7c23-a62a-fc5bea3d10e7`. Evidence in `run-2/`.
- 1 whole file: `_meta/review-briefs.md`. Verdict: clean.

## Run 3 (2026-12-04, later)

Preparing the first push review showed the push brief could not work as written: it saved
the diff into the run folder, which `review.py` creates itself and refuses if it exists.
The brief now saves into the audit folder, splits the diff by area under the reviewer's
65,536-byte read limit, leaves `_meta/audits/` out, and attaches only the log and the diff.

- Target Codex, model `gpt-6.1-sol` (verified), effort `high` (configured). Kind `scope`,
  level `PROJECT`. Codex session `01a2442a-2011-7a22-84e9-dc8e17afce62`. Evidence in `run-3/`.
- 1 whole file: `_meta/review-briefs.md`. Verdict: clean.
