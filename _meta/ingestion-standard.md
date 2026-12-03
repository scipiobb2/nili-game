---
title: Ingestion standard, how a source becomes a record
type: note
status: active
date_added: 2026-12-02
---

# Ingestion standard

How a source document turns into live knowledge here. Core-rules 1 and 2 are the
principle: originals stay untouched, and nothing is copied across as it was.

## Where sources live

- `Input/` — the intake queue. Drop a file here to have it ingested.
- `Raw/` — originals, as they arrived, gitignored. `Raw/_text/` holds plain-text extracts
  of the `.docx` files, made with the `extract-text` skill.
- `_meta/archive/` — this repository's own superseded documents. They are ingested in place
  and stay where they are.

## The steps, per source

1. **Read** the whole source (the text extract for a `.docx`).
2. **Judge** each claim: still true, wrong, or open. Check it against the code and the
   decisions. Where two sources disagree, record both and flag it.
3. **Recreate** what survives, in this project's shape and words:
   - game knowledge -> `design/` (vision, curriculum, levels, telemetry events)
   - a decided fork -> `_meta/decisions/ADR-NNNN-<slug>.md`
   - how we work -> the standard that owns it
   - an open question -> the plan's open decisions
4. **Log** it: one row in `_meta/ingestion-log.md` (created by the first `/ingest`): date,
   source, what was kept and where, what was dropped and why, flags.
5. **File** the original: from `Input/` into `Raw/`. Archived documents stay put.

`/ingest` pauses after each source and shows what it recreated.

## Not yet ingested (on 2026-12-02)

The live list is this table minus the rows in `ingestion-log.md`.

| Source | Where | Expected home |
|---|---|---|
| Game vision (three versions) | `Raw/drive-2026-12-02/Nili game/Vision/` | `design/vision.md` |
| Old repo vision (TPM spec) | `_meta/archive/2026-01-sprint-era/docs/product/vision.md` | `design/vision.md`, open decisions |
| High-level goals, upstream spec, TPM spec, backlog YAML | `Raw/drive-2026-12-02/Nili game/Sprint pipeline/` | `design/`, open decisions |
| Telemetry event schema | `_meta/archive/2026-01-sprint-era/docs/event_schema.md` | `design/telemetry.md` |
| ADR-001 grid coordinates | `_meta/archive/2026-01-sprint-era/docs/adr/` | `_meta/decisions/` |
| Release process and checklist | `_meta/archive/2026-01-sprint-era/docs/release_*.md` | `engineering-standard.md` or a release standard |
| Conventions, system status, sprint docs | `_meta/archive/2026-01-sprint-era/docs/` | mostly superseded; check for anything missed |
| ChatGPT and Gemini reports, framework search | `Raw/drive-2026-12-02/Nili game/Initial planning/` | `design/` research notes |
| Setup notes (environment, release, bash) | `Raw/drive-2026-12-02/Nili game/Setup/` | `engineering-standard.md` |
| `game/src/README.md` | in the code | replaced in Phase 2 |
| Planning-agent and coding-agent prompt libraries | `Raw/drive-2026-12-02/Planning agent/`, `Coding Agent/` | reference only; five ideas noted in the founding review |

Flag: `Raw/drive-2026-12-02/Planning agent/Practical instructions.docx` holds notes from an
unrelated project. It stays local and is never ingested.
