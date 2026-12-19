---
title: The rule editor at scale, how she finds, places and changes many cards
type: design
status: draft (block 4.21, 2026-12-19), revised after the design-batch review the same day; taken on recommendation in backlog mode (ADR-0041); every claim about what she finds easy is a hypothesis until play (core-rule 11)
date_added: 2026-12-19
source: the owner's notes of 2026-12-19 (ADR-0040, block 4.21); the editor play check run 2026-12-19 (shots 01, 06, 08c); design/capabilities.md; one research pass the same day, sources cited inline; Codex review in _meta/audits/design-batch-review-2026-12-19-c/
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
| **When** | Round (sensing) | Every card that answers yes or no, for a rule's WHEN half | Around me (W1–W4, W10, W11); Facing (W5, W6, W12, W14); Memory (W7–W9, W13); Looking ahead (L1–L5); Compare (S8, holding a number sensor: L6, L8, K4, K11); Joins (S7 not, and, or) |
| **Do** | Arrow (moving) | Every card for a rule's DO half | Move (D1, D2, D4–D8, D14, D16); Marks (D3, D11, D12, K2 as a shape on chalk); Chance (D13); Wait and stop (D9, D10); Items (later) |
| **Repeat & join** | Bracket | Cards that hold or link other cards | Loops (Repeat ×N, Repeat until stuck); Joins (Otherwise, then Last otherwise and Always when built); later Tricks (S9) |

- **Why by where it goes, not by family.** The tab answers the question "what can go
  here?", and a rule has two halves. A family (memory, chance) is a section inside the
  drawer. Scratch and ScratchJr sort by topic instead; their blocks have no two halves.
  Whether she reads the tabs this way is a question for play.
- **Only yes-or-no cards are conditions.** A sensor that answers with a number (L6, L8)
  is not a card of its own in the When drawer: it sits in the slot of a Compare card
  ("echo is less than 3"). A Compare card with an empty slot is an unfinished half
  (section 2). So `if hero.echo():` can never be built. The scout's report (L7) is not a
  number; where it goes is left to the design of helpers (block 4.20).
- **Only what she can use.** A drawer shows the cards the maze allows (section 5). A
  section with none is hidden, and so is a tab.
- **Stable order.** Inside a section, cards keep the catalogue's relative order. A newly
  unlocked card can push later cards along by one place; no card ever jumps ahead of
  another.
- **The drawer scrolls on its own**, apart from the rules, when its cards do not fit.
- **No search box.** Searching means reading. If one section grows past 12 cards, this
  is revisited.

**Where the drawer opens.**

