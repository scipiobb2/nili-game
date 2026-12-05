# Review tool live-read probe, 2026-12-04

**Status:** closed. The probe passed.

## Why

A design-batch review with no files attached was blocked: `review.py` told Codex its files
come as snapshots, so Codex refused to read the live project. The owner's design is that
Codex reads the whole project folder with its own tools, as Claude Code does. The owner
chose (option 1) to keep the snapshot path for attached files, which proves they were
read (the 2026-10-26 blind-review safeguard), and send the snapshot line only when files
are attached.

## Change

`~/.claude/tools/agent_interop/review.py`, committed and pushed there as `f1f475a`, with
the tool's first unit tests (`tests/unit/test_review_request.py`, seen to fail with the old
condition) and an allowlist entry so new files under the tool are never left out of git.

## Probe

- Target Codex, model `gpt-6.1-sol` (verified), effort `high` (configured). Kind `probe`,
  no files attached. Codex session `01a24419-2d27-7c42-8de3-ce80d84df615`.
- The request carried no snapshot line. Codex read `design/curriculum.md` and
  `_meta/core-rules.md` with its own shell (`awk`) and quoted both lines exactly.
