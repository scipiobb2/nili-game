---
title: The rule editor at scale, how she finds, places and changes many cards
type: design
status: draft (block 4.21, 2026-12-19); taken on recommendation in backlog mode (ADR-0041); every claim about what she finds easy is a hypothesis until play (core-rule 11)
date_added: 2026-12-19
source: the owner's notes of 2026-12-19 (ADR-0040, block 4.21); the editor play check run 2026-12-19 (shots 01, 06, 08c); design/capabilities.md; one research pass the same day, sources cited inline
---

# The rule editor at scale

Today the editor holds 6 cards. The catalogue (`design/capabilities.md`) lists about 70.
This file says how the editor grows to that size, and ends in the UX checklist every
capability block uses (`ADR-0040`, a UX review after each step). The decisions are in
`ADR-0041`; this file is the design they point to.

## What is wrong today

Seen in the editor play check of 2026-12-19, Column layout at 1600x900:

1. **The tray shows every piece at once.** Two rows of three (shot `01-edit-tray`). At 70
   cards it would fill the column.
2. **Each rule costs two rows.** The card, then "otherwise, Up, Down, Delete" under it.
   Only two and a half rules fit (shot `06-repeat-edit`).
3. **Loops are text buttons.** "+ Repeat", "+ Until stuck", then a line with small "-",
   "+" and "Remove". The owner found it uncomfortable (2026-12-19). Every other part of a
   rule is a picture card; loops and "otherwise" are not.
4. **No card takes a value.** `Rule.to_python` writes `hero.name()`. "Repeat ×N" holds its
   number in a line of text, not on a card.
5. **No undo.** A wrong drop is fixed by hand.

## What the research says

One research pass, 2026-12-19. Read means the source itself was read.

