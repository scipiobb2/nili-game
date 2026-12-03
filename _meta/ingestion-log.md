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
| 2026-12-02 | `Raw/drive-2026-12-02/Nili game/Vision/`, three files. "Only vision" and "simple" are cut-down copies of `Nili game vision.docx`, word for word, so only the full file was judged | Concept, audience and age, market position, teaching spine, concept order, metaphors, debugging, must-haves and first command set, block editor choice (Blockly and plugins rejected), how programs run, stored data, other needs, feel, growth path, later features, risks -> `design/vision.md`. Rewritten the same day after the owner's correction (`ADR-0006`) restored details the first pass cut. Deterministic core, event log, levels as data, web without headers: already in `_meta/architecture.md` | Godot 4.3 and its CI sample (pinned 4.5.1, upgrade is block 1.3). The web header workaround (thread support is off). Command code that awaits a `Node2D`, and the hero as `CharacterBody2D` (break the core and views boundary). Timestamped trace events (core-rule 9; the event log uses steps). Git LFS advice (already in `.gitattributes`) | Repeat-or-`if` order, absolute-or-turn moves, when generated mazes arrive, the game's name: plan, Open decisions. Deploy on every push (source) against deploy on a `v*` tag (`deploy-web.yml`): the workflow stands |
| 2026-12-02 | `_meta/archive/2026-01-sprint-era/docs/event_schema.md` | Rules, identifiers, envelope, session, level and manual-move events, errors, example measures, schema change rules -> `design/telemetry.md` | Purposes for a public product: abuse prevention, rate limiting, retention (`ADR-0002`). "Maximize telemetry" framing, replaced by `ADR-0003`'s purpose | `t_ms` is added by the sink, since the core reads no clock (core-rule 9). `blocked_reason` values mapped to the code's enum. Program-run events left to Phase 3 |
| 2026-12-02 | `_meta/archive/2026-01-sprint-era/docs/product/vision.md` (the old repo's product spec) | Users, goals with targets, 20 requirements with checks, quality needs, non-goals, the first-session flow, level fields -> new `design/requirements.md`. The separate-web-editor option -> `design/vision.md` | Hosting question (settled by `ADR-0005`). Telemetry as "first-class product capability" for experimentation (`ADR-0003` sets its purpose). Timestamped trace (core-rule 9) | Tutorial size 8–12 against 5 in the plan; Chromebook priority against `ADR-0002`; command set without Attack. Device, tutorial size, local-model tooling: plan, Open decisions |
