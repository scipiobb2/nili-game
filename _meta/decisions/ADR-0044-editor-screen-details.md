---
title: ADR-0044 The editor screen in detail: tap shows then puts, typed program names, blocks run in order
type: decision
status: accepted; points 1 and 2 by the owner, the rest taken on recommendation (owner to review)
date_added: 2026-12-19
---

# ADR-0044: The editor screen in detail

**Decision.** For block 4.21d. The design is `design/rule-editor.md`, The editor screen;
`ADR-0043` is the owner's decision it details. This record holds the forks.

Asked of the owner, 2026-12-19:

1. **A tap on a card shows it; a second tap puts it in.** The first tap opens its
   explanation (picture, words, a sentence, its code line) with "Put it in". Dragging places
   at once. Weighed: one tap places and the explanation shows afterwards (fast, but she may
   never read it); one tap places and a "?" corner explains (fast, a small extra target).
2. **A saved program's name is typed, with a default.** "Save as new" fills in "Program N";
   names stay on the device and are never sent (`ADR-0003`). Weighed: a picture and a
   number with no typing (no keyboard, harder to tell apart); six fixed slots (simplest, no
   names, may run out; block 4.30 redesigns saved programs anyway).

Taken on recommendation (owner to review):

3. **Rules are numbered across the whole program,** not per block, so keys 1 to 9, the run
   events and the Code view's notes keep one number per rule. Weighed: numbers per block,
   which need a block number in every event.
4. **A program of one block reads in code exactly as today;** block comments appear from two
   blocks on. Her first rungs and the stored cases keep their text. Weighed: block comments
   always, which shows structure she has not met.
5. **`hero.stuck()` belongs to its block,** and in the Python libraries it starts counting
   again once it says yes. Weighed: a reset line in her code, which is not real Python for a
   reader.
6. **Reaching the goal or Esc ends the whole Go;** later blocks do not run. Weighed: Esc
   ending only the running block, which makes Esc mean two things.
7. **Removing a block takes its rules,** with a note that undo brings them back; the last
   block is emptied, never removed. Weighed: rules moving into the block above (surprising,
   and it can join chains she did not build); refusing to remove a block with rules (an
   extra step for each rule).
8. **After a card goes in, the empty other half is selected next,** so a new rule is When,
   then Do. A tap on "+ new rule" makes no rule until a card goes in.
9. **The "Repeat & join" drawer goes:** how a block runs is set on its head, "otherwise" on a
   selected rule. The loop pictures stay on the block heads.
10. **With no loop card allowed, the program shows one block without a head** and no
    "+ new block", so her first rung looks like a plain list.
11. **A removed saved program moves to `user://programs/removed/`,** never deleted.
12. **Telemetry adds an optional `blocks` field and the `loop` value `blocks`;** no event is
    renamed and no value reused (`design/telemetry.md`, Changing the schema).
13. **The test maze (4.21f) sits under a "Test maze" tab** on the right when nothing is
    selected, beside "Code". It has a play of its own, so the maze's attempt is left as it
    was; its runs give no honey, are no telemetry attempt, and log under `editor_test`.

After the design review of 2026-12-19 (`_meta/audits/design-batch-review-2026-12-19-d/`):

14. **At the round limit the block ends and the next block runs.** Weighed: the limit ends
    the whole Go, as the reviewer proposed and `ADR-0024` said for one loop. Not taken: in
    Python a `while` loop whose `hero.stuck()` says yes ends and the next block runs, so
    ending the Go needs hidden state in the hero library that her code does not show. The
    limit is a safety net; it still ends a program that never gets stuck, block by block.
15. **The current program keeps the id of the saved program it came from,** not its name,
    and undo carries the id with the program. Weighed: finding the file by name, which can
    write over another program after a rename and an undo.
16. **Blocks keep their edges on every maze.** Only a single block that runs once loses its
    head where no loop card is allowed. Weighed: one headless block whenever loops are
    locked, which can join rules across old block edges.

**Why.** The owner's play of 2026-12-19 (`ADR-0043`): not knowing what to press, how to
select and how to let go; not understanding "Memory"; tick boxes read as a selection;
repeats only round everything. Each point above answers one of these with the smallest
change that keeps the program valid Python.

**Supersedes in part.** `ADR-0021` and `ADR-0024`, where they put the loop round the whole
program: a loop is now how one block runs. Their counts, the round limit, Esc and the queue
of Gos stay. `ADR-0041` points 2 to 4 were superseded by `ADR-0043`.

**Reversible?** Points 1 to 16 are view or file-format choices and reversible; the program's
file moves to version 2, which reads version 1, so going back needs a reader for version 2.

**Source.** The owner's answers of 2026-12-19 to two questions in block 4.21d; the rest is
this block's recommendation.