- **Column:** the drawer opens beside the column, over the right part of the maze, three
  cards wide. The maze stays visible on the left; the rules stay where they are. It stays
  open until she taps its tab again, presses Done, or presses Esc when no Go is playing
  (Esc's order of jobs is below).
- **Workshop:** the drawer sits beside the rules, where the tray sits today (`ADR-0032`),
  with the tabs at its top. It is always open.

**Esc does one job at a time, in this order.** While a Go plays or Gos wait, Esc stops
them as today (`ADR-0021`) and leaves the drawer as it is. When nothing plays, Esc closes
an open picker (section 4), else puts back a chosen card, else closes the drawer in
Column. In Workshop the drawer stays open, so there Esc then does nothing.

### 2. Placing and changing cards

Both ways stay, and both call the same edits (`ADR-0023`). Tap comes first in every help
text, since dragging is harder for children (research above).

**Which rules run.** A rule runs when it is switched on, both halves are chosen, and none
of its cards, its "otherwise" included, is locked (section 5). A rule that does not run is
left out of everything a Go does: it is never checked and it never starts or continues an
"otherwise" chain. Rules keep their numbers: rule 3 stays rule 3 when rule 2 is
unfinished. A loop round only rules that do not run has `pass` as its body in code.

**What a card that does not run says.** One word, in this order: "locked", else "not
finished" (when switched on), else "off"; a rule that runs shows the last Go's result
("yes", "no", "skipped", "too late"). A test covers each mix.

**When a Go finds nothing to run.** With every switch off, the note stays as today
(`ADR-0026`): "No rule is switched on. Press 1-9 or Edit rules to switch one on." With
some switched on but none able to run, the note names the first one and why: "Rule 2 is
not finished: fill its ?" or "Rule 2 uses a card this maze does not have."

**Where each card may go.** The whole rule card is the target for a When or Do card,
wherever it lands (`ADR-0023`); the card's role picks the half, and while she drags or
holds it, that half is outlined.

| Card | Its targets | Tap, then |
|---|---|---|
| When or Do | Any rule: replaces that half. The "+ new rule" slot: starts a rule | Tap a rule or the slot |
| Repeat ×N or Repeat until stuck | Any rule, the slot, the loop's head, or the empty program: wraps the whole list. On a loop of the other kind: swaps it | Tap any rule, the slot or the head. With no rules, tap the slot: the loop wraps an empty program |
| Otherwise | Any rule but the first: joins it to the rule above | Tap the rule. Tapping the first rule changes nothing and the note says "The first rule has nothing above it to join." |

A chosen card is put back by tapping it again, by Esc when nothing plays, or by tapping
another card, which is chosen instead.

- **Drag:** while she drags, every place the card may go gets a heavy dashed outline, and
  a bin appears at the bottom of the column. A card dropped anywhere else goes back to
  the drawer.
- **A new rule:** the dashed slot at the end of the list reads "+ new rule". A When or Do
  card put there starts a rule; the other half is a dashed outline with "?". A loop card
  put there wraps the program and starts no rule (the table above). A switched-on
  unfinished rule shows "not finished" on its card at all times. The Code view shows it
  as a comment: `# rule 3: not finished`. This replaces "+ Add rule", which added a
  walker rule she did not ask for.
- **Choose a rule to change it:** tapping a rule (with no card chosen) selects it; tapping
  it again lets it go. Only the selected rule shows a bar of icon buttons: move up, move
  down, "unjoin" (when it is an "otherwise"), and the bin. Words view adds their words
  under them. Every other rule is one card high, so five or more fit in Column.
- **Move a rule:** drag it onto another rule, as today, or use the selected rule's
  arrows.
- **Remove:** drag a rule or a loop's head to the bin, or select it and tap the bin. The
  loop's head carries its own bin button.
- **Undo:** a curved-arrow button beside the tabs, and Ctrl+Z, take back the last edit,
  up to 20 edits (`config/program.tres`). Switching a rule on or off is an edit too.
  The research's "Bug!" idea (`design/capabilities.md`).

### 3. Repeat and join cards

The loop and "otherwise" become cards from the Repeat & join drawer.

- **A loop is a bracket.** A C-shaped frame: a head with the loop's picture and its value,
  a bar down the left, a foot. It always wraps the whole list (`ADR-0021`, `ADR-0024`);
  loops round a part of the list wait for S15. The prototype pictures are drawn in block
  4.21a and get rows in the vocabulary of `design/visual-language.md` first; block 4.1z
  revises them after play.
- **The count.** Repeat ×N starts at 2 and runs from 2 to 20 (`RuleBook`). In block 4.21a
  the head keeps "−" and "+" as icon buttons of at least 44 by 44; block 4.21b turns the
  count into a chip (section 4). While a Go runs, the head shows "left: 2" or "round 3",
  as today.
- **Otherwise** is put on a rule, not the first. The rule gets its "otherwise" tab,
  joined to the card above (`ADR-0025`). "Unjoin" in the selected rule's bar takes it off.
- **Last otherwise** (S16) and **Always** (S5) come later, and are cards here when they do.
- Removed: "+ Repeat", "+ Until stuck", the text "-" "+" "Remove" line, and the
  "otherwise" check box under each rule.

### 4. Cards that take a value

A value sits on the card as a chip: a rounded tab with the value in it. Tapping the chip
opens a small picker next to it. No typing.

| Kind of value | Examples | The chip shows | The picker |
|---|---|---|---|
| A number | Repeat ×N, L1 "within 3 steps", K6, S8 | The number | Big buttons for the numbers allowed, in one grid; at most 20 values; numbers stay under 25 (ScratchJr) |
| A mark shape | K2 chalk shapes | The shape | One button per shape, each a distinct outline; colour only helps |
| A way | W5 or D6 when one card covers ahead, left and right | An arrow | Three or four arrow buttons in their compass places |
| A sensor | The slot of a Compare card | The sensor's picture | The number sensors the maze allows |

- **One card with a chip, or several cards?** When the value changes the picture a lot,
  each value is its own card: turn left and turn right are two cards. When the value is
  an amount or a kind, it is a chip: "within 3 steps" and "within 5 steps" are one card.
- **Every card with a chip starts with a value**, the most common one. The one exception
  is a Compare card's sensor slot, which starts empty: the rule is unfinished until it is
  filled, and a test checks that it cannot run.
- The drawer shows the card with its starting value.
- **A value is part of the program.** It is stored in the rule, kept in undo copies, and
  kept in every run event that names the rule, so the log shows the value the rule had
  when it ran, not the value it has now. Telemetry records it as a number or a name from a
  fixed list, never free text (`design/telemetry.md` gains the field in block 4.21b). A
  test saves and reads back each kind of value.

### 5. New cards and locked cards

- **The maze's list.** A level may name the cards it allows (`LevelData`, block 4.21b);
  a level with no list allows all.
- **Owner mode and her mode.** The maze lab's switch "Cards: all | this maze's" chooses
  the mode, and the game keeps it on the device. "All" is owner mode: every card built is
  allowed and the owner's "new" list is used. "This maze's" is her mode: the maze's list
  applies and her "new" list is used. It starts at "all" while the game is the owner's
  prototype; the owner switches it before handing the game over.
- **Hidden until unlocked.** A card the maze does not allow is not in its drawer.
- **A program keeps its cards when the maze changes.** The rules are kept across mazes
  (`game_root`), so a rule may hold a card the new maze does not allow. That rule is not
  deleted: its locked half shows a padlock outline and the word "locked", and the rule
  does not run (section 2). A locked "otherwise" locks its rule the same way. A locked
  loop card stays on the program but Go runs the list once, with the note "This maze has
  no loops: the rules run once." The Code view shows what runs: the loop's line as a
  comment, `# for _ in range(4):  locked in this maze`, and the rules under it without
  indent. Undo can bring back a locked card; the same applies. Locks are worked out
  before the code is written and before every Go, and the hero library check gets a
  stored case for a locked loop and a locked rule.
- **"New" for her.** When a card is first allowed in her play, its tab gets a "new"
  badge, a star outline with the word, and the card carries the badge in the drawer until
  she first places it. The cards she has placed are kept with her progress on the device.
- **"New" for the owner.** In owner mode, a card gets the badge when the build
  has a card the owner has not seen in an earlier build; it goes when the owner opens its
  drawer. This list is kept apart from hers, so the owner's lab never clears her badges.
- **First launch and old saves.** On the first launch with this feature, every card that
  exists counts as seen and placed, so no badge shows for old cards. The progress save
  moves to a new version that keeps the honey jars of the old one; a reset of progress
  clears both lists.
- **Showing what a card does** (a short demo on its 3x3 picture) waits for the teaching
  ladder (4.1x).

### 6. What each view shows

One list of cards in the game's code (`CardCatalogue`) feeds every view and the drawer, so
a card cannot look different in two places (`design/visual-language.md`, principle 6). The
hero libraries are separate Python files (`ADR-0031`); each new card gets its method there
by hand, and a test checks both against the list.

| Card | Pictures | Symbols | Words | Code |
|---|---|---|---|---|
| A plain WHEN or DO card | Its picture, the symbol in the corner | The symbol | Her words (`capabilities.md`, "In her words") | `hero.dead_end()` |
| A card with a chip | The picture with the chip | The symbol with the chip | The words with the value: "dead end within 3 steps" | `hero.dead_end_within(3)` |
| A loop head | The loop picture and "×4" | The loop symbol and "×4" | "Repeat 4 times" | `for _ in range(4):` |
| Otherwise | The tab joined to the card above | The same tab | "otherwise" | `elif` |
| An unfinished half | A dashed outline with "?" | The same | "not finished" | `# rule 3: not finished` |
| A locked half or "otherwise" | A padlock outline over the card's picture | The same | "locked" | `# rule 3: locked in this maze` |
| A locked loop | The bracket with a padlock on its head | The same | "locked" | `# for _ in range(4):  locked in this maze`, the rules unindented |
| The drawer | Pictures | Symbols | Words | Each card's code line |

The Code view keeps showing each card's code side while editing (the owner's play,
2026-12-08). Python must stay valid. The hero library check (`ADR-0031`) runs a fixed set
of stored cases, not every program; so each new card adds a case to it that uses the
card, with each end of its value's range, and the set keeps a case with an unfinished
rule.

