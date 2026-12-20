# Play check: the editor screen, blocks, saved programs, the queue, the end of a maze

The visual half of the editor, block, queue and end-of-maze tests (`~/.claude/CLAUDE.md`
§ Code, a visual check is still a test). Since block 4.21e it covers the editor screen
(`design/rule-editor.md`, The editor screen; `ADR-0044`) and the "look" checks of its UX
checklist. The automated tests prove what the program, the editor and the panel decide;
this check proves the screen shows it, with mouse and keys sent through Godot's input
pipeline. Controls and states are mapped in `game-screen-map.md`.

## Run

From the repository root. A game window opens for about 40 seconds; keep it visible. A
hidden or covered window can be throttled to a few frames a second, which breaks the
steps' timing, so below 20 fps the driver prints `PLAY CHECK REFUSED` and stops.

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_editor_driver.gd -- /tmp/nili-play-check-editor
```

The driver prints these lines; any other value is a fail before looking at the shots:

```text
NO RULES 'No rule is switched on. Press 1-9 or Edit rules to switch one on.' strip '# Go: nothing happened'
START leads_nowhere:chalk_here, only_one_way_on:take_that_way, dead_end:turn_back
TEST REAL HERO UNMOVED true
TEST HERO MOVED true
WHEN CARDS condition exit_known=true
DO CARDS action new=true
LOOKING true placed=only_one_way_on:take_that_way
TAPPED TWICE leads_nowhere:chalk_here, only_one_way_on:turn_back, dead_end:turn_back
PIECE DRAGGED leads_nowhere:chalk_here, only_one_way_on:turn_back, been_here:turn_back
RULE DRAGGED been_here:turn_back, leads_nowhere:chalk_here, only_one_way_on:turn_back
NEW RULE been_here:turn_back, leads_nowhere:chalk_here, only_one_way_on:turn_back, leads_nowhere:
NEXT HALF do
UNDONE been_here:turn_back, leads_nowhere:chalk_here, only_one_way_on:turn_back
ESC LETS GO none
REPEAT MID 'Repeat ×4   left: 2'
TWO BLOCKS repeat 2 times[2], repeat until stuck[1]
BLOCK 2 RUNNING 'Block 2: Repeat until stuck   round 2'
UNTIL STUCK at 3,2
SCREEN CLOSED true
PANEL 'Program: Program 1'
CHAIN yes,skipped
QUEUE '4 more Gos waiting  (Esc stops)'
ESC 'Stopped: 4 waiting Go presses dropped.'
MAP SELECTED [0, 1]
WIN AFTER SPACE visible=true
EDITOR CHECK DONE overlay=false hero=0,2
```

The queue comes from five quick Space presses: one runs, four wait. Held Space is not
used here, since its count depends on frame timing; an automated test covers its pace.

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `00-go-no-rules` | The note "No rule is switched on. Press 1-9 or Edit rules to switch one on." under the header; the strip holds one cell: an outlined play triangle with a dash |
| `01-editor-open` | The editor screen fills the window; no maze. Top bar: "Done", "not saved" on a light outlined button, "Save", the undo icon dimmed, "Programs", "Test", "Pictures" (pressed), "Symbols", "Words". Left: one block, its head "Block 1: once", three rules each a number, an "off" outline pill and a picture card, then the dashed "+ new rule" slot, then "+ new block". Right: the help line and the program as code |
| `01b-test-running` | Top bar has "Test"; right: tabs "Code" and "Test" (filled), then Go and Step (greyed), Stop, Restart, New maze (greyed: the check's level is hand-made), a row "Test run: <id>" and "Copy" (or "Test run: no log", since this check keeps no logs), a row "Slower -", "Speed 1x", "+ Faster", and the maze she came from, drawn to fit, the test hero on it; on the left rule 2 carries the pointer frame and "yes"; "Done", "Programs" and the tabs greyed |
| `01c-test-done` | The test hero one tile on from the start; Go light again; "Done", "Programs" and the tabs light again; rule 2 still shows "yes" |
| `01d-when-half-selected` | Rule 2's When half carries the heavy frame. Right: only When cards, under "Around me", "Facing" and "Memory", each heading with its sentence; Memory reads "Where I have been, and what my lamp has shown me." and holds "been here" and "exit known", a flag two tiles off round a corner (block 4.33) |
| `02-do-half-selected` | Rule 2's Do half carries the heavy frame with the filled corner tab; nothing else does. Right: only Do cards, under "Move", "Marks", "Chance", each heading with its sentence; the chalk card carries the "new" badge; Move ends with "step to the exit" and "head for the exit", a route round a corner to a flag (block 4.33) |
| `03-explanation` | A box at the top of the right side: the turn-back card large, "turn back", its sentence, `hero.turn_back()`, and "Put it in"; the turn-back card among the choices has a dashed outline; rule 2 still shows its old Do half |
| `04-rule-dragged` | The "been here" rule is now rule 1 with the U-turn; the others moved down one: rule 2 is leads nowhere with chalk, rule 3 one way on with the U-turn |
| `05-rule-settings` | Rule 1's number has the heavy frame. Right: "Rule 1", the on/off pill and its sentence, "Otherwise" with "not joined (chosen)" filled and the first-rule sentence, up and down arrows with words, the bin with "remove" |
| `06-new-rule-do-next` | A fourth rule in block 1: the leads-nowhere picture, its Do half a dashed "?" with "not finished", and the heavy frame on that Do half; right: the Do cards |
| `07-block-count` | Block 1's head, a light outlined button, carries the heavy frame and corner tab and reads "Block 1: repeat 4 times". Right: "Once", "Repeat N times (chosen)" filled, "Repeat until stuck", each with its sentence; "How many times: 4" over a grid 2 to 20 of equal pills, seven a row, 4 filled; "Move" with up and down. Nothing from the maze screen (strip, hint, lab button) shows through |
| `08-repeat-pass-2` | The column: the head "Repeat ×4   left: 2" above a bracket round the rules; switches read "1 off", "2 off" (hollow outlines) and "3 on" (a lit pill); the hero one or two tiles on |
| `08b-repeat-code` | `for _ in range(4):` with the rule indented under it, and no count comment once the run is over |
| `08c-two-blocks-edit` | Two block frames: "Block 1: repeat 2 times" with two rules, "Block 2: repeat until stuck" with the walker; the walker's number keeps the frame |
| `08d-two-blocks-running` | The column: two brackets, "Block 1: Repeat ×2   done" and "Block 2: Repeat until stuck   round 2"; the hero walking |
| `08e-programs-naming` | Right: "Back", "Programs", a name field holding "Program 1", "Save" and "Cancel" |
| `08g-panel-switch-list` | The column: under "Hero's rules", a row "Program: Program 1" and "Switch"; under it a list with "Program 1" |
| `08f-otherwise-skipped` | Rule 1 (the walker) shows a tick and "yes"; rule 2 carries an "otherwise" tag, is dimmed and shows a dash and "skipped"; the hero one tile on |
| `09-queue-held` | A large line "4 more Gos waiting (Esc stops)"; the Go button reads "Go (Space) +4" |
| `10-queue-esc` | The large line is gone; the note reads "Stopped: 4 waiting Go presses dropped."; the hint under the maze names "Esc: stop Gos" and still ends with "R: restart" |
| `11-map-list-stepped` | "Clean your map" with lines 1 and 2 selected; the help names Down, Up and Shift; the selected stretch is marked on the maze |
| `12-win-screen` | Stars and counts; buttons read "Play again (R)" and "Next maze (Enter)"; neither shows a focus frame |
| every shot | Every state reads without colour. On the maze shots (00, 08, 08b, 08d, 08f to 12) the speed row is at the top of the right column; the editor screen covers it |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
