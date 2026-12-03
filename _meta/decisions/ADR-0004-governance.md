---
title: ADR-0004 This project layer replaces the sprint pipeline
type: decision
status: accepted
date_added: 2026-12-02
---

# ADR-0004: This project layer replaces the sprint pipeline

**Decision.** The game is run as a standard dual project (Claude Code and Codex): a lean
`CLAUDE.md` router, `_meta/` for rules and records, and six verbs. The 2025–2026 sprint
pipeline goes: task YAML contracts, sprint plans, the coding-agent playbook, both
`AGENTS.md` files and the A–F report format.

**Why.** The pipeline was set up for coding agents, using classical planning terms. It
produced about three lines of documentation per line of GDScript in its first month, and
its rules duplicate what the global rules and this layer now cover.

**What happens to the old documents.** They move to `_meta/archive/2026-01-sprint-era/`
and `Raw/`, unchanged. Anything still true is recreated through `/ingest`
(core-rule 2). Nothing old is live.

**Alternative weighed.** Keeping a lighter sprint cadence. Rejected for now: blocks in a
plan cover the same need with less upkeep.

**Reversible?** Yes.

**Source.** Founding review findings 4 and 6; approved by the owner on 2026-12-02.
