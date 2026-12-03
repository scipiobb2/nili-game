---
title: ADR-0003 Telemetry is a teaching instrument
type: decision
status: accepted
date_added: 2026-12-02
---

# ADR-0003: Telemetry is a teaching instrument

**Decision.** The game records telemetry from the start. Its purpose is to learn how
children program in it: which programs they build, where they get stuck, which concepts
land. Building it is also part of the owner's learning goal.

**Guardrails**, carried from the 2026-01 event schema:
- Random IDs made by the game, never derived from the device.
- No names, no direct personal data, no free text typed by the player.
- Internal use only: improving the game. No advertising, no sharing.
- Telemetry never changes the game and never blocks it.

**Shape.** One event stream per run, produced by the core (`_meta/architecture.md`, The
event log). The same stream feeds replay, golden tests and telemetry. It is saved
locally first; where web builds send it is decided with hosting (bootstrap Phase 1).

**Why.** The owner's point on 2026-12-02: the game exists to teach, so how it is played
is the main evidence for improving it, especially early. One player's notes are not
enough once other children play.

**Alternative weighed.** Playtest notes only. Rejected: they miss what the player built
step by step, and give the owner no experience of building telemetry.

**Open.** Before any public release (the Steam gate), re-check children's privacy rules,
such as COPPA in the US, against the event list. Not verified on 2026-12-02.

**Source.** Founding review finding 4, reversed on the owner's answer of 2026-12-02. The
original schema is `_meta/archive/2026-01-sprint-era/docs/event_schema.md`, ingested into
`design/telemetry.md` on 2026-12-02.
