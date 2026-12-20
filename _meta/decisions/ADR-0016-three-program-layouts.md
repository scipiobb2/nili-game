---
title: ADR-0016 The program has three layouts the player switches between
type: decision
status: accepted
date_added: 2026-12-04
---

> **Superseded in part 2026-12-20 (`ADR-0045`):** the Workshop layout goes and the player no
> longer switches layouts; Column is the one layout. Mini stays a later block (4.5), to be
> decided then; the pointer and the rest stand.

# ADR-0016: The program has three layouts the player switches between

**Decision.** The program (the rule cards, ADR-0012) can be shown at three sizes. The
player switches between them at any time; the maze can be run in all three.

| Layout | Program | Maze | For |
|---|---|---|---|
| **Workshop** | Big, most of the screen | Small, still runnable | Long, complex programs; grown-up challenges |
| **Column** | The whole right column, full height | Large | Building and running side by side; the default |
| **Mini** | Minimized to a slim strip | Full size | Solving by hand, watching the maze |

- One stored program; each layout only renders it, so switching never changes it.
- In Column layout the action log moves under the maze as a strip of icons (block 4.1i).
- The pointer of ADR-0015 shows in every layout. In Mini, how it shows is decided when
  Mini is built.

**Why.** The owner, 2026-12-04. The rule panel held about three cards (368 of 720
pixels, cards 76 pixels tall). Later programs may need a whole workshop screen, and the
owner wants the game to be fun for grown-ups too, who will want the workshop big and the
maze small. A child solving by hand probably wants the maze big: a hypothesis until a
playtest (core-rule 11). Playtest question: in which layout does she follow a Go best,
and does she switch on her own? The decision stands either way: one fixed layout cannot
serve both a long program and a big maze.

**Build order (a recommendation, reversible).** Column first, since it is the default and
unblocks the pointer and drag-and-drop; Workshop when programs outgrow the column; Mini
last.

**Alternatives weighed.**
- Column only: simplest, but runs out of room for complex programs.
- Workshop only: most room, but while designing she loses sight of the maze situations
  the cards picture.
- Cards in a row under the maze: keeps the maze wide, but works against top-to-bottom code.

**Forecloses.** Nothing; each layout is view code.

**Reversible?** Yes.

**Source.** The owner's answer to decision D of the execution-model `/design`,
2026-12-04.
