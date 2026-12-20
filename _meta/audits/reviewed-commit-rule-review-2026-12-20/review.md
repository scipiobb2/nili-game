# Reviewed-commit rule review, 2026-12-20

**Status:** closed. One run, no findings.

## What changed

`_meta/review-briefs.md`, Push: the reviewed commit is the commit pushed; a fix after the
review gets a focused follow-up first, the push request names the reviewed commit, and a
mismatch stops the push. Check: `git rev-parse HEAD` equals the last reviewed commit named
in the review's `review.md`.

Root cause of the slip it fixes: push review `-c`'s fixes (`ace0a22`) were committed and
pushed on 2026-12-20 without a follow-up review; push review `-d` (finding 6) found it, and
found a bug in that commit (finding 4).

## Run 1

- Target Codex, model `gpt-6.3-astra` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `PROJECT`.
- Codex session `01a295dc-c7b9-7d20-94fa-e55e770a9ac4`
  (`codex://threads/01a295dc-c7b9-7d20-94fa-e55e770a9ac4`). Evidence in `run-1/`.
- 1 whole file: `_meta/review-briefs.md`.
- Verdict: clean. Three specific-looking lines kept as justified, the new one included.

## Dispositions

None needed.
