---
title: ADR-0019 The log is a strip of icons that follows the view switch
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0019: The log is a strip of icons that follows the view switch

**Decision.**

- The player's log (`ADR-0017`) is drawn under the maze as a strip, one cell per effect:
  a move, a bump, a chalk mark, the goal.
- Each cell carries its cause as a badge: a key cap for a key press, a circle with the
  rule's number for a rule. Shape tells them apart, not colour.
- The program's view switch (`ADR-0012`) governs the strip too: Pictures and Symbols draw
  icons (an arrow, an arrow with a stop bar, a chalk cross, a flag); Words writes "up",
  "bonk", "chalk"; Code writes `move_up()`, `chalk_here()`.
- While the bear walks, the strip shows its route and lights up each cell in turn.

**Why.** The owner's choice of 2026-12-04, answering the open question "the log: icons,
words, or both" in `design/visual-language.md`. One switch for cards and log keeps the
fading from pictures to code in one place, and the Code view keeps showing her moves as
code lines, as the old text log did.

**Alternatives weighed.**
- Icons only: simplest, but the log stops showing moves as code.
- Icons plus a toggle back to the text log: two logs to keep in step.

**Forecloses.** Nothing.

**Reversible?** Yes; it is one view.

**Source.** The owner's answer "1" before block 4.1l, 2026-12-04.
