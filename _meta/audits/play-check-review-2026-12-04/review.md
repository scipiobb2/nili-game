# Play-check review, 2026-12-04

**Status:** closed. One run, no findings.

## What changed

The owner caught a procedural slip on 2026-12-04: after block 4.1k, Claude handed the
on-screen check to the owner although it could run it. Root cause: `/build` step 5 offered
"or hand the owner the exact command" as an equal option. Mitigation
(`~/.claude/CLAUDE.md` § Working a task, mitigate after a procedural slip):

- `.claude/skills/build/SKILL.md` step 5: run the scripted play check yourself, extend it
  for the block, look at every shot, add a dated record; hand it to the owner only for what
  Claude cannot see or do.
- `_meta/engineering-standard.md`, Commands: names the play check in `game/tests/visual/`.

## Run 1

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `PROJECT`. Author
  Claude. Session launches before this run: 0.
- Codex session `01a24408-11c6-7f31-be0d-93d81daf9132`. Evidence in `run-1/`: request,
  file snapshots with hashes, reads, result.
- 2 whole files: `.claude/skills/build/SKILL.md`, `_meta/engineering-standard.md`.

Verdict: both files clean. Kept as the reviewer noted: the skill's pointer to the open
blocks in the plan, and the Godot version in the engineering standard.

## Dispositions

None needed.

## Found while committing

`.claude/skills/build/` had never been in git: the `.gitignore` line `build/`, meant for the
game's export folder, also matched the skill's folder. A fresh clone, and Codex through
the `.agents/skills` link, had no `/build`. Fixed by re-including `/.claude/skills/build/`
next to the existing `game/build/` exceptions. The skill's `agents/openai.yaml` matches
the other skills' (`allow_implicit_invocation: false`).