- **One category at a time.** ScratchJr shows one instruction category at a time,
  chosen by selectors at the side; labels are icons first, so early readers can learn
  them; blocks are large enough for a mouse or a fingertip (Flannery et al., IDC 2013,
  [paper](https://sites.bc.edu/devtech/wp-content/uploads/sites/181/2018/02/scratchjr_idc_2013.pdf), read).
- **Shape tells where a block fits.** Scratch uses C-shaped blocks for loops, ovals for
  numbers and hexagons for yes/no slots; blocks join only where the program stays valid
  (Resnick et al., CACM 2009,
  [paper](https://web.media.mit.edu/~mres/papers/Scratch-CACM-final.pdf), read).
- **Small numbers.** ScratchJr keeps number values under 25, since children of different
  ages are at home with very different ranges (Flannery et al., read).
- **Category toolboxes.** Blockly offers a flyout with all blocks, or categories that each
  open their own set ([docs](https://docs.blockly.com/guides/configure/web/toolbox), read).
- **Big targets, tap and drag both.** For children under about 9: touch targets of at
  least 2 cm by 2 cm; dragging and clicking small things with a mouse or trackpad are
  hard; offer tap as well as drag ([Nielsen Norman Group](https://www.nngroup.com/articles/children-ux-physical-development/), read).
  Children were faster, made fewer errors and preferred point-and-click to drag-and-drop
  (Inkpen, ACM TOCHI 2001, [record](https://dblp.org/rec/journals/tochi/Inkpen01); the
  abstract only, not the paper).
- **Targets in pixels.** At least 24 by 24 CSS pixels (WCAG 2.2, 2.5.8, level AA); at
  least 44 by 44 (2.5.5, level AAA)
  ([2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html),
  [2.5.5](https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html), read).
- **Colour never alone.** WCAG 1.4.1 (colour is never the only cue) and 1.4.11 (controls
  and their states at 3:1 contrast against what is next to them)
  ([1.4.1](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html),
  [1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html), read).
- **Nielsen's ten heuristics** ([list](https://www.nngroup.com/articles/ten-usability-heuristics/), read)
  frame the checklist below.

Not found: a study of how children set numbers on blocks, and a controlled study showing
that a smaller palette per level helps. Both choices below rest on practice, not evidence.

## The design

### 1. The card box: three drawers, by where the card goes

The tray is replaced by a row of three tabs at the top of the editor. Each opens a drawer
of cards.

| Tab | Icon and shape | Holds | Sections inside, in this order |
|---|---|---|---|
| **When** | Round (sensing) | Every card for a rule's WHEN half | Around me (W1–W4, W10, W11); Facing (W5, W6, W12, W14); Memory (W7–W9, W13); Looking ahead (L1–L8); Joins (S7 not, and, or) |
| **Do** | Arrow (moving) | Every card for a rule's DO half | Move (D1, D2, D4–D8, D14, D16); Marks (D3, D11, D12, K2 as a shape on chalk); Chance (D13); Wait and stop (D9, D10); Items (later) |
| **Repeat & join** | Bracket | Cards that hold or link other cards | Repeat ×N, Repeat until stuck, Otherwise, Last otherwise, Always; later Tricks (S9) |

- **Why by where it goes, not by family.** She already knows a rule's two halves, so the
  tab answers her real question: "what can go here?". A family (memory, chance) is a
  section inside the drawer, with its own icon. Scratch and ScratchJr sort by topic
  instead; our cards have two halves where theirs do not.
- **Only what she can use.** A drawer shows the cards that are unlocked (section 5). A
  section with none is hidden, and so is a tab.
- **Fixed places.** Inside a section, cards keep the catalogue's order, so a card never
  moves when another unlocks. She finds it again by where it was.
- **No search box.** Searching means reading. If one section grows past 12 cards, this
  is revisited.

**Where the drawer opens.**

- **Column:** the drawer opens beside the column, over the right part of the maze, three
  cards wide. The maze stays visible on the left; the rules stay where they are. It stays
  open until she taps its tab again, presses Esc, or presses Done, so she can place
  several cards in a row.
- **Workshop:** the drawer sits beside the rules, where the tray sits today (`ADR-0032`),
  with the tabs at its top. It is always open.

### 2. Placing and changing cards

Both ways stay, and both call the same edits (`ADR-0023`). Tap comes first in every help
text, since dragging is harder for children (research above).

- **Tap:** tap a card in the drawer (it gets a heavy frame, the others fade), then tap
  where it goes: a rule's half, or the dashed slot at the end of the list.
- **Drag:** drag a card onto a rule's half or onto the dashed slot. While she drags, every
  place it may go gets a heavy dashed outline, and a bin appears at the bottom of the
  column. A card dropped anywhere else goes back to the drawer.
- **A new rule:** the dashed slot at the end of the list reads "+ new rule". A card
  dropped there starts a rule; the other half is a dashed outline with "?". A rule with a
  "?" half is skipped by Go and shows "not finished" instead of "yes" or "no". The Code
  view shows it as a comment: `# rule 3: not finished`. This replaces "+ Add rule", which
  adds a walker rule she did not ask for.
- **Choose a rule to change it:** tapping a rule (with no card chosen) selects it. Only
  the selected rule shows a bar of icon buttons: move up, move down, "unjoin" (when it is
  an "otherwise"), and the bin. Words view adds their words under them. Every other rule
  is one card high, so five or more fit in Column.
- **Move a rule:** drag it onto another rule, as today, or use the selected rule's
  arrows.
- **Remove:** drag a rule or a loop's head to the bin, or select it and tap the bin.
- **Undo:** a curved-arrow button in the editor's header, and Ctrl+Z, take back the last
  edit, up to 20 steps. The research's "Bug!" idea (`design/capabilities.md`).

### 3. Repeat and join cards

The loop and "otherwise" become cards from the Repeat & join drawer.

- **A loop is a bracket.** A C-shaped frame: a head with the loop's picture and its value,
  a bar down the left, a foot. Dropping Repeat ×N or Repeat until stuck on the program
  wraps the whole list, as today (`ADR-0021`, `ADR-0024`). Dropping one on the head of the
  other swaps them. Loops round a part of the list wait for S15.
- **The count is a value on the head** (section 4): "×4", changed by tapping it. While a Go
  runs, the head shows "left: 2" or "round 3", as today.
- **Otherwise** is dropped on a rule, not the first. The rule gets its "otherwise" tab,
  joined to the card above (`ADR-0025`). "Unjoin" in the selected rule's bar takes it off.
- **Last otherwise** (S16) and **Always** (S5) come later, and are cards here when they do.
- Removed: "+ Repeat", "+ Until stuck", the "-" "+" "Remove" line, and the "otherwise"
  check box under each rule.

### 4. Cards that take a value

A value sits on the card as a chip: a rounded tab with the value in it. Tapping the chip
opens a small picker next to it. No typing.

| Kind of value | Examples | The chip shows | The picker |
|---|---|---|---|
| A number | Repeat ×N, L1 "within 3 steps", K6, S8 | The number | Big buttons for the numbers allowed, in one grid; at most 20 values; numbers stay under 25 (ScratchJr) |
| A mark shape | K2 chalk shapes | The shape | One button per shape, each a distinct outline; colour only helps |
| A way | W5 or D6 when one card covers ahead, left and right | An arrow | Three or four arrow buttons in their compass places |

- **One card with a chip, or several cards?** When the value changes the picture a lot,
  each value is its own card: turn left and turn right are two cards, since she reads
  them by their arrow. When the value is an amount or a kind, it is a chip: "within 3
  steps" and "within 5 steps" are one card.
- **Every card with a chip starts with a value**, the most common one, so it is never
  unfinished.
- The drawer shows the card with its starting value.

### 5. New cards

- **Hidden until unlocked.** A locked card is not in its drawer, so she never sees a card
  she cannot use. Which cards a maze allows is the level's list (`design/curriculum.md`,
  Blocks allowed).
- **A new card is marked.** When a card unlocks, its tab gets a "new" badge: a star
  outline with the word "new". In the drawer, the card carries the same badge until she
  first places it. Seen cards are kept on the device with progress.
- **The owner's lab shows every card built.** A switch in the maze lab, "Cards: all |
  this maze's", defaults to all. The "new" badges still mark cards added since the last
  build the owner played, so the owner sees what changed.
- **Showing what a card does** (a short demo on its 3x3 picture) waits for the teaching
  ladder (4.1x).

### 6. What each view shows

One list of cards in the code feeds every view, the drawer and the hero libraries, so a
card cannot look different in two places (`design/visual-language.md`, principle 6).

| Card | Pictures | Symbols | Words | Code |
|---|---|---|---|---|
| A plain WHEN or DO card | Its picture, the symbol in the corner | The symbol | Her words (`capabilities.md`, "In her words") | `hero.dead_end()` |
| A card with a chip | The picture with the chip | The symbol with the chip | The words with the value: "dead end within 3 steps" | `hero.dead_end_within(3)` |
| A loop head | The loop picture and "×4" | The loop symbol and "×4" | "Repeat 4 times" | `for _ in range(4):` |
| Otherwise | The tab joined to the card above | The same tab | "otherwise" | `elif` |
| An unfinished half | A dashed outline with "?" | The same | "not finished" | `# rule 3: not finished` |
| The drawer | Pictures | Symbols | Words | Each card's code line |

The Code view keeps showing each card's code side while editing (the owner's play,
2026-12-08). Python must stay valid: the hero library check (`ADR-0031`) runs every
program text the game shows.

## UX checklist

Every capability block closes with these checks on its screens (`ADR-0040`). Each says how
it is checked: **auto** is a scene test, **look** is a shot in the block's play check.
Numbers are game pixels at 1600x900. The heuristic is Nielsen's number (above).

| # | Check | How | Heuristic, source |
|---|---|---|---|
| U1 | Every new card is reached in two taps from edit mode: its tab, then the card | auto | 6 Recognition |
| U2 | The card sits in the drawer and section its role and family name (section 1), and the drawers' order did not change for older cards | auto | 4 Consistency |
| U3 | Every edit the block adds can be made by tap alone; dragging is never the only way | auto | 7 Flexibility; Inkpen 2001; `ADR-0023` |
| U4 | Every target is at least 44 by 44; cards at least 76 high | auto | WCAG 2.5.5; NN/g 2 cm |
| U5 | The screen reads in greyscale: role by shape, state by a word or a mark, never colour alone; controls at 3:1 contrast | look | WCAG 1.4.1, 1.4.11; `visual-language.md` principle 4 |
| U6 | In Column edit mode at least five rules show without scrolling | auto | 8 Minimalist design |
| U7 | Nothing is cut off at the column's right edge in any view | auto (the width test of 2026-12-07) | 8 |
| U8 | The card shows in all four views and the drawer; its code is valid Python that the hero library check runs | auto | 4 Consistency; `ADR-0031` |
| U9 | A value is set without typing; the picker shows only allowed values; the card starts with one | auto | 5 Error prevention; ScratchJr |
| U10 | Undo takes back each edit the block adds | auto | 3 User control |
| U11 | During a Go the card shows "yes", "no", "skipped" or "not finished", with its value | look | 1 Visibility of status |
| U12 | A new card carries the "new" badge until first placed | auto | 1 Visibility |
| U13 | The words are hers (`capabilities.md`, "In her words"); no word she would need explained | look | 2 Match the real world |
| U14 | A wrong program shows on the board (a bump, a card that says "no"), never as an error message | look | 9 Recover from errors; `design/curriculum.md` |
| U15 | The help line names what to do next, tap first | look | 10 Help |
| U16 | The owner played it, or the block says the owner's play is still to come | record | core-rule 11 |

A failed check is fixed in the block, or recorded in the block's play-check record with a
reason and a follow-up block.

## Questions for play

None of these is settled until she plays (core-rule 11):

- Does she find a card from its tab, or open every drawer?
- Does she tap or drag, and does either cause wrong drops?
- Does the "?" half tell her what is missing?
- Does she read the loop bracket as "these cards, again"?

## Build

Two blocks, before the first capability (`_meta/plans/bootstrap.md`):

- **4.21a** The card box, placing and changing cards, the loop and "otherwise" as cards,
  undo, one card list in the code. Sections 1, 2, 3 and 6.
- **4.21b** Values on cards (the Repeat count first), unlocks and "new" badges, the
  lab's cards switch. Sections 4 and 5.
