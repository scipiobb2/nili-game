# Session state

Resume pointer. When it disagrees with the disk, the disk is right.

- **Date:** 2026-12-19
- **Session:** 6 closed (2026-12-09 to 2026-12-19). Next is session 7.
- **Working mode:** backlog mode (`_meta/vector-protocol.md`, Two shortcuts); for the
  capabilities, the owner's roadmap `ADR-0040`: build step by step in one long session,
  each block closed by a UX review. Pushes, money and anything hard to undo still stop.

## What is live

- Session 6: the maze lab, blocks 4.8 to 4.10, 4.13, 4.14, 4.18, 4.19 (difficulty dial,
  looks, lamp, buttons, new maze and sizes, view angles, 3D peek; `ADR-0036` to
  `ADR-0039`); the capabilities catalogue 4.16 (`design/capabilities.md`); the roadmap
  `ADR-0040` (`ADR-0010` reopened in part for facing). Reviews in `_meta/audits/` dated
  2026-12-19.
- Pushed to `b5a5c8f` on 2026-12-19 after the Codex push review; CI green.
- Tests: `./game/run_tests.sh` (263, plus the hero library's Python check). Play checks:
  `game/tests/visual/`, the maze lab's in `play-check-maze.md`.
- Codex reviews: `review.py` needs absolute `--output` and `--root-request` paths, and
  `--file` lists built as a quoted bash array (the folder name has a space). The pinned
  model is in its config; check it before announcing it.

## Waiting on the owner

- Play the maze lab (4.12), the loop prototypes (4.1u–4.1w) and the "too late" mark.
- Review the plan's Taken on recommendation list, now with `ADR-0036` to `ADR-0038`.
- Art and sound sources (block 4.4).
- The session "Define second-opinion points in existing projects": answers on eight
  projects; its Commerce branch is unmerged (carried from session 5, not rechecked).
- Her first playtest (4.1b): postponed until the game is more mature.

## Recommended next

Block 4.21: `/design` the rule editor at scale, ending in a UX checklist; its design
review also covers `ADR-0040`. Then the capability blocks 4.22 to 4.26 in order, with
4.20 (memory, exploring in the dark, the lamp as normal) after 4.25 and before 4.26.
