---
title: Visual language, how the game shows programs without reading
type: design
status: draft
date_added: 2026-12-03
---

# Visual language

How the game shows moves, rules, memory and programs as pictures a young player can
assemble, before any final art exists. Started from the owner's request of 2026-12-03:
reading is boring and not fun for children, so the game needs a visual language of icons
and assembly. Draft: every choice here is a proposal until the owner decides or a playtest
settles it (core-rule 11).

## Principles

1. **Pictures first, words second, code third.** Every concept has an icon. Words are an
   optional label under it. Simulated Python is a third view of the same program
   (`ADR-0001`), for older players or when she is curious.
2. **A rule is a card you assemble.** Two halves that snap together: a WHEN half (what the
   hero senses) and a DO half (what it does). A program is a stack of cards, read top to
   bottom, like Lego bricks.
3. **Show the situation, not a word for it.** A condition is drawn as a tiny map of the
   hero and the tiles round it: "one way on" is the hero with walls on two sides, the way back dashed and one
   onward arrow. She matches pictures to what she sees in the maze; no reading needed.
4. **Shape carries meaning; colour only helps.** Sensing, moving and memory each have a
   shape family (for example round, arrow, square). Colour repeats it but never carries it
   alone (`design/requirements.md`, Accessible). The check: every screen still reads in
   greyscale.
5. **Cause and effect light up.** When a rule fires, its card bounces and the hero shows a
   thought bubble with the card's picture. The log is a strip of icons, not lines of text.
6. **The same few pictures everywhere.** The arrow in the log is the arrow on the card is
   the arrow on the key hint. One concept, one icon, used in every place.
7. **Memory you can see.** Chalk is a mark on the floor; later the thread is a line she
   can follow; a backpack has visible slots (an array) where items sit.

## The method

How a new mechanic gets its pictures, so the language stays one language:

1. **Vocabulary first.** Before a mechanic is built, it gets a row in the vocabulary table
   below: concept, icon idea, shape family, word, Simulated Python.
2. **Programmer art from a fixed grammar.** Until real art arrives, icons are drawn in code
   from simple shapes (circles, arrows, squares, lines), one line width, so they look like
   one set. Real art later replaces the drawing, not the meaning.
3. **Ask the player.** A five-minute check before building: show her the icon alone and ask
   what she thinks it means. If she guesses wrong twice, the icon changes, not her.
4. **Three views, one program.** Pictures (cards), pictures with words, and code view, all
   editing the same stored rules, so switching never loses work.

## Vocabulary (first draft)

The Word column is the authority for the words the game shows (`ADR-0041`); the game's
card list (`CardCatalogue`) must match it, and a test checks that. Corrected 2026-12-19
to the words the game has shown since block 4.1f ("one way on", "take it", and so on); the
first draft's shorter words were never built.

