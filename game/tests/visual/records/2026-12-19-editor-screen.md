# Editor, random and rules play checks, 2026-12-19: block 4.21e, the editor screen

First runs after block 4.21e (`ADR-0043`, `ADR-0044`, `design/rule-editor.md`, The editor
screen). Godot 4.7.2, 1600x900. The owner brought each window to the front; the editor and
random drivers now wait up to 30 seconds for that instead of refusing after the first
second (three runs had refused at 2 fps).

## Printed lines

- Editor check: every line matched the updated procedure (`DO CARDS action new=true`,
  `LOOKING true placed=only_one_way_on:take_that_way`, `PIECE DRAGGED ... been_here:turn_back`,
  `NEXT HALF do`, `ESC LETS GO none`, `REPEAT MID 'Repeat ×4   left: 2'`, `TWO BLOCKS repeat 2
  times[2], repeat until stuck[1]`, `BLOCK 2 RUNNING 'Block 2: Repeat until stuck   round 2'`,
  `UNTIL STUCK at 3,2`, and the unchanged chain, queue, map and win lines).
- Random check: every line matched.
- Rules check: no printed lines in its procedure; `LAYOUT workshop SIDE 654.0` and `PLAY
  CHECK DONE at 8,4` as before.

## Seen, and fixed in the block

- Shots 02, 03, 07, first run: the log strip, the controls hint and the "Maze lab" button
  showed through the editor screen and covered the bottom of both sides (the "Chance" card
  was cut off). The screen was added to the HUD before them. Fixed: it is moved last; a
  scene test checks it is the HUD's last child.
- Shot 07, first run: "4 (chosen)" widened its grid column, so 11 and 18 were wider than
  the rest. Fixed: the numbers are equal pills, the chosen one filled; "How many times: 4"
  names it in words above the grid.
- Shot 07, first run: the block's head and the rule numbers were the theme's dark buttons;
  the selection's frame and corner tab barely showed on them. Fixed: light buttons with an
  ink outline.
- Shot 08d, first run: block 1 had run, but its head did not say "done", as the design says.
  Fixed, with a unit test.
- Shot 08d, first run: in the dark column "off" was a bright pill and "on" dark, so "off"
  looked lit. Fixed: "on" is lit, "off" a hollow outline; the word says it either way.

## Looked at, final run

All shots in `play-check-editor.md` pass, with these notes:

- `05-rule-settings`: the first rule offers "joined to the rule above" although it cannot
  join; its sentence says so ("The first rule of a block has nothing above it to join."),
  and a tap leaves it unjoined with that note. Kept: the sentence explains it.
- `01-editor-open`: the "+ new rule" slot's words are faint, as in the column before. Not
  changed in this block; recorded for the owner's play.
- Random check `01-when-pictures`: the When cards on the screen under "Around me",
  "Facing", "Memory", each with its sentence; no "Programs" button, since the check gives
  no programs folder, as designed.
- Rules check `04-pass-rule-2-yes`: switches read "1 on", "2 on", "3 on", lit; the checks
  show as before.

## UX checklist (`design/rule-editor.md`)

| Check | Result |
|---|---|
| U1, U2, U18 | auto: `test_program_editor.gd`, `test_editor_screen.gd` |
| U3 | auto: every edit has a tap path; drags tested in `test_program_editor.gd` and seen here |
| U4 | auto: `test_targets_are_big_enough` |
| U5 | look: pass after the fixes above; state by word and fill everywhere |
| U6 | auto: seven plain rules in two blocks, and six of them when five are joined; it failed first and the gaps were made smaller |
| U7 | auto (the column's width test) and look |
| U8 | auto: views, choices and explanation; the hero library cases |
| U9 | auto: no typing for values; names are typed by design (`ADR-0044` point 2) |
| U10, U22 | auto: undo of every edit, block edits and a load |
| U11 | look: heads count passes and say "done"; checks on the cards |
| U12 | auto: the owner's badge until its half is offered |
| U13 | auto: words from the card list |
| U14 | look: a wrong program shows on the board (shot 08f) |
| U15 | look: the help line names what to tap first |
| U16 | auto: Esc stops a playing Go first (game root) |
| U17 | record: the owner's play of the editor screen is still to come |
| U19, U20, U21, U23 | auto: `test_program_editor.gd`, `test_editor_screen.gd` |

## Correction, 2026-12-20

The push review measured the "+ new rule" slot on the editor screen at 1.18:1 contrast
(paper on the light block). U5 asks for 3:1, so U5 was not met, although the table above
says pass. Fixed: the slot is drawn in ink on the editor screen (10.39:1); the column keeps
paper on its dark panel.
