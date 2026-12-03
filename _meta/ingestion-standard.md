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
   decisions. Where two sources disagree, record both and flag it. Drop a claim only when
   it is wrong or superseded, and name what supersedes it. A detail needed to understand
   the vision, requirements or design survives, even if shortened: a list of commands, an
   option weighed and rejected, a target age. When unsure, ask the owner.
3. **Recreate** what survives, in this project's shape and words:
   - game knowledge -> `design/` (vision, curriculum, levels, telemetry events)
   - a decided fork -> `_meta/decisions/ADR-NNNN-<slug>.md`
   - how we work -> the standard that owns it
   - an open question -> the plan's open decisions
4. **Log** it: one row in `_meta/ingestion-log.md` (created by the first `/ingest`): date,
   source, what was kept and where, what was dropped and why, flags.
5. **File** the original: from `Input/` into `Raw/`. Archived documents stay put.

`/ingest` pauses after each source and shows what it recreated.

## The queue

Sources waiting for `/ingest` are listed in `_meta/ingestion-queue.md`. A source leaves
the queue when its row is logged in `ingestion-log.md`.

## Never ingested

`Raw/drive-2026-12-02/Planning agent/Practical instructions.docx` holds notes from an
unrelated project. It stays local and is never ingested.
