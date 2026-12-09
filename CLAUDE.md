# Nili game

A small 2D maze game that teaches children to program: instead of steering the hero
key by key, the player plans its moves, runs them, and fixes what went wrong.

This file loads every session, so it says how to work here and where to look. The
rest is read on demand.

## What this is

The owner is building the game first for their daughter: she plays it, tests it, and may
design levels. It is also the owner's learning project in small-scale game development,
and it may go to Steam once it is fun. Steam is a later gate, not a requirement today
(`_meta/decisions/ADR-0002-goal.md`).

The teaching spine first planned was Manual, Recorder, Editor, Automation: press keys,
then queue moves and press Go, then fix a broken program, then use repeat and if. The
Recorder stage is parked (`ADR-0029`); the teaching order is set in `design/curriculum.md`. The engine is Godot 4
with GDScript. The player sees "Simulated Python", blocks that look like Python and that
the game runs itself (`_meta/decisions/ADR-0001-engine.md`).

Done, for now, means she plays a build on her own and wants another level. The owner's
words and the coverage checklist are in `_meta/brief.md`.

## How this differs from Insurance data service

Both ship software under the same governance. This one is a game: its claims are tested
by a child playing, not by a frozen numeric test, so `/playtest` takes the place of
`/experiment`. Machinery and product share one `/build` verb until the work shows they
need two.

## The rules that override everything

1. **Raw material and recordings never reach a remote.** `.gitignore` is an allowlist.
   Her name and age may appear where they help explain the game; photos, video, voice
   and her school never go into a tracked file (core-rule 5).
2. **Nothing is pushed while the repo is public,** unless the owner says so for that push
   (core-rule 7).
3. **The simulation is deterministic.** Same level and same program give the same run.
   Replay, tests and telemetry all depend on it.
4. **Telemetry serves learning and carries no personal data:** random IDs, no names, no
   free text, internal use only, and it never changes the game (`ADR-0003`).
5. **Played beats planned.** A design question is not settled until a build was played and
   `/playtest` recorded it.

The project's other rules are in `_meta/core-rules.md`.

## The verbs

Claude Code uses `/name`. Codex uses `$name`. Both read the same skill files.

| Verb | Starts from | Answers |
|---|---|---|
| **`/start`** | nothing | Where are we, and what are the next blocks? Read only |
| **`/build [block]`** | an approved block | Does the game, or its machinery, do this, with tests? |
| **`/design [topic]`** | a level, mechanic or concept | What does this teach, and how will the player meet it? |
| **`/playtest`** | a build and one question | What did the player do, and what do we change? |
| **`/ingest [source]`** | a source file or archived doc | What is in it, what still holds, and where does it live now? |
| **`/handoff`** | the end of a session | Can a cold session pick up from the files alone? |

Add a verb only when the same kind of work has repeated. Every verb obeys
`_meta/vector-protocol.md`: load, present the choices, stop.

**Decisions are interviewed, in every verb.** The mechanic is `~/.claude/CLAUDE.md`
§ Decisions. In backlog mode, reversible ones are taken on recommendation instead
(`_meta/vector-protocol.md`). Claude and Codex review each other's governance changes under the same file's
§ Independent governance reviews, and each design batch and push under core-rule 12.

## Opening and closing a session

Run `/start`, or `$start` in Codex. `_meta/session-state.md` is the resume pointer. When it
disagrees with the disk, the disk is right. `/handoff` closes the session.

## Map

- `~/.claude/CLAUDE.md` — the portable rules, and the authority for them
- `_meta/brief.md` — the owner's words and the coverage checklist
- `_meta/core-rules.md` — this project's own rules
- `_meta/vector-protocol.md` — how a verb enters and presents work
- `_meta/architecture.md` — the deterministic core, the Godot views, the event log
- `_meta/engineering-standard.md` — Godot version, GDScript habits, tests
- `_meta/playtest-standard.md` — how one playtest runs and is recorded
- `_meta/planning-method.md`, `_meta/ingestion-standard.md` — plans; sources into records
- `_meta/ingestion-queue.md` — sources waiting for `/ingest`
- `_meta/decisions/` — decision records
- `_meta/plans/bootstrap.md` — the build plan and the current blocks
- `_meta/audits/` — reviews, with their evidence
- `_meta/archive/` — superseded documents, kept as sources
- `INDEX.md` — the longer map
- `game/` — the Godot project. `.github/workflows/` — CI and web deploy
- `design/` — the game's knowledge: vision, curriculum, levels, telemetry events
- `Raw/`, `Input/` — originals and the intake queue, gitignored

## Conventions

- Dates are `YYYY-MM-DD`.
- Tests: `./game/run_tests.sh` from the repository root. Godot is `~/.local/bin/godot`.
- Commit named paths only (`~/.claude/CLAUDE.md` § Project governance).
- In chat, expand every id on first use: what it is, plus one example.
