---
title: Core rules, this project's own rules
type: note
status: active
date_added: 2026-12-02
---

# Core rules

The rules every write in this project obeys, in any verb. The universal rules (absolute
dates, flag don't normalize, archive never delete, point at the authority, commit named
paths) live in `~/.claude/CLAUDE.md` § Project governance and are not restated here.
Engineering rules live in `~/.claude/CLAUDE.md` § Code and `engineering-standard.md`.

## Sources and records

1. **Originals stay untouched.** `Raw/` holds them as they arrived. A record summarizes
   and points back to its original; it never replaces it.
2. **Old documents are sources, never live rules.** Anything in `_meta/archive/` or `Raw/`
   becomes live only by `/ingest`: read, judged, and recreated in this project's own
   shape. Nothing is copied across as it was.
3. **Game knowledge lives in `design/`.** Vision, curriculum, levels and the telemetry
   event list. A rule about how we work lives in `_meta/`. One home per fact.
4. **A decided fork is a decision record** in `_meta/decisions/`, numbered `ADR-NNNN`.
   Plans close; decisions stay.

## Privacy and publication

5. **Name and age yes; recordings and location no** (`ADR-0006`). Records may name the
   player and give her age where it helps explain the game. No tracked file holds a photo,
   video or voice recording of a child, a school, or anything that locates her. Other
   children are "player 2", "player 3".
6. **Raw material never reaches a remote.** `.gitignore` is an allowlist, so a new
   top-level folder stays local until named there.
7. **No push while the repo is public,** unless the owner says so for that push. Bootstrap
   Phase 1 settles visibility and hosting. **Commits need no ask** (the owner, 2026-12-07):
   a finished unit of work with a green suite is committed by named paths in the session
   that made it. Only the push waits for the owner.
8. **Other children play only with their parent's agreement,** and their sessions follow
   the same telemetry rules (`ADR-0003`).

## The game

9. **Deterministic simulation.** Same level and same program give the same run. No frame
   time, wall clock or unseeded randomness inside the core (`architecture.md`).
10. **Telemetry never changes the game** and never blocks it. A failed send is a debug
    line, not an error the player sees.
11. **Played beats planned.** A design or teaching claim is settled only by a recorded
    playtest (`playtest-standard.md`). Until then it is a hypothesis, and records say so.
    The owner's play of a prototype settles controls and build order, never a teaching
    claim (`playtest-standard.md`, Owner play).

## Second opinion

12. **The other model reviews each design batch and each push** (`ADR-0020`): at the close
    of a `/design` session, and before any push, the model that did not write the work
    reviews it with a brief from `review-briefs.md`. Findings are dispositioned first; a
    push request carries them. Governance changes keep their own review
    (`~/.claude/CLAUDE.md` § Independent governance reviews).
