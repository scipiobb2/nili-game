---
title: Ingestion log, what each source became
type: register
status: active
date_added: 2026-12-02
---

# Ingestion log

One row per ingested source, newest last. The steps are `ingestion-standard.md`.

| Date | Source | Kept, and where | Dropped, and why | Flags |
|---|---|---|---|---|
| 2026-12-02 | `Raw/drive-2026-12-02/Nili game/Vision/`, three files. "Only vision" and "simple" are cut-down copies of `Nili game vision.docx`, word for word, so only the full file was judged | Concept, teaching spine, concept order, debugging as curriculum, metaphors, must-haves, later features, feel, risks -> `design/vision.md`. Deterministic core, event log, levels as data, web without headers: already in `_meta/architecture.md` | Godot 4.3 and its CI sample (pinned 4.5.1, upgrade is block 1.3). The web header workaround (thread support is off). Command code that awaits a `Node2D`, and the hero as `CharacterBody2D` (break the core and views boundary). Timestamped trace events (core-rule 9; the event log uses steps). The child's age (core-rule 5). Chromebook support (`ADR-0002`). Git LFS advice (already in `.gitattributes`) | Repeat-or-`if` order, absolute-or-turn moves, when generated mazes arrive, the game's name: plan, Open decisions. Deploy on every push (source) against deploy on a `v*` tag (`deploy-web.yml`): the workflow stands |
