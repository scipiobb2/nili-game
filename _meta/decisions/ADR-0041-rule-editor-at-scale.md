---
title: ADR-0041 The rule editor at scale: drawers by where a card goes, loops as cards, values as chips, new cards marked
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-19
---

# ADR-0041: The rule editor at scale

**Decision.** For block 4.21. The design is `design/rule-editor.md`; this record holds the
forks and what was weighed.

1. **The card box.** Three tabs, by where a card goes: When, Do, Repeat & join. Each opens
   a drawer of only the unlocked cards, in sections by family (around me, memory, looking
   ahead, chance and so on), in the catalogue's fixed order. No search box.
2. **Where the drawer opens.** In Column, beside the column over the right of the maze, open
   until closed (its tab, Esc or Done). In Workshop, beside the rules, always open.
3. **Changing rules.** A rule is one card high. Tapping a rule selects it; only the
   selected rule shows icon buttons (up, down, unjoin, bin). A bin appears while
   dragging. A card dropped on the "+ new rule" slot starts a rule whose other half is a
   dashed "?"; Go skips it and shows "not finished"; the Code view shows a comment.
   "+ Add rule" goes.
4. **Loops and "otherwise" are cards.** A loop is a C-shaped bracket round the whole list
   (`ADR-0021`, `ADR-0024` unchanged), its count a value on the head. "Otherwise" is
   dropped on a rule. The text buttons and the "otherwise" check box go.
5. **Values are chips.** A number, a mark shape or a way sits on the card as a chip; tapping
   it opens a picker of allowed values; no typing; every card starts with a value. A value
   that changes the picture a lot (turn left, turn right) makes separate cards instead.
6. **New cards.** Locked cards are hidden. A new card is marked "new" on its tab and in the
   drawer until first placed. The maze lab shows every built card, with a switch "Cards:
   all | this maze's".
7. **Undo**, up to 20 edits, by a header button and Ctrl+Z.
8. **One card list in the code** feeds the drawer, every view and the Python text.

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

**Questions for play.** Listed in `design/rule-editor.md`. Whether she finds, taps or
drags well is untested (core-rule 11).

**Source.** Block 4.21, taken in backlog mode (`_meta/vector-protocol.md`) while the owner
was away, 2026-12-19: "Go on with the plan ... Record the decisions you're making."
