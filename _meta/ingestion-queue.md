---
title: Ingestion queue, sources waiting for /ingest
type: register
status: active
date_added: 2026-12-02
---

# Ingestion queue

Sources waiting for `/ingest`, in the order to take them. `/ingest` removes a row when it
logs it in `ingestion-log.md`. How each is handled is `ingestion-standard.md`.

| Source | Where | Expected home |
|---|---|---|
| Game vision (three versions) | `Raw/drive-2026-12-02/Nili game/Vision/` | `design/vision.md` |
| Telemetry event schema | `_meta/archive/2026-01-sprint-era/docs/event_schema.md` | `design/telemetry.md` |
| Old repo vision (TPM spec) | `_meta/archive/2026-01-sprint-era/docs/product/vision.md` | `design/vision.md`, open decisions |
| High-level goals, upstream spec, TPM spec, backlog YAML | `Raw/drive-2026-12-02/Nili game/Sprint pipeline/` | `design/`, open decisions |
| ADR-001 grid coordinates | `_meta/archive/2026-01-sprint-era/docs/adr/` | `_meta/decisions/` |
| Release process and checklist | `_meta/archive/2026-01-sprint-era/docs/release_*.md` | `engineering-standard.md` or a release standard |
| Conventions, system status, sprint docs | `_meta/archive/2026-01-sprint-era/docs/` | mostly superseded; check for anything missed |
| ChatGPT and Gemini reports, framework search | `Raw/drive-2026-12-02/Nili game/Initial planning/` | `design/` research notes |
| Setup notes (environment, release, bash) | `Raw/drive-2026-12-02/Nili game/Setup/` | `engineering-standard.md` |
| `game/src/README.md` | in the code | replaced in Phase 2 |
| Planning-agent and coding-agent prompt libraries | `Raw/drive-2026-12-02/Planning agent/`, `Coding Agent/` | reference only; five ideas noted in the founding review |
