---
title: The rule editor at scale, how she finds, places and changes many cards
type: design
status: draft (block 4.21, 2026-12-19), revised after the design-batch review the same day; taken on recommendation in backlog mode (ADR-0041); the editor screen and repeat blocks added by block 4.21d (ADR-0043, ADR-0044), which supersede the parts marked so; every claim about what she finds easy is a hypothesis until play (core-rule 11)
date_added: 2026-12-19
source: the owner's notes of 2026-12-19 (ADR-0040, block 4.21); the editor play check run 2026-12-19 (shots 01, 06, 08c); design/capabilities.md; one research pass the same day, sources cited inline; Codex review in _meta/audits/design-batch-review-2026-12-19-c/
---

# The rule editor at scale

> **Partly superseded, 2026-12-19 (block 4.21d, `ADR-0043`, `ADR-0044`).** Editing moves to
> its own screen, and the program becomes a list of repeat blocks. The live design for
> where cards are chosen, how a selection works, loops and "otherwise" is
> [The editor screen](#the-editor-screen-block-421d) below. Sections 1 to 3 keep what
> still holds (the card families, which rules run, "not finished", undo, drag); each part
> they no longer own is marked. Sections 4 to 6 and the UX checklist stay, amended where
> marked.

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

**Where the drawer opens.** *(Superseded by the editor screen: the choices sit on its right
side, and only for the selected half. The tabs, sections and stable order below still
give the order of cards there.)*

- **Column:** the drawer opens beside the column, over the right part of the maze, three
  cards wide. The maze stays visible on the left; the rules stay where they are. It stays
  open until she taps its tab again, presses Done, or presses Esc when no Go is playing
  (Esc's order of jobs is below).
- **Workshop:** the drawer sits beside the rules, where the tray sits today (`ADR-0032`),
  with the tabs at its top. It is always open.

**Esc does one job at a time, in this order.** *(On the editor screen, its own order
applies: The editor screen, Esc.)* While a Go plays or Gos wait, Esc stops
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
- *(Superseded: the editor screen's selection replaces the table's loop and Otherwise rows
  and this bar.)* **Choose a rule to change it:** tapping a rule (with no card chosen) selects it; tapping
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

*(Superseded by the editor screen: a loop is how a block runs, set on the block's head, and
"otherwise" is set on a selected rule. The Repeat & join drawer goes. The loop pictures
stay as the pictures on a block's head.)*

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

## The editor screen (block 4.21d)

Decided in `ADR-0043` (the owner) and detailed in `ADR-0044` (two forks answered by the
owner, the rest taken on recommendation). Every claim about what she finds easy is a
hypothesis until play (core-rule 11).

### What it teaches

- **The concept:** a program has parts that run one after another, and each part says how
  often it runs: once, a number of times, or until nothing changes. In Python, statements
  in sequence, each a plain block, a `for` or a `while`.
- **What it assumes:** rules as `if`s run top to bottom (`design/curriculum.md`, first
  rung), and one loop round the whole list (Repeat ×N, then "until stuck").
- **How she meets it:** a maze where one loop of all her rules fails because two jobs get
  in each other's way, and two blocks in a row solve it (`design/curriculum.md`, Blocks one
  after another).

### The screen

"Edit rules" opens it; "Done" goes back to the maze. The maze itself is not shown (`ADR-0043`);
the Test tab shows a copy of it (`ADR-0045`). While the screen is open the maze waits: its
arrows, R, the lab's keys and Space do nothing there. At 1600x900:

| Part | Where | What it holds |
|---|---|---|
| Top bar | Full width, 64 high | "Done"; the program's name, a button: a tap turns it into a field to type the name (Saved programs, below); "Save"; undo; "Programs"; "Test" |
| The program | Left, about 55% of the width, scrolling on its own | The blocks, top to bottom, then the "+ new block" slot |
| The choices | Right, the rest, scrolling on its own | What fits the selection (below); with nothing selected, the tabs "Code" (the help line and the program as code) and "Test", showing the one last chosen (`ADR-0045`) |

The view row (Pictures, Symbols, Words) applies to the cards on both sides. Code is not a
view here: the code shows on the right when nothing is selected, and in each card's
explanation.

**A block** is a frame round its rules: a head, then its rules, one card high each, then a
dashed "+ new rule" slot inside the frame. The head says, in words with its picture:
"once", "repeat 4 times" or "repeat until stuck". During a Go the running block's head shows
"left: 2" or "round 3"; a block that has run shows "done".

**A rule** is one row: its number, the on/off toggle, the When half, the Do half. A rule
joined by "otherwise" shows the joined tab to the rule above, as today. Rules are numbered
from 1 down the whole program, across blocks, so keys 1 to 9 and the run events keep one
number per rule.

**The on/off toggle** reads "on" or "off". "On" is a filled pill, "off" an outline, so the
two differ in greyscale and never by colour alone (`ADR-0043` point 4: tick boxes were read
as a selection).

### One selection at a time

At most one thing is selected, and often none: a rule's When half, a rule's Do half, a whole
rule, a block's head, or a "+ new rule" slot. It gets a heavy frame, 4 pixels, with a corner tab;
nothing else on the screen has that frame. What she taps selects:

| Tap | Selects | The right side shows |
|---|---|---|
| A rule's When half | That half | The When cards, by section |
| A rule's Do half | That half | The Do cards, by section |
| A rule's number | The whole rule | The rule's settings (below) |
| A block's head | The block | How it runs (below) |
| A "+ new rule" slot | The slot | The When cards: a rule starts with its When |
| "+ new block" | Nothing: it adds an empty block that runs once at the end, and selects its head | How it runs |
| "Programs" | Nothing: it lets go of the selection | The saved programs, with "Back" at the top, until "Back", Esc or a tap on the program side closes them |

**Letting go:** tap the selected thing again, tap empty space on the program side, or press
Esc. A tap on another thing selects it instead. With nothing selected, the right side shows
the tab last chosen, Code or Test (The Test tab, below). While a test Go plays, taps on the
program side select nothing.

**Only what fits.** A half shows only the cards that can go in it; the other kinds are not on
screen. The sections are the drawers' sections (section 1), in their order, each under its
name and a one-line sentence that says what its cards are about ("Memory: cards about where
the hero has been"). A section with no allowed card is hidden.

### Tap shows, tap again puts (the owner, `ADR-0044`)

- **The first tap on a card shows it.** An explanation box opens at the top of the choices:
  the card's picture, large; its words; one sentence of what it does; its code line, small;
  and a "Put it in" button at least 44 high. The card gets a "looking" outline, dashed, so it
  differs from the selection frame.
- **The second tap puts it in:** on the same card, or on "Put it in". Tapping another card
  shows that one instead. Esc closes the box first (Esc, below).
- **After a card goes in:** if the rule's other half is empty, that half is selected next, so
  a new rule is When, then Do. Otherwise the selection is let go.
- **Into the "+ new rule" slot:** the card starts a rule at the end of that block, switched
  on, its Do half empty ("?") and selected next. A tap on the slot alone makes no rule, so a
  stray tap leaves nothing behind.
- **Dragging still works and skips the box** (`ADR-0023`): the whole rule is the target,
  wherever the card lands on it, and the card's role picks the half, which is outlined while
  she drags over the rule. Dropped on a "+ new rule" slot, a When card or a Do card starts a
  rule there, its other half "?" and selected next. A tap on the slot shows the When cards
  first, since a rule reads When, then Do.
- **The sentences** come from `design/capabilities.md` ("In her words") and are kept in the
  card list in code (`CardCatalogue`), one per card, with one per section, per way a block
  runs, for on/off and for "otherwise". A test checks that every card has one.

### A rule's settings

With a whole rule selected, the right side shows, each in words with a sentence:

- **On or off**, the same toggle as on the rule.
- **Otherwise:** "joined to the rule above" or "not joined". The first rule of a block cannot
  be joined; it says "The first rule of a block has nothing above it to join." A rule that
  becomes first in its block by a move keeps its switch, but nothing joins until a rule that
  runs is above it again in the same block (as today, `ADR-0025`).
- **Move:** up and down arrows. They cross block edges: moving the first rule of block 2 up
  puts it at the end of block 1. "Move to block" lists the blocks by number and how each
  runs.
- **Remove:** the bin.

### A block's settings

With a block's head selected, the right side shows:

- **How it runs:** three large buttons, each a picture and words: "Once", "Repeat N times",
  "Repeat until stuck", each with its sentence. The chosen one is filled and marked "chosen".
- **The count**, only for "Repeat N times": the number grid of section 4, 2 to 20, starting
  at 2.
- **Move** the block up or down, with its rules.
- **Remove:** the bin takes the block and its rules. The note says "Block 2 and its 3 rules
  are gone. Undo brings them back." The last block cannot be removed: its bin empties it
  instead, and it runs once.

Moving a rule out leaves an empty block where it was; an empty block stays until removed.

### How Go runs the blocks

- **One Go runs the blocks in order, top to bottom.** "Once" runs its rules one pass;
  "Repeat N times", N passes; "Repeat until stuck", passes until one changes nothing (a move,
  a chalk mark or a turn, `ADR-0042`), at most the round limit (`config/program.tres`, 500),
  counted per block.
- **At the round limit the block ends and the next block runs,** as a `while` loop ends in
  Python when `hero.stuck()` says yes at the limit. The note of `ADR-0024` shows; when the Go
  ends, the waiting Gos are dropped and a held Space stops, as today. Ending the whole Go
  instead would need hidden state in the hero library that her code does not show
  (`ADR-0044`). A stored case has a block that hits the limit and a next block that moves.
- **`hero.stuck()` belongs to its block:** false before the block's first pass, then whether
  the last pass of this block changed nothing. A block that runs after another starts
  fresh.
- **Reaching the goal ends the Go;** later blocks do not run.
- **Esc** stops the Go after the pass playing now; later blocks do not run. The queue of Gos
  stays a control (`ADR-0021`): each waiting Go runs the whole program, and a Go that changed
  nothing drops the waiting ones.
- **A block whose rules cannot run** still counts: "once" does nothing, an "until stuck" block
  is stuck after its first pass, a ×N block runs N empty passes. Each pass plays back as a
  step of its own and Esc can stop between them, as today (`ADR-0021`).
- **Each block's start is an event** (`block_started`: its number from 1, how it runs, its
  count), before its first `pass_started`, in a program of two or more blocks; a program of
  one block keeps today's events. Passes count from 1 inside their block.
- **"Otherwise" chains stay inside a block** (`ADR-0043` point 5): a rule joins only a rule
  that runs above it in the same block.

### What the code shows

A program of one block reads exactly as today, so her first rungs do not change and the
stored cases keep their text. With two or more blocks, each block opens with a comment, and
only loops indent:

```python
# Go runs these blocks in order, top to bottom.
# block 1: repeat until stuck
while not hero.stuck():
    if hero.wall_left():
        hero.turn_right()
# block 2: repeat until stuck
while not hero.stuck():
    if hero.wall_right():
        hero.step()
```

An empty block is `# block 2: empty` when it runs once, and `pass` inside its loop line
otherwise. Both hero libraries let `hero.stuck()` start counting again once it has said yes,
so a second `while` loop starts fresh, as in the game. The stored cases gain the program
above on its maze (`design/curriculum.md`, Blocks one after another), the same two rules in
one block, a block after the goal, an empty block, and a block at the round limit.

### Where she meets blocks

A program of a single block that runs once, on a maze whose card list has no loop card,
shows that block without a head and no "+ new block": it looks like a plain list of rules
(her first rung). In every other case the blocks keep their heads and their edges, so a
kept program never changes which rules chain (`ADR-0025`). The head offers only the ways to
run that the maze allows, and "+ new block" shows when it allows any loop card. Locks apply
per block: a block whose loop card the maze does not allow runs once, with section 5's
note and comment on that block. In owner mode (section 5) every maze allows them all.

### Saved programs (the owner, `ADR-0044`)

- **The current program** is kept as today, saved on every change
  (`user://programs/current.json`), with the id of the saved program it came from, or none.
  Its name is always read from that saved file, so a rename shows at once. If that file is
  gone, the current program is "not saved" and keeps no id. Undo brings back the id with the
  program, so undoing a load puts back where the program came from.
- **Name and save from the top bar** (the owner, 2026-12-20). Beside "Done", the name reads
  "Fox", "Fox · changed" or "not saved". A tap on it opens a field holding the name, or
  "Program N" for an unsaved program; Enter or "Save" keeps it: a saved program is renamed,
  an unsaved one is saved under that name. "Save" beside it saves a saved program's changes
  at once, asks an unsaved one for its name first, and reads "Saved", greyed, when there is
  nothing to save. A refused name keeps the field open with the reason under the top bar;
  Esc cancels. "Programs" stays for loading, renaming and removing the others.
- **"Programs"** shows the saved programs, sorted by name, each with "Load", "Rename" and the
  bin. At the top: "Save as new", and "Save" when the current program came from a saved one
  and has changed. "Save" writes to the file of that id, never to one found by name.
- **"Save as new"** opens a name field filled with "Program N", the first number not in use.
  She can keep it or type over it. A name is 1 to 30 characters after trimming spaces; a
  name already used is refused with "There is already a program called Fox." Rename follows
  the same rules.
- **"Load"** replaces the current program, and undo brings the old one back. Loading never
  changes a saved file.
- **The bin** moves the file to `user://programs/removed/`, where the owner can get it back
  by hand; the list says "Removed. It is kept in the removed folder."
- **Files:** `user://programs/saved/<id>.json`, one per program, the id random. Names are free
  text, so they stay on the device: telemetry and run logs never record them (`ADR-0003`).
- **Version 2** of the file: `version`, `name` (may be empty), `saved_id` (the saved
  program's id, in its own file and in the current file it came from; else empty), and
  `blocks`, each with `runs`
  (`once`, `times` or `until_stuck`), `count` (2 to 20 for `times`, else 0) and `rules` (as in
  version 1). Version 1 reads as one block. Every rule the file had stays where it was. Only
  version 2 is written. A test pins the fields, as today.

### Esc on the editor screen

One job per press, in this order: stop a test Go that plays (block 4.21f); cancel a name
being typed in the top bar or the saved programs, which keeps the old name; close the explanation box; close the saved programs;
let go of the selection; else nothing. Esc never leaves the screen: "Done" does. A test
checks each state.

### Undo

Every program edit is undoable, as today, up to 20: a card in or out, on/off, otherwise,
moves, a block added, removed, moved or changed, and a load. Saving, renaming and removing a
saved program are not program edits and are not undone.

### Telemetry

`rules_changed` gains a `blocks` field and is sent on every change to what runs, block
edits, a load and an undo included. The fields are defined in `design/telemetry.md`, the one
home for them. `block_started` is a run event, kept in the run logs and not sent.

### The Test tab (block 4.21f, `ADR-0045`)

*(Replaces the first design of the test maze, 2026-12-19: a small plain maze of its own.)*

- **Where.** With nothing selected, the right side has two tabs, "Code" and "Test". A "Test"
  button in the top bar lets go of the selection and opens the tab. The right side remembers
  the tab: after an edit lets go of the selection, it comes back to the tab last shown, so
  she can edit on the left and test on the right in turn.
- **Which maze.** The maze she came from, the same level, seed, size and difficulty, drawn to
  fit the tab, from the top, in the maze's own look. "New maze" builds a fresh random maze of
  the same size and difficulty for the test only, from a seed of its own; it is greyed where
  the maze lab's "New maze" is (a hand-made level, or one that fixes its seed). "Restart"
  puts the test hero back on the start.
- **A play of its own.** The test has its own hero, chalk, crumbs and dice, a fresh attempt
  from the maze's start with the maze's seed, wherever the real hero stands. It lasts while
  the screen is open, across edits and tab changes; "Restart" resets all of it; "Done"
  drops it. The maze's attempt, hero, chalk and dice are left as they were, and "Done" goes
  back to them unchanged.
- **Speed.** "Slower -", the speed in words and "+ Faster" under the buttons; the - and +
  keys too. It is the game's one speed: the maze plays at the speed last set in the test, and
  a test Go takes a new speed at its next step (the owner, 2026-12-20).
- **Go.** "Go" runs the current program once, as Go does on the maze: block by block, pass
  by pass, at the game's speed. The cards on the left show the pointer and yes, no, skipped
  or too late; the block heads count their passes. One Go at a time: the test keeps no queue
  of Gos (`ADR-0021`'s queue is a control of the maze). While it plays, editing, undo,
  "Done", "Programs", "Test", the tabs and "New maze" wait; Esc stops it after the pass
  playing now. A Go that changed nothing says "Nothing changed."
- **The exit.** The note says "The test hero reached the exit." No honey, no bear, no map.
- **Step and Stop** (the owner, 2026-12-20). "Step" runs one round, one pass of the running
  block, and pauses with "Paused after this round. Step for the next, Go to play on, Stop
  to end."; the cards keep their yes and no. "Go" plays on to the end. "Stop" ends a paused
  Go at once and a playing one after the round playing now, as Esc does. A paused Go is
  still a Go: editing waits until it ends.
- **Records.** A test run is no telemetry event (`design/telemetry.md`, Test runs). It has a
  run log of its own (block 4.29), in `runs/editor_test/` beside the maze's, never sent,
  started by the run's first Go or Step: its header
  says `"context": "editor_test"` and names the maze it ran on (level, seed, size,
  difficulty, settings version), so it can be replayed. The tab shows "Test run: <id>" and
  "Copy"; Restart and New maze start a new run. (Changed 2026-12-20 at the owner's request:
  the first version kept no log.) Edits made on the screen are recorded as edits are.
- **Later.** Mazes made for one card or block (a corridor of turns for the facing cards)
  come with the teaching ladder (4.1x) and programs at scale (4.30), as another choice here.

### The program beside the maze (`ADR-0045`)

- **One layout.** The column beside the maze; the Workshop layout and its switch go.
- **The program's name.** A row under the panel's header reads "Program: Fox", "Program: Fox
  · changed" or "Program: not saved", the same words as the editor's top bar, kept in step
  after every edit, save, rename, load and switch.
- **Switch.** A "Switch" button on that row lists the saved programs by name; choosing one
  loads it as "Load" does on the editor screen, through its undo, with nothing asked. The
  note says "Switched. To go back, open Edit rules and press undo." Undo lives in memory: it
  covers this session's last 20 edits, and a switch's unsaved program is gone once the game
  closes. Keys 1 to 9 and the switches beside the rules go through the same undo. Esc closes
  the list. With no saved programs the button is greyed, and reads "Switch (none saved)".
- **A long name.** The name is shortened with "…"; "changed" stands apart and always shows.
- **Editing stays on the editor screen.** The panel shows the program, switches rules on and
  off (keys 1 to 9 too), switches programs, and runs Go.

## UX checklist

Every capability block closes with these checks on its screens (`ADR-0040`). Each says how
it is checked: **auto** is a scene test, **look** is a shot in the block's play check.
Numbers are game pixels at 1600x900. The heuristic is Nielsen's number (above). These
checks prove what the screen shows and does; whether she understands it is for play
(questions below, core-rule 11).

| # | Check | How | Heuristic, source |
|---|---|---|---|
| U1 | Every new card is reached by selecting a half of its role, then the card, scrolling the choices if needed (superseded 2026-12-19: by its tab) | auto | 6 Recognition |
| U2 | The card sits in the section of its role and family (section 1) among the choices, and older cards kept their relative order | auto | 4 Consistency |
| U3 | Every edit the block adds can be made by tap alone; dragging is never the only way | auto | 7 Flexibility; Inkpen 2001; `ADR-0023` |
| U4 | Every target is at least 44 by 44; cards at least 76 high | auto | WCAG 2.5.5; NN/g 2 cm |
| U5 | The screen reads in greyscale: role by shape, state by a word or a mark, never colour alone; controls at 3:1 contrast | look | WCAG 1.4.1, 1.4.11; `visual-language.md` principle 4 |
| U6 | On the editor screen, a program of two blocks with seven rules, none joined, shows both heads, all seven rules and block 1's "+ new rule" slot without scrolling; with five of them joined, at least six rules show (superseded 2026-12-19: five rules in Column edit mode) | auto | 8 Minimalist design |
| U7 | Nothing is cut off at the column's right edge in any view | auto (the width test of 2026-12-07) | 8 |
| U8 | The card shows in the four play views (Pictures, Symbols, Words, Code), among the choices and in its explanation, with its sentence; the hero library check has a case that uses it, at each end of its value's range | auto | 4 Consistency; `ADR-0031` |
| U9 | A value is set without typing; the picker shows only allowed values; the card starts with one, except a Compare card's sensor slot, which starts empty and keeps the rule from running | auto | 5 Error prevention; ScratchJr |
| U10 | Undo takes back each edit the block adds | auto | 3 User control |
| U11 | During a Go, a rule's card shows "yes", "no", "skipped" or "too late"; an unfinished or locked rule shows "not finished" or "locked" and is never checked; a switched-off rule shows "off"; a loop head shows "left: N" or "round N" | look | 1 Visibility of status |
| U12 | A new card carries the "new" badge until first placed (hers) or, for the owner's, until a half of its role is selected and its card shows among the choices | auto | 1 Visibility |
| U13 | The words on screen are the Word column of the vocabulary in `design/visual-language.md`, the authority for display words; `capabilities.md`'s "In her words" says what a card means | auto | 2 Match the real world |
| U14 | A wrong program shows on the board (a bump, a card that says "no"), never as an error message | look | 9 Recover from errors; `design/curriculum.md` |
| U15 | The help line names what to do next, tap first | look | 10 Help |
| U16 | Esc stops a playing Go before it closes anything | auto | 3 User control; `ADR-0021` |
| U17 | The owner played it, or the block says the owner's play is still to come | record | core-rule 11 |
| U18 | A selected half shows only the cards that fit it, by section, each section with its sentence | auto | 8 Minimalist design; `ADR-0043` |
| U19 | At most one thing is selected, with the heavy frame; tapping it again, tapping empty space and Esc each let it go | auto | 3 User control; `ADR-0043` |
| U20 | A tap on a card shows its explanation and places nothing; a second tap or "Put it in" places it; dragging places at once | auto | 5 Error prevention; `ADR-0044` |
| U21 | On and off read as words, and differ in greyscale | auto and look | 2 Match the real world; `ADR-0043` |
| U22 | Each block's head says in words how it runs; every block edit is undone by undo | auto | 1 Visibility; 3 User control |
| U23 | A saved program loads back the same, by name; a version-1 file reads as one block | auto | 3 User control |
| U24 | The Test tab runs the program on its own copy of the maze: the maze's hero, chalk and attempt are unchanged after it | auto | 3 User control; `ADR-0045` |
| U25 | The panel names the program as the editor does, and "Switch" loads a saved program that undo can take back | auto | 1 Visibility; 3 User control; `ADR-0045` |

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
- On the editor screen (block 4.21d): does she know what she has selected, and let it go
  when she means to? Does she read the explanation, or tap twice without looking? Does the
  second tap annoy her, or the owner?
- Does she read blocks as "first this, then that"? Does she choose how a block runs before
  or after filling it?
- Does she save and load programs, and find hers again by name?

## Build

Two blocks, before the first capability (`_meta/plans/bootstrap.md`):

- **4.21a** The card box, which rules run, placing and changing cards, the loop and
  "otherwise" as cards with their prototype pictures, Esc's order, undo, one card list in
  the code. Sections 1, 2, 3 and 6; the Repeat count keeps "−" and "+".
- **4.21b** Values on cards (the Repeat count first), the maze's list of cards, locked
  cards, the two "new" lists and the save version. Sections 4 and 5.

After the owner's play, two more (block 4.21d):

- **4.21e** The editor screen and repeat blocks: the screen, selection, explanations,
  on/off in words, blocks in the core, the code, both hero libraries, the stored cases,
  `ProgramStore` version 2 and saved programs, telemetry's `blocks`. Checks U1 to U23.
- **4.21f** The test maze on the editor screen.
