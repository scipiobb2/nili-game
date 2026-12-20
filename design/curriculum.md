---
title: Curriculum, what each mechanic teaches and how the player meets it
type: design
status: draft
date_added: 2026-12-04
---

# Curriculum

One entry per mechanic or concept, in the order the player meets them. Every entry is a
hypothesis until a playtest settles it (core-rule 11). Decisions live in their records;
this file says what they teach.

## Rules, first rung: plain `if`s, run once per Go

Settled by the execution-model `/design` of 2026-12-04: `ADR-0013` to `ADR-0018`. The
owner's play that started it is in `design/concept.md`.

- **The concept it teaches:** a program is a list of instructions run in order, top to
  bottom. Each rule is `if condition: action`. Every rule whose condition holds acts,
  checked where the hero stands at that moment. One Go runs the list once. The rules
  sense the tiles next to the hero; "the way back" is the tile it came from, drawn dashed
  on the board as on the cards (`ADR-0030`), so a bump changes nothing for them.
- **The concept it assumes:** moving the hero by hand with the arrow keys, and that the
  bear repeats the route (E1).
- **How she meets it:** she switches rules on, or builds them from cards, and presses Go.
  A pointer steps down the cards: "yes" with a tick, then the hero acts; "no" with a
  cross. Pressing Go again and again to cross a long corridor is the tedium that will make
  repeat welcome later.
- **Blocks allowed:** the three conditions (one way on, dead end, leads nowhere) and the
  three actions (take it, turn back, chalk it). No step limit at this rung: one Go is one
  pass.
- **Failure:** rules that contradict each other both act; that is hers to notice. A rule
  that never fires shows "no" every time. The E3 starter order no longer seals a dead
  branch under plain `if`s (`ADR-0014`, tested); finding an order that does, a chalk rule
  straight after the walker (chalk it, take it, chalk it, turn back), is the first puzzle.
- **What to watch in a playtest:** does she follow the pointer, and can she say why a rule
  did nothing? Does she reorder rules on purpose? Does a "too late" mark
  (`ADR-0035`) lead her to a working order? Does pressing Go repeatedly make her ask
  for something that repeats?

## Repeat ×N, her first loop

Settled by the outer-loop `/design` of 2026-12-07: `ADR-0021`. Built as an owner prototype
the same day (block 4.1u): a framed line with − and +, not yet a picture card she earns.

- **The concept it teaches:** a loop runs the same instructions a set number of times.
  The count is fixed before the loop starts.
- **The concept it assumes:** one Go runs the rules once (the rung above), and the queue
  of Gos: pressing Space during a playback adds another pass.
- **How she meets it:** crossing a long maze takes many Space presses, one per pass. The
  card "Repeat ×N" wraps the whole rule list; she sets N and presses Go once. The Code
  view shows `for _ in range(N):` above the indented rules, and the count goes down on
  screen each time round (`design/research-notes.md`, repeat made visible).
- **Blocks allowed:** the rung above's conditions and actions, plus Repeat around the
  whole list. Repeat around a single action comes later.
- **Failure:** too large an N runs passes that change nothing; too small leaves the hero
  short. Both show on the board. Whether a loop that changes nothing stops early is the
  `while` rung's job, not this one's.
- **What to watch in a playtest:** does pressing Space many times make her ask for
  something that repeats? Does she set N from the maze (counting corridors) or by trial?
  Does she read the count going down?

## Next rungs (built first, placed later)

After Repeat ×N come "repeat until nothing changes" (`while`), "otherwise" (`elif`) and
"end turn" (with the first function). They are built in that order, but where she meets
each one is planned once all of them can be played (`ADR-0022`). Each gets its full entry
here when that planning is done.

## Blocks one after another (built first, placed later)

Decided by the owner on 2026-12-19 (`ADR-0043`) and designed in block 4.21d
(`design/rule-editor.md`, The editor screen; `ADR-0044`). A hypothesis until she plays it
(core-rule 11). Where it sits among the next rungs is set with them (`ADR-0022`). Here
"block" means a repeat block of the program, not a card.

- **The concept it teaches:** a program runs in parts, one after another, and each part
  says how often it runs: once, N times, or until nothing changes. In Python, statements in
  sequence, each plain, a `for` or a `while`.
- **The concept it assumes:** Repeat ×N and "repeat until stuck" round the whole program,
  and that a pass that changes nothing means stuck.
- **How she meets it:** a maze where two jobs get in each other's way when they run in one
  loop. A small case, checked in both hero libraries by the design review of 2026-12-19
  (`_meta/audits/design-batch-review-2026-12-19-d/`), with the facing and turn cards: the
  maze `.##` over `S.G` (S the start, G the exit, # a wall). Block 1, until stuck: wall on
  my left, turn right. Block 2, until stuck: wall on my right, step. The hero reaches the
  exit. The same two rules in one "until stuck" block stall in the middle. The head of each
  block shows "round 3", then "done". The level she plays is designed with the next rungs;
  this one proves the mechanic, not the fun.
- **Cards allowed:** the rungs above, plus "+ new block" and the three ways a block runs.
  No block inside a block (`ADR-0043`).
- **Failure:** the hero stops after the first block, or the second block starts too early.
  Both show on the board and on the block heads. Never an error message.
- **What to watch in a playtest:** does she split the program herself, or only when shown?
  Does she read "done" on a head as "the next block now"? Does she choose how a block runs
  before or after filling it?

## Exploring in the dark: the hero's map (designed, not built)

Designed in block 4.20 on 2026-12-20 (`design/exploring-in-the-dark.md`; `ADR-0046` to
`ADR-0049`), taken on recommendation (owner to review). A hypothesis until she plays it
(core-rule 11). Where it sits on the ladder is block 4.1x's.

- **The concept it teaches:** a program can use data it gathered earlier. The hero keeps a
  map of what its lamp has lit; the dark part of the board is what it does not know.
- **The concept it assumes:** rules, repeat until stuck, and breadcrumbs ("been here").
- **How she meets it:** a maze in the remembered lamp where the hero walks back through
  explored ground although the exit has been seen. The card "the exit is known" with "head
  for the exit", one rule in a "repeat until stuck" block, walks it straight there over
  known tiles, one step each time the action runs.
- **Cards allowed:** the rungs above, plus "the exit is known" and "head for the exit";
  later "a dead end ahead, that I know of", passage marks, and sending the pet.
- **Failure:** a card about far tiles answers "no" in the dark, so the hero walks on as
  before; nothing breaks, and the dark on the board shows why.
- **What to watch in a playtest:** does she read the dark as "the hero does not know"? Does
  "that I know of" make sense, or does she expect the card to see through walls?