## UX checklist

Every capability block closes with these checks on its screens (`ADR-0040`). Each says how
it is checked: **auto** is a scene test, **look** is a shot in the block's play check.
Numbers are game pixels at 1600x900. The heuristic is Nielsen's number (above). These
checks prove what the screen shows and does; whether she understands it is for play
(questions below, core-rule 11).

| # | Check | How | Heuristic, source |
|---|---|---|---|
| U1 | Every new card is reached by its tab, then the card, scrolling the drawer if needed | auto | 6 Recognition |
| U2 | The card sits in the drawer and section of its role and family (section 1), and older cards kept their relative order | auto | 4 Consistency |
| U3 | Every edit the block adds can be made by tap alone; dragging is never the only way | auto | 7 Flexibility; Inkpen 2001; `ADR-0023` |
| U4 | Every target is at least 44 by 44; cards at least 76 high | auto | WCAG 2.5.5; NN/g 2 cm |
| U5 | The screen reads in greyscale: role by shape, state by a word or a mark, never colour alone; controls at 3:1 contrast | look | WCAG 1.4.1, 1.4.11; `visual-language.md` principle 4 |
| U6 | In Column edit mode at least five rules show without scrolling | auto | 8 Minimalist design |
| U7 | Nothing is cut off at the column's right edge in any view | auto (the width test of 2026-12-07) | 8 |
| U8 | The card shows in all four views and the drawer; the hero library check has a case that uses it, at each end of its value's range | auto | 4 Consistency; `ADR-0031` |
| U9 | A value is set without typing; the picker shows only allowed values; the card starts with one, except a Compare card's sensor slot, which starts empty and keeps the rule from running | auto | 5 Error prevention; ScratchJr |
| U10 | Undo takes back each edit the block adds | auto | 3 User control |
| U11 | During a Go, a rule's card shows "yes", "no", "skipped" or "too late"; an unfinished or locked rule shows "not finished" or "locked" and is never checked; a switched-off rule shows "off"; a loop head shows "left: N" or "round N" | look | 1 Visibility of status |
| U12 | A new card carries the "new" badge until first placed (hers) or seen (the owner's) | auto | 1 Visibility |
| U13 | The words on screen are the Word column of the vocabulary in `design/visual-language.md`, the authority for display words; `capabilities.md`'s "In her words" says what a card means | auto | 2 Match the real world |
| U14 | A wrong program shows on the board (a bump, a card that says "no"), never as an error message | look | 9 Recover from errors; `design/curriculum.md` |
| U15 | The help line names what to do next, tap first | look | 10 Help |
| U16 | Esc stops a playing Go before it closes anything | auto | 3 User control; `ADR-0021` |
| U17 | The owner played it, or the block says the owner's play is still to come | record | core-rule 11 |

A failed check is fixed in the block, or recorded in the block's play-check record with a
reason and a follow-up block.

## Questions for play

None of these is settled until she plays (core-rule 11):

- Does she read the tabs as "what can go here", and find a card from its tab, or open
  every drawer?
- Does she find a card again where it was?
- Does she tap or drag, and does either cause wrong drops?
- Does the "?" half tell her what is missing? Does "locked" make sense to her?
- Does she read the loop bracket as "these cards, again"?
- Does she understand each card's words without help?

## Build

Two blocks, before the first capability (`_meta/plans/bootstrap.md`):

- **4.21a** The card box, which rules run, placing and changing cards, the loop and
  "otherwise" as cards with their prototype pictures, Esc's order, undo, one card list in
  the code. Sections 1, 2, 3 and 6; the Repeat count keeps "−" and "+".
- **4.21b** Values on cards (the Repeat count first), the maze's list of cards, locked
  cards, the two "new" lists and the save version. Sections 4 and 5.
