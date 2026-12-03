---
name: ingest
description: Read a source (a file in Input/, an original in Raw/, or an archived Nili game document), judge what still holds, and recreate it in this project's shape. Manual only, in Claude Code as /ingest and in Codex as $ingest.
disable-model-invocation: true
---

# /ingest

**The one question:** what is in this source, what still holds, and where does it live now?

## Load

1. `_meta/ingestion-standard.md`: the steps
2. `_meta/ingestion-queue.md`: the sources waiting, in order
3. `_meta/core-rules.md`, rules 1–5
4. `_meta/ingestion-log.md`, if it exists

## Present

Follow `_meta/vector-protocol.md`. Re-list `Input/` first, then the queue rows in `ingestion-queue.md`.
Recommend one, stop. A named source skips the list.

## Work, one source at a time

1. Read the whole source. For a `.docx`, read its extract in `Raw/_text/`, or make one with
   the `extract-text` skill.
2. Judge each claim: still true, wrong, or open. Check against the code and the decisions.
   Flag disagreements; never pick the tidier side silently.
3. Recreate what survives in its home (`ingestion-standard.md` step 3), in this project's
   words. Nothing is copied across as it was (core-rule 2).
4. Pause: show the owner what was kept, what was dropped and why, and the flags. Real forks
   are interviewed.
5. Log the row and drop it from `ingestion-queue.md`; file the original
   (`ingestion-standard.md` steps 4–5). The first run creates `_meta/ingestion-log.md`.

## Close

Report what is now live and where, then offer the next source or `/handoff`.
