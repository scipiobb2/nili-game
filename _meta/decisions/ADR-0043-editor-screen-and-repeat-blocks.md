---
title: ADR-0043 The editor becomes its own screen, and repeats come in blocks one after another
type: decision
status: accepted (the owner, 2026-12-19); the design that details it is block 4.21d
date_added: 2026-12-19
---

# ADR-0043: The editor becomes its own screen, and repeats come in blocks one after another

**Decision.**

1. **One editor screen, without the maze.** It grows from Workshop; "Edit rules" opens it.
   The program is on the left, the choices on the right.
2. **Slot first.** Tapping a rule's When half shows only the When cards on the right,
   grouped by family; tapping one puts it there. The same for Do. Dragging still works.
   One thing is selected at a time (a rule half, a rule or a block), with a heavy frame;
   tapping empty space lets it go.
3. **Explanations.** Tapping a card on the right shows a short sentence and its picture
   before it is placed (the owner did not understand "Memory").
4. **On and off in words.** The tick boxes become a toggle that says "on" or "off"; they
   were read as a selection.
5. **Repeat blocks one after another.** The program is a list of blocks. Each block runs
   once, repeats N times, or repeats until stuck. Go runs the blocks top to bottom. No
   block inside a block yet. This reopens `ADR-0021` (Repeat ×N round the whole program)
   and `ADR-0024` (until stuck round the whole program); "otherwise" chains stay inside a
   block.
6. **Later, a second step:** a small test maze on the editor screen with a "new maze"
   button, to watch the rules run.

Making a rule, putting rules in blocks, and ordering them stay on one screen, but each
is a clear step of its own.

**Why.** The owner's play of the 4.21a and 4.21b editor, 2026-12-19: the drawers were
"not a bad idea", but "the whole relationship between those tabs ... and the bottom where
I actually put them into rules, it's horrible"; "I don't know what to press, when to
press, how to select the bottom rules, how to deselect"; setting and removing repeats was
"really bad"; "why only repeat everything? I can have one block that repeats that, and
then another block that repeats something else"; "We don't need to see the maze when we
do this". Workshop, with drag and drop, "seems not bad".

**Alternatives weighed.**
- Blocks inside blocks from the start: the most power, but deeper indentation on screen
  and in Python, and harder to drag.
- One loop round everything: no change, and not what the owner asked for.
- Keep editing in the Column beside the maze: the maze is not needed while editing.

**Supersedes in part.** `ADR-0041` points 2 to 4 (where the drawer opens, tap-a-card-first,
the loop as a bracket round the whole list). Its card list, the "?" half, undo and the
UX checklist stay.

**Reversible?** Yes; the blocks change the program's shape, so stored programs and the
hero library check move with it.

**Source.** The owner, 2026-12-19, after playing the new editor, and the answer "Yeah, do
as recommended" to the three options for repeat blocks.
