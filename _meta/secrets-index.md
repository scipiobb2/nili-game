---
title: Secrets index, where credentials live
type: note
status: active
date_added: 2026-12-02
---

# Secrets index

Where each credential lives. Never the value. No secret goes in source, in a tracked
file, or in chat (`~/.claude/CLAUDE.md` § Code).

| Secret | Used by | Lives in | Since |
|---|---|---|---|
| _(none yet)_ | | | |

Expected later, each added here when it is created:

- A hosting upload key (for example an itch.io key for CI), stored as a GitHub Actions secret.
- A telemetry endpoint key, if the event sink needs one.
- Steamworks credentials, at the Steam gate.
