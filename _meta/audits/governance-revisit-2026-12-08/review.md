# Governance revisit review, 2026-12-08

**Status:** closed. One run; two findings fixed, one deferred.

## Run 1

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high` (reported
  by the native startup header). Kind `scope`, level `PROJECT`. Author Claude.
- Codex session `01a25832-a123-7c72-984d-70d0a7179715`. Evidence in `run-1/`: request,
  file snapshots with hashes, reads, result. All six required files were read whole.
- Files: `_meta/core-rules.md`, `_meta/vector-protocol.md`, `_meta/playtest-standard.md`,
  `_meta/review-briefs.md`, `.claude/skills/design/SKILL.md`, `INDEX.md`.
- An earlier launch stopped before running: "Output and root-request paths must be
  absolute" (`console.log` was overwritten by the rerun).
- Verdict: four files clean; three findings, all "too tactical".

| # | Finding | Disposition |
|---|---|---|
| 1 | `playtest-standard.md`: the Owner play example traces one observation through its date, block and ADR | Fixed: the example is now the control question alone |
| 2 | `INDEX.md`: "GUT 9.7.1, unchanged from the release" copies a version | Deferred: text this change did not touch (`~/.claude/CLAUDE.md` § Project governance, findings on untouched text). The version is owned by `ADR-0007` and `game/addons/gut/` |
| 3 | `INDEX.md`: "Created later" goes stale once a folder exists | Fixed: now says which verb creates each folder |

The plan, the brief, the resume pointer and `.agent-setup.json` are state, not standing
instructions, so they were not part of this scope review.

## Run 2: standing documents changed by blocks 4.1m (2026-12-08)

- Target Codex, model `gpt-6.2-astra` (verified), effort `high`. Kind `scope`, level
  `PROJECT`. Session `01a258a6-cebb-7843-857d-fdea0e2adb08`. Evidence in `run-2/`.
- Files: `_meta/engineering-standard.md` (clean), `INDEX.md` (two findings).

| # | Finding | Disposition |
|---|---|---|
| 1 | `INDEX.md`: "GUT 9.7.1, unchanged from the release" | Deferred again: text this session did not touch, as in run 1 |
| 2 | `INDEX.md`: "the demo level and the E1 mazes" lists today's level sets | Fixed: "Level resources" |
