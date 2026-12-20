---
title: ADR-0041 The rule editor at scale: drawers by where a card goes, loops as cards, values as chips, new cards marked
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-19
---

> **Superseded in part 2026-12-19 (`ADR-0043`, `ADR-0044`):** where the drawer opens,
> tap-a-card-first and the loop as a bracket round the whole list (points 2 to 4) give way
> to the editor screen (`design/rule-editor.md`, The editor screen). Point 1's Repeat & join
> tab goes too (`ADR-0044` point 9): the choices show the When or the Do cards for the
> selected half. The card list, the "?" half, undo and the UX checklist stay.

# ADR-0041: The rule editor at scale

**Decision.** For block 4.21. The design is `design/rule-editor.md`; this record holds the
forks and what was weighed.

1. **The card box.** Three tabs, by where a card goes: When, Do, Repeat & join. Each opens
   a drawer of only the cards the maze allows, in sections by family (around me, memory,
   looking ahead, chance and so on), in the catalogue's stable relative order; the drawer
   scrolls on its own. Only yes-or-no cards are conditions: a number sensor sits in a
   Compare card's slot. No search box.
2. **Where the drawer opens.** In Column, beside the column over the right of the maze, open
   until closed (its tab, Done, or Esc when no Go plays). In Workshop, beside the rules,
   always open. Esc stops a playing Go first, as today (`ADR-0021`); only when nothing plays
   does it close a picker, a chosen card or the drawer.
3. **Which rules run, and changing them.** A rule runs when it is switched on, finished
   and not locked; any other rule is left out of checks, chains and the no-rules note, and
   keeps its number. The whole rule card is the target for a When or Do card, whose role
   picks the half; each card's targets, also for taps and an empty program, are a table in
   the design. A card that does not run says one word: "locked", else "not finished", else
   "off". A rule is one card high. Tapping a rule selects it; only the
   selected rule shows icon buttons (up, down, unjoin, bin). A bin appears while
   dragging. A When or Do card put on the "+ new rule" slot starts a rule whose other half
   is a dashed "?"; Go skips it and shows "not finished"; the Code view shows a comment. A
   loop card put there wraps the program instead.
   "+ Add rule" goes.
4. **Loops and "otherwise" are cards.** A loop is a C-shaped bracket round the whole list
   (`ADR-0021`, `ADR-0024` unchanged), its count on the head: "−" and "+" icon buttons
   first, a chip in block 4.21b. "Otherwise" is put on a rule. The text buttons and the
   "otherwise" check box go. Their prototype pictures come with the build; block 4.1z
   revises them after play.
5. **Values are chips.** A number, a mark shape or a way sits on the card as a chip; tapping
   it opens a picker of allowed values; no typing; every card starts with a value, except a
   Compare card's sensor slot, which starts empty and keeps its rule unfinished. A value
   that changes the picture a lot (turn left, turn right) makes separate cards instead.
   A value is stored in the rule, in undo copies and in run events, and goes to telemetry
   as a number or a fixed name.
6. **New and locked cards.** A level may list the cards it allows. The lab's switch
   "Cards: all | this maze's", kept on the device, is owner mode or her mode; it starts at
   all. Cards not allowed are hidden from the drawer; a kept rule that holds one, its
   "otherwise" included, shows "locked" and does not run, and is never deleted; a locked
   loop runs the list once and its code line becomes a comment. "New" badges: hers last until she first places the card, the owner's until
   the owner opens its drawer, kept in two separate lists; on the first launch every
   existing card counts as seen; the progress save moves to a new version keeping honey.
7. **Undo**, up to 20 edits, by a header button and Ctrl+Z.
8. **One card list in the code** (`CardCatalogue`) feeds the drawer and every view. The
   hero libraries stay separate Python files; each new card adds a stored case to their
   check (`ADR-0031`).

**Why.** The owner asked for a comfortable editor before many cards arrive (`ADR-0040`),
and found today's loop line uncomfortable. The play check of 2026-12-19 shows two and a
half rules in Column, because each rule carries a row of text buttons, and a tray that
shows every piece at once. The research (`design/rule-editor.md`) supports one category
at a time, icons over words, big targets, and tap beside drag for children.

**Alternatives weighed.**
- Tabs by family, as Scratch and ScratchJr do (Move, Sense, Memory, Chance, Look,
  Structures): familiar from those tools, but six tabs in a narrow column, and memory
  cards would sit in one tab though some go in the WHEN half and some in the DO half.
- One long scrolling tray with family headings: no tabs to learn, but at 70 cards she
  scrolls past most of them each time.
- Locked cards shown greyed, as a promise of what is coming: a goal to aim for, but a
  drawer full of cards she cannot use, and it gives the ladder away.
- Values typed on a keypad: any number, but reading and typing, and a wrong number is
  easy.
- Keep the button row under every rule: no selecting step, but half the rules fit.

**Forecloses.** Nothing; it is view code and one list of card data.

**Reversible?** Yes.

**Questions for play.** Listed in `design/rule-editor.md`. Revised after the Codex
design-batch review of 2026-12-19 (`_meta/audits/design-batch-review-2026-12-19-c/`). Whether she finds, taps or
drags well is untested (core-rule 11).

**Source.** Block 4.21, taken in backlog mode (`_meta/vector-protocol.md`) while the owner
was away, 2026-12-19: "Go on with the plan ... Record the decisions you're making."
