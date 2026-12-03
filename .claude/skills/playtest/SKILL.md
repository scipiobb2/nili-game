---
name: playtest
description: Prepare a Nili game playtest with one frozen question, then record what the player did and decide what changes. Manual only, in Claude Code as /playtest and in Codex as $playtest.
disable-model-invocation: true
---

# /playtest

`_meta/playtest-standard.md` is the procedure. This skill runs it in two halves with a stop
between them, because the session itself happens away from the keyboard.

## Load

1. `_meta/playtest-standard.md`
2. Planned playtests and follow-ups in `_meta/plans/bootstrap.md`, and the last record in
   `playtests/`
3. The `design/` entries for the levels being tested

## Present

Follow `_meta/vector-protocol.md`: list planned playtests, recommend one, stop.

## Half 1: prepare

Write steps 1–3 of the standard with the owner: the frozen question with its yes and no,
the build (commit or tag, and where it runs), and the watch list with the help rule.
Give the owner a short card to keep beside them during the session. Then stop.

## Half 2: record

When the owner comes back with notes:

1. Write `playtests/YYYY-MM-DD-<slug>.md` per step 5 of the standard. The first record
   creates the folder.
2. Summarize the session's telemetry, if the event log exists yet.
3. Give the verdict against the frozen criteria, unchanged.
4. Interview the owner on the decision, then add it to the plan or a decision record.

Records may name the player; no photos, video or voice (core-rule 5). While the repo is
public, `playtests/` stays out of git.