| Concept | Icon idea | Shape family | Word | Simulated Python |
|---|---|---|---|---|
| Move up, down, left, right | A bold arrow | Arrow (moving) | "up" | `move_up()` |
| Bump | The hero with a star burst against a wall | Arrow with a stop bar | "bonk" | (a blocked move) |
| One way on | Hero, two side walls, the way back dashed, one onward arrow | Round (sensing): a 3x3 tile picture | "one way on" | `only_one_way_on()` |
| Dead end | Hero, walls on all sides but behind | Round: a 3x3 picture | "dead end" | `dead_end()` |
| Leads nowhere | Hero on a tile whose exits are walls or chalk | Round: a 3x3 picture with chalk | "leads nowhere" | `leads_nowhere()` |
| Take that way | An arrow following the one open way | Arrow | "take it" | `take_that_way()` |
| Turn back | A U-turn arrow | Arrow | "turn back" | `turn_back()` |
| Chalk here | A chalk stick drawing an X | Square (memory) | "chalk it" | `chalk_here()` |
| A crossroads (block 4.22) | Hero with the way back dashed and three arrows out: up, left, right; symbol a fork | Round: a 3x3 picture | "crossroads" | `at_crossroads()` |
| The exit next to me (block 4.24) | Hero with the way back dashed, open tiles round it and a flag on the right; symbol a flag in a circle | Round: a 3x3 picture | "exit next to me" | `exit_next_to_me()` |
| Step to the exit (block 4.24) | An arrow onto a flag | Arrow (moving) | "step to the exit" | `step_to_exit()` |
| The hero's facing (block 4.25) | A dark nose on the hero's rim, pointing the way it faces; in card pictures the hero faces up | Round, with a point | — | `hero.facing()` |
| Wall ahead (block 4.25) | The hero facing up, one wall tile in front, open tiles round it; symbol an arrow up into a bar | Round: a 3x3 picture | "wall ahead" | `wall_ahead()` |
| Wall on my left (block 4.25) | The same with the wall on the left; symbol an arrow left into a bar | Round: a 3x3 picture | "wall on my left" | `wall_left()` |
| Wall on my right (block 4.25) | The same with the wall on the right; symbol an arrow right into a bar | Round: a 3x3 picture | "wall on my right" | `wall_right()` |
| Step (block 4.25) | A short arrow up from a footstep line | Arrow (moving) | "step" | `step()` |
| Turn left (block 4.25) | A quarter arc ending in an arrowhead, curving left | Arrow (moving) | "turn left" | `turn_left()` |
| Turn right (block 4.25) | The same, curving right | Arrow (moving) | "turn right" | `turn_right()` |
| A breadcrumb (block 4.23) | A small dot low on the left of every tile the hero has stood on | Dot (memory) | — | (the crumbs, `Crumbs`) |
| Been here (block 4.23) | Hero standing on a crumb, crumbs on the tiles round it; symbol a crumb in a circle of arrow | Round: a 3x3 picture | "been here" | `been_here()` |
| The exit is known (block 4.33) | Hero with the way back dashed, an open tile ahead and the flag two steps off round the corner; symbol a flag on a sheet of map | Round: a 3x3 picture | "exit known" | `exit_known()` |
| Head for the exit (block 4.33) | A route with one corner ending in an arrowhead next to a flag | Arrow (moving) | "head for the exit" | `head_for_exit()` |
| Pick a way (block 4.22) | A spinner: a circle in three slices and a pointer | Arrow (moving) | "pick a way" | `pick_a_way()` |
| The roll on the board (block 4.22) | Above the hero: a coin showing the picked way's arrow (two ways), or an equal spinner, one slice per way with its arrow, the picked slice with a heavy rim and the pointer | Round | — | (the dice, `Dice`) |
| A rule | A card: WHEN half and DO half joined | Card | "rule" | `if ...:` |
| Run the rules | A play triangle | Button | "Go" | (one pass of the rules, `ADR-0013`) |
| Repeat ×N | A C-shaped bracket round the rules; on its head a circle of arrow and "×N" | Bracket (holding) | "repeat" | `for _ in range(N):` |
| Repeat until stuck | The same bracket; on its head the circle of arrow and "stuck?" | Bracket | "until stuck" | `while not hero.stuck():` |
| Otherwise | A tag joined by two short lines to the card above | Tag (joining) | "otherwise" | `elif` |
| An unfinished half | A dashed outline with "?" | The half's own shape | "not finished" | `# rule N: not finished` |
| The card box's tabs (superseded by block 4.21e, `ADR-0044`: a selected half offers its cards) | Three buttons over the drawer: When, Do, Repeat & join | Button | "When", "Do", "Repeat & join" | — |
| A block (block 4.21e, `ADR-0044`) | A frame round its rules, its head on top saying how it runs | Bracket (holding) | "once", "repeat 4 times", "repeat until stuck" | `# block 2: …`, then nothing, `for`, or `while` |
| On and off (`ADR-0043`) | A pill: filled for on, an outline for off | Pill (switch) | "on", "off" | (a switched-off rule is left out) |
| The selection | A 4-pixel frame with a filled tab in its top-left corner | Frame | — | — |
| A card being looked at | A dashed outline; the explanation box above the cards | The card's own shape | "Put it in" | the card's code line |
| A chosen way to run or count | Filled, with "(chosen)" | Pill | "chosen" | — |
| New block | A full-width button under the last block | Button | "+ new block" | — |
| Saved programs | A list: name, "Load", "Rename", bin | Button | "Programs", "Save as new", "Save" | — |
| Edit buttons | Up and down arrows, a bin, a broken link (unjoin), a curved arrow (undo) | Icon | "up", "down", "bin", "unjoin", "undo" | — |
| The bear's map | A rolled paper map | Item | "map" | (the route) |
| Cut a detour | Scissors over a loop of path | Tool | "cut" | (an edit) |

## Decided

- **Cards fade from pictures to symbols to words to code** (`ADR-0012`): face = picture plus
  the symbol in the corner; back = words and Python; a view switch shows the whole program
  as Pictures, Symbols, Words or Code; complex conditions arrive symbol-only.
- **The log is a strip of icons that follows the view switch** (`ADR-0019`): arrows, an
  arrow with a stop bar for a bump, a chalk cross, a flag; words or code in those views;
  a key cap or a rule-number circle for the cause.
- **The editor at scale** (`ADR-0041`, `design/rule-editor.md`): cards in three drawers
  by where they go (When, Do, Repeat & join); loops as a C-shaped bracket; values as
  chips on the card; new cards marked "new"; the UX checklist every capability uses.

## Built so far, 2026-12-03

Rule cards in the rule panel's play mode: the WHEN half a rounded box with a 3x3 picture
(walls dark, the hero ringed, the one way on an arrow, the way back dashed, chalk as X)
and the symbol in the corner; the DO half an arrow shape with the action's icon. Views:
Pictures, Symbols, Words, Code; a click flips a card to words and Python. Edit mode still
uses word menus.

2026-12-04 (block 4.1k): during a Go a ">" pointer and a heavy frame mark the rule being
read; each card shows a badge with a tick and "yes" or a cross and "no", and a "no" card
dims. The Code view ends each checked rule's `if` line with `# yes` or `# no`.

2026-12-08 (block 4.1p, `ADR-0027`): the log strip scrolls behind outlined "◀ N more" and
"N more ▶" buttons; a tapped cell opens a card with its words, code and cause when it has one, the cause
drawn as the rule's own card or a key cap.

2026-12-08 (block 4.1q, `ADR-0030`): the board draws the way back as the card does: the
tile the hero came from gets a dashed outline.

2026-12-08 (block 4.1n, `ADR-0032`): a "Layout: Column | Workshop" row; in the Code view the
line being read ends with `# <- now`. The Code view uses the theme's proportional font, so
code never relies on aligned columns (block 4.5 weighs a monospace font).

## Open questions

- **How cards are assembled:** decided 2026-12-07, `ADR-0023` (drag, with tap as a second
  way).
- **When code view appears:** always visible small, behind a button, or unlocked later.
- **Icon test with the player:** when to run the first five-minute check.
