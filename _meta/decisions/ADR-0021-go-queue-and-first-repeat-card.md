---
title: ADR-0021 The Go queue stays a control; her first loop is a Repeat card around the rules
type: decision
status: accepted
date_added: 2026-12-07
---

> **Amended 2026-12-19 (`ADR-0043`, `ADR-0044`, block 4.21d):** the program is a list of
> blocks, and Repeat ×N is how one block runs, not a card round the whole program. The
> count, the queue of Gos and Esc stay as written here.

# ADR-0021: The Go queue stays a control; her first loop is a Repeat card around the rules

**Decision.**

- **The queue of Gos is a game control, not code.** Pressing Space while a pass plays
  back adds a Go to the queue (block 4.1l). It is never drawn in her program or in the
  Code view. It works like a game's main loop: it hands control between her and the
  program.
- **Her first loop is a card she earns: "Repeat ×N" around the whole rule list.** She
  sets N before Go. The Code view shows it only once she has the card, as real Python:
  ```python
  for _ in range(5):
      if hero.leads_nowhere(): hero.chalk_here()
      if hero.only_one_way_on(): hero.take_that_way()
  ```
  N never changes while the loop runs, so the screen matches the code.
- **Pressing Space again and again is the tedium that makes the card wanted**
  (`design/vision.md`: loops come from tedium). The queue stays after she earns the card,
  as the hand-made version of the same idea.
- **The next rung is "repeat until nothing changes"**, a `while` loop. It is the
  queue's drop rule (a pass that changes nothing ends the queue) made into code she
  chose.

**Why.** The owner named the queue a global `for` loop on 2026-12-04. Shown as code it
would be `for go in range(3):` whose count grows while it runs, which a fixed `range(N)`
never does, so the screen would stop matching the code (`ADR-0013`). (A `for` over a
list that grows can absorb new items, but that is not the loop she would be shown.)
Keeping the queue as a control and giving her a real loop later keeps the owner's idea
as the motivation, and keeps every line of code she sees valid Python. The research of 2026-12-07 found that the games it
could check teach a fixed-count repeat as the first loop (Code.org Course C, fetched;
Lightbot, from search snippets). That evidence is medium confidence. Whether the queue's
tedium makes her ask for repeat is untested until a playtest (core-rule 11).

**Consequences.**
- `ADR-0013` said repeat would first appear as a `while` loop. The first loop is now a
  fixed count (`for`); `while` is the rung after it. `ADR-0013` carries a note.
- The queue lives in the views today (`game_root.gd`, `_queued_gos`). The Repeat card is
  part of her program, so its loop belongs in the core and its passes are events, like
  every other run step (core-rule 9; replay and telemetry depend on it).
- The queue's handling, from the owner's notes of 2026-12-04, is build work under this
  decision, with these defaults: a larger counter beside Go; Esc drops the waiting Gos
  and lets the current pass finish (the core has already run it); holding Space adds Gos
  at the arrow keys' repeat pace.
- **During a Repeat ×N run** (the owner, 2026-12-07, design-batch review finding 1): one
  Go always runs her whole program once, so with Repeat ×5 a waiting Go means five more
  passes. Esc drops the waiting Gos and stops the Repeat after the pass playing now; each
  pass is complete, so the board stays consistent. The core therefore runs a Repeat pass
  by pass.

**Open.**
- Running N passes without the playback: settled 2026-12-07 (the owner, "1, as you
  recommended"). Every pass plays back at the chosen speed; the speed control covers
  long runs. A skip-to-the-end control waits until long loops feel slow in play.
- Where Repeat sits in the teaching ladder: answered as a build order by `ADR-0022`; the
  teaching order is plan block 4.1x.

**Alternatives weighed.**
- Show the queue as a loop now, `for go in range(3):` counting down: uses tedium she
  already feels, but the count grows mid-run, so the code shown is not real Python.
- Keep the queue a control with no link to loops; repeat arrives later as any card:
  clean code, but drops the owner's idea that ten Space presses are a hand-made `for`.

**Forecloses.** Showing the queue itself as code.

**Reversible?** Yes. Nothing of the Repeat card is built yet.

**Source.** The owner's answer "3, as you recommended" to the first decision of the
outer-loop `/design`, 2026-12-07.
