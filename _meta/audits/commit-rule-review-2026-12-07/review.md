# Commit rule review, 2026-12-07

**Status:** closed. One run, no findings.

## What changed

Core-rule 7 gained a standing permission (the owner, 2026-12-07: "Why can't you just commit
it?"): a finished unit of work with a green suite is committed by named paths without
asking; only the push waits for the owner.

Root cause of the slip it fixes: Claude Code's default is to commit only when asked, and
nothing in the project overrode it, although the plan's keep-going working mode covers it.

## Run 1

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `PROJECT`.
- Codex session `01a252ea-5c02-7fb1-9265-c7ebd9ce148a`
  (`codex://threads/01a252ea-5c02-7fb1-9265-c7ebd9ce148a`). Evidence in `run-1/`.
- 1 whole file: `_meta/core-rules.md`.

Verdict: clean. Kept as the reviewer noted: the Phase 1 pointer, the dated provenance of
the new permission, and the `ADR-0020` pointer.
