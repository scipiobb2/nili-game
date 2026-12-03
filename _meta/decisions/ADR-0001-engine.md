---
title: ADR-0001 Godot 4, GDScript and Simulated Python
type: decision
status: accepted
date_added: 2026-12-02
---

# ADR-0001: Godot 4, GDScript and Simulated Python

**Decision.** The game is built in Godot 4 with GDScript. The player programs with
"Simulated Python": blocks that look like Python (indentation, colons, a read-only code
view) and that the game interprets itself. No real Python runs inside the game.

**Why.** One project exports to desktop (for Steam) and to web (for playtests). Godot is
free under the MIT licence, with no royalties. GDScript reads like Python, so the owner's
Python fluency carries over. Interpreting our own small language keeps the web build
light and lets the game pause, highlight and replay each step.

**Alternatives weighed.**
- Python with Pygame or Arcade: native to the owner, but weak web export and awkward
  Steam packaging.
- A web stack (Phaser, TypeScript): best on web, but desktop and Steam need a wrapper, and
  it adds a language.
- Unity: heavier, C#, nothing in the vision needs it.
- Real Python in the game (WebAssembly or a GDExtension): large downloads and fragile web
  builds; ruled out for the game runtime.

**Forecloses.** Children typing real Python inside the game, for now. A desktop-only
"expert mode" could revisit it later as a new decision.

**Reversible?** Engine: only at great cost once content exists. Simulated Python: yes,
it is our own format.

**Version.** Pinned to 4.7.2, matching CI. Upgraded from 4.5.1 on 2026-12-02, while the
code was small (bootstrap block 1.3, the owner's choice). The suite passed unchanged.

**Source.** Founding review, `_meta/audits/2026-12-02-founding-review.md` finding 2;
approved by the owner on 2026-12-02.
