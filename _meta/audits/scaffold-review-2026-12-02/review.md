# Scaffold review, 2026-12-02

**Status: blocked, waiting on the owner.**

## What was asked

A scope review of the new governance layer by Codex, as `~/.claude/CLAUDE.md`
§ Independent governance reviews requires for Claude-authored standing instructions.
Target Codex, model `gpt-6.1-sol`, effort `high`, kind `scope`, level `PROJECT`, over 22 whole
files: `CLAUDE.md`, `INDEX.md`, the ten `_meta/*.md` standards and records, ADR-0001 to
ADR-0004, and the six `SKILL.md` files.

## What happened

`review.py` stopped before launching: "Project is outside the approved roots"
(`console.log`). The Codex judge runs only for project roots the owner approved explicitly;
the current approval (2026-10-31) lists five projects, not this one.

## What unblocks it

The owner approves adding `/home/boris/claude_projects/Nili game` to the Codex judge's roots,
on the same guarded read-only terms. That approval is recorded as a new evidence file that
extends the 2026-10-31 one, `~/.claude/tools/agent_interop/config.json` points at it, and the
change is committed in `~/.claude`. Then the review runs and its dispositions are written here.

## Checks that did run

- Exemplar test: `survey.py exemplar` PASS on router slots and conventions of record.
- Dual links: `AGENTS.md -> CLAUDE.md`, `.agents/skills -> ../.claude/skills`, and
  `agents/openai.yaml` with `allow_implicit_invocation: false` in all six skills.
- Test suite in the new clone: `All tests passed (8 files)`, Godot 4.5.1.
