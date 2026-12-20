# Auto-start rule review, 2026-12-20

**Status:** closed. One run, no findings.

## What changed

`_meta/vector-protocol.md`, Two shortcuts, plan-wide auto-start, gained one sentence: a
verb marked manual-only stops the model from calling its skill, not from doing its steps;
after `/start`, an owner's "go on" starts the recommended block by following that verb's
`SKILL.md`.

Root cause of the slip it fixes: on 2026-12-20, after `/start`, the owner said "let's go
on"; the work stopped to ask for `/build` because the skill's front matter marks it
manual-only, although plan-wide auto-start already said to go from block to block. The
owner: "What's stopping you? Why are you waiting?"

## Run 1

- Target Codex, model `gpt-6.3-astra` (verified by `review.py`), effort `high`
  (configured; applied effort is not independently reported). Kind `scope`, level
  `PROJECT`.
- Codex session `01a29563-d402-72b3-9c92-d0b28c50d737`
  (`codex://threads/01a29563-d402-72b3-9c92-d0b28c50d737`). Evidence in `run-1/`.
- 1 whole file: `_meta/vector-protocol.md`.
- Verdict: clean. Four specific-looking lines kept as justified, the new one included.

## Dispositions

None needed.
