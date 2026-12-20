---
title: Brief, the owner's words and the coverage checklist
type: note
status: active
date_added: 2026-12-02
---

# Brief

What the owner asked for, in their words where short, and where each ask is covered.
`/handoff` updates the Status column.

## The founding request, 2026-12-02

Continue developing the Nili game, starting with a deep review of every assumption:
technology, structure, strategy, requirements, and whether it all connects and is clear.
Two goals: the owner's daughter learns some programming, and the owner may enjoy it and
maybe publish on Steam, as an example of small-scale indie game development. Set it up
as a standard project, coding-led but open to ingesting references. Plan it, and say when
to switch to the new folder.

## The original brief, 2025

From `Raw/drive-2026-12-02/Nili game/Initial planning/Initial planning prompt.docx`,
summarized: a game between a dungeon crawler and an auto-battler where you advance by
coding the hero's logic. Start with a cute animal in a maze, steered by arrow keys, with
each action shown as a method call. Mazes grow until steering by hand is tedious, so the
player learns to send the hero off with a list of instructions, read signs, and use if.
Later: monsters, breadcrumbs, curses that teach inheritance, and Python. "Principle first
and later Python." Ready for production from the start, in small iterations that children
can try.

## Coverage checklist

| id | Ask | Covered by | Status |
|---|---|---|---|
| B1 | Deep review of technology, structure, strategy, requirements, clarity | `_meta/audits/2026-12-02-founding-review.md` | done |
| B2 | Decide what to keep and change | Review answers; the records in `_meta/decisions/` | done |
| B3 | A standard dual project (Claude Code and Codex) | This scaffold; `.agent-setup.json`; Codex scope review closed; native Claude `/start` proven 2026-12-08 | done; native Codex `$start` check pending |
| B4 | Old meta layer re-evaluated and recreated, not copied | `_meta/ingestion-log.md` (every source logged); `design/` | done |
| B5 | Room to ingest references | `/ingest`, `Input/`, `Raw/` | done |
| B6 | Install Godot | Godot 4.7.2 at `~/.local/bin/godot` (`ADR-0001`, Version) | done |
| B7 | Repo visibility and hosting, a few dollars acceptable | `_meta/decisions/ADR-0005` | done |
| B8 | The daughter learns programming by playing | `design/concept.md`, `design/curriculum.md`; experiments E1–E3, the rule model (4.1k, 4.1l), picture-card editing (4.1h) and prototypes of Repeat ×N, Repeat until stuck and "otherwise" (4.1u–4.1w), the browsable log, the way back, the hero's library in real Python, Workshop and scoring with honey jars (4.1m–4.1q), and the "too late" mark (4.7) built; the maze lab (difficulty dial, looks, lamp, sizes, view angles, 3D peek; 4.8 to 4.19) built and the capabilities catalogue (4.16) done 2026-12-19, with the roadmap `ADR-0040`; plan Phase 4–5; the rule editor at scale (4.21, `ADR-0041`) and the capabilities random choice, breadcrumbs, the exit next to me, facing and turns (4.22–4.25, `ADR-0042`) built 2026-12-19; the owner played the editor and chose its redesign (`ADR-0043`); the program kept between launches; the editor screen with repeat blocks, saved programs, a Test tab and one layout (4.21d to 4.21g, `ADR-0044`, `ADR-0045`) built 2026-12-19 and 2026-12-20 | in progress; next the owner's play of the editor screen and its play check, then the lamp decision and memory (4.20); her first playtest waits (4.1b) |
| B9 | Telemetry to learn how the game is played | `ADR-0003`, `ADR-0009`; `design/telemetry.md`; local sink; each maze's seed, size, difficulty and settings version (2026-12-19); a local log per run, named by an id in the maze lab (4.29), not telemetry | in progress: local only |
| B10 | Maybe Steam, as an indie example | `ADR-0002`: a later gate | parked |
| B11 | Say when to switch to the new folder | `_meta/plans/bootstrap.md`, You are here | done |
| B12 | A second opinion from the other model beyond governance (2026-12-04) | `ADR-0020`, core-rule 12, `_meta/review-briefs.md`; design-batch and push reviews in `_meta/audits/` (2026-12-04, 2026-12-07, 2026-12-08, 2026-12-19, 2026-12-20) | done |
