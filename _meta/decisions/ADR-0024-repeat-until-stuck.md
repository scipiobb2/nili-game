---
title: ADR-0024 "Repeat until stuck" reads `while not hero.stuck():`; a hidden round limit stops endless loops
type: decision
status: accepted
date_added: 2026-12-07
---

> **Amended 2026-12-19 (the owner, block 4.28):** the round limit rises from 30 to 500. It
> stays only as a safety net against a program that never ends; Esc still stops a loop.
>
> **Amended 2026-12-19 (`ADR-0043`, `ADR-0044`, block 4.21d):** "repeat until stuck" is how
> one block runs, not a loop round the whole program. `hero.stuck()` and the round limit
> count per block; Esc and the goal end the whole Go; at the limit the block ends and the
> next block runs (`ADR-0044` point 14). "One loop card at a time" under Consequences now
> means one way to run per block.

# ADR-0024: "Repeat until stuck" reads `while not hero.stuck():`; a hidden round limit stops endless loops

**Decision.**

- The second loop card (`ADR-0022`, block 4.1v) runs the whole program again and again
  until a round changes nothing: no move and no chalk mark. In code it reads:
  ```python
  while not hero.stuck():
      if hero.only_one_way_on(): hero.take_that_way()
  ```
  `hero.stuck()` is true when the last round changed nothing; before the first round it is
  false, so the program always runs at least once.
- **A round limit stops a loop that never gets stuck,** such as two rules that walk the
  hero left, then right, for ever. The limit is a number in the program config
  (`config/program.tres`), 30 rounds to start. It is not shown in her code. When it is
  reached the run stops after that round with a note: "Stopped after 30 rounds: the hero
  never got stuck. Is it going back and forth?" The core records the stop as an event.
- Esc stops it after the round playing now, as with Repeat ×N (`ADR-0021`). Reaching the
  goal ends it.
- The level step limit of `design/requirements.md` (R18, a puzzle limit on a level's
  moves) is a different idea and stays apart.

**Why.** The owner's answer "1, as you recommended" (2026-12-07). The short form reads like
plain words. Real Python also has limits a program does not show, such as the recursion
limit; here the game is the one who stops a runaway program, and the note says why.
Whether she reads `stuck()` as intended is untested until a playtest (core-rule 11).

**Alternatives weighed.**
- The limit in the code (`for _ in range(30):` with `if hero.stuck(): break`): every line
  honest, but it brings `break` and a nested loop long before she needs them.
- Count moves instead of rounds: close to "step limit", but that term already names the
  level's puzzle limit; mixing them blurs both.

**Consequences.**
- The hero library (`ADR-0018`, block 4.1m) gains `stuck()` with the meaning above.
- The program can carry one loop card at a time: Repeat ×N or Repeat until stuck.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer to the step-limit question of block 4.1v, 2026-12-07.
