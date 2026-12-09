---
title: Doc-audit manifest
type: note
status: active
date_added: 2026-12-02
manifest_version: 1

scope:
  include:
    - CLAUDE.md
    - INDEX.md
    - _meta/*.md
    - _meta/decisions/*.md
    - .claude/skills/*/SKILL.md
    - design/*.md
  exclude:
    - _meta/plans/**          # plans are transient work products, not governance
    - _meta/audits/**         # evidence of past reviews, not rules
    - "**/archive/**"         # archived means out of the active index
  external:
    - ~/.claude/CLAUDE.md     # the global rules that bind this project

conventions_of_record:
  - ~/.claude/CLAUDE.md
  - _meta/core-rules.md
  - _meta/vector-protocol.md
  - _meta/architecture.md
  - _meta/engineering-standard.md
  - _meta/playtest-standard.md
  - _meta/planning-method.md
  - _meta/ingestion-standard.md

state_signals:
  - _meta/session-state.md
  - _meta/plans/bootstrap.md
  - _meta/ingestion-queue.md
  - _meta/ingestion-log.md
  - .agent-setup.json
  - git log

mechanical_checker: ""

last_audited:
  full_set: 2026-12-08   # baseline: _meta/audits/governance-revisit-2026-12-08/report.md
---

# Doc-audit manifest

What `/audit-docs` reviews here, and what it measures against. It points at the rules and
state signals and restates neither. The skill's `references/manifest-template.md` explains
the fields. The `mechanical_checker` field identifies the configured checker.

## Waivers: findings reviewed and intentionally kept

| id | finding | location | accepted | reason | review by |
|----|---------|----------|----------|--------|-----------|
| _(none yet)_ | | | | | |
