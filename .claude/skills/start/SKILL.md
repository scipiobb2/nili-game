---
name: start
description: Open a session in the Nili game project. Reads live state from disk, reports where the project stands and the next blocks, and stops for the owner's pick. Changes nothing. Manual only, in Claude Code as /start and in Codex as $start.
disable-model-invocation: true
---

# /start

Answer *where are we, and what are the candidates*, then stop. Do no work and fix nothing.

## Read, in this order

1. Run `date +%Y-%m-%d`. Never take today's date from a file.
2. Run `git status --short`, `git log --oneline -5`, then `git fetch` and `git status -sb`
   to compare with `origin`.
3. Read `_meta/session-state.md`. If it is missing, say so.
4. Read `## You are here` and `## Open decisions` in `_meta/plans/bootstrap.md`, or in the
   active plan it names.
5. List `Input/`. Files there wait for `/ingest`.
6. If the plan's governance revisit phase has opened (its session count or date has
   passed), say so.

When `session-state.md` disagrees with the disk, the disk is right, and the disagreement is
the first thing reported.

## Report

- Today's date and the repository state in one line, including unpushed commits
- What is live, and what changed since the last handoff
- Decisions waiting on the owner
- The next blocks as a numbered list, one line each, with one recommended and why
- Which verb each block would run under

Use plain words and expand any id on first use. Then stop.
