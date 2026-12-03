# Rules review, 2026-12-02

**Status:** closed. One run, no findings.

## What changed

The owner's correction of 2026-12-02 (`ADR-0006`): records may name the player and give her
age; photos, video, voice, her school and locating details stay out. Also reviewed: the
ingestion rule that keeps design details, the Godot 4.7.2 pin, the play command, and the
new `tools/` folder.

## Run 1

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `PROJECT`.
- Codex session `01a239db-8b03-72c3-ba38-6f3ca38c18a3`. Evidence in `run-1/`: request,
  file snapshots with hashes, reads, result.
- 10 whole files: `CLAUDE.md`, `_meta/core-rules.md`, `_meta/playtest-standard.md`,
  `.claude/skills/playtest/SKILL.md`, `_meta/ingestion-standard.md`,
  `_meta/engineering-standard.md`, `_meta/architecture.md`, ADR-0001, ADR-0005, ADR-0006.
- An earlier attempt stopped before launch: "Output and root-request paths must be
  absolute" (`console-0.log`).

Verdict: all 10 files clean. Kept as the reviewer noted: phase references that name
owners, the never-ingested exclusion, the layout's approval date, and the ADRs' dated
history.

## Run 2, the standards changed by the ingests and block 1.4

- Same pins; Codex session `01a23a0b-a264-71e0-9dab-20b151ea1110`; evidence in `run-2/`.
- 6 whole files: `_meta/architecture.md`, `_meta/engineering-standard.md`,
  `_meta/planning-method.md`, the new `_meta/release-standard.md`, ADR-0007, ADR-0008.
- Three clean; three "too tactical" findings, all accepted and applied as recommended.

| # | Finding | Disposition |
|---|---|---|
| 1 | `architecture.md`: the interim rectangle renderer and its replacement | Accepted. Moved to plan block 4.4 |
| 2 | `engineering-standard.md`: "this machine does not yet" | Accepted. Shortened to the prerequisite |
| 3 | `release-standard.md`: "No desktop export exists yet" | Accepted. Reworded to the Steam-gate condition |

Kept as the reviewer noted: phase pointers, ADR-0007's dated figures, ADR-0008's incident
note, the privacy condition, the 7-day artifact window. The fixes only remove status words,
so no third run.

## Run 3, focused: the engineering standard after Phase 2

- Same pins; Codex session in `console-3.log`; evidence in `run-3/`.
- One file, `_meta/engineering-standard.md`, changed by blocks 2.1, 2.3 and 2.4.
- One "too tactical" finding: the formatter sentence scheduled a Phase 1 decision.
  Accepted: removed; the candidate (`gdformat`) is named in plan block 1.4.

## Run 4, focused: the formatter rule and ADR-0009

- Same pins; Codex session `01a23a71-0297-7e90-8db4-428d0c4ede77`; evidence in `run-4/`.
- `_meta/engineering-standard.md` (the `gdformat` rule) and ADR-0009: both clean.
