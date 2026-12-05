# New-project second-opinion points, global review, 2026-12-04

**Status:** closed. One run; the change is clean; six findings on older text, deferred.

## What changed

The owner asked on 2026-12-04 that every new project choose, at creation, what gets a
second opinion beyond governance. Changed in the global skill `~/.claude/skills/new-project/`:

- `SKILL.md` Step 1: settle the second-opinion points, with a short menu of expensive
  moments; "none" is recorded as a choice.
- `SKILL.md` Step 3: the plan lists the points, each tied to its verb or moment.
- `references/router-skeleton.md`, verbs slot: one line under the verbs table names them.

## Run 1

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `GLOBAL`. Author
  Claude. Third CLI launch of the session; no native subagents.
- Codex session `01a2440e-3db6-79c1-a825-938ea712d2ff`. Evidence in `run-1/`.
- 2 whole files: `SKILL.md`, `references/router-skeleton.md`.

The new text drew no finding; the reviewer listed the router-skeleton paragraph as kept.

## Dispositions

All six findings are on text this change did not touch, and none breaks anything now (no
dead pointer, no contradiction). Per `~/.claude/CLAUDE.md` § Project governance they are
recorded, not offered as new work:

| # | Finding | Disposition |
|---|---|---|
| 1 | Router skeleton cites named projects' headings and layouts | Deferred: the archetype design points at live exemplars on purpose; weigh at the skill's next revision |
| 2 | Router word range drawn from existing routers | Deferred |
| 3 | Step 3 asks for tiers before Step 4 names the reference that defines them | Deferred |
| 4 | Step 4 says the registry was read at Step 0; the first explicit read is Step 2 | Deferred |
| 5 | Router skeleton's closing rules repeat its slots and the global file | Deferred |
| 6 | `SKILL.md` lines 9–10 restate a global rule | Deferred |
