# Play check: editing with cards, the Repeat card, the queue, the end of a maze

The visual half of the editor, Repeat, queue and end-of-maze tests (`~/.claude/CLAUDE.md`
§ Code, a visual check is still a test). The automated tests prove what the program and
the panel decide; this check proves the screen shows it, with mouse and keys sent through
Godot's input pipeline. Controls and states are mapped in `game-screen-map.md`.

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
PIECE DRAGGED leads_nowhere:chalk_here, only_one_way_on:turn_back, dead_end:turn_back
RULE DRAGGED dead_end:turn_back, leads_nowhere:chalk_here, only_one_way_on:turn_back
PIECE TAPPED dead_end:turn_back, dead_end:chalk_here, only_one_way_on:turn_back
REPEAT MID 'Repeat ×4   left: 2'
UNTIL STUCK at 3,2 rounds 4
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
| `01-edit-tray` | Under the view tabs, a help line, then "When" with three pictures and "Do" with three arrows; each rule is a picture card with Up, Down and Delete under it; "Go (Space)" and "Done" fully on screen |
| `02-piece-dragged` | Rule 2's arrow half shows the U-turn |
| `03-rule-dragged` | The dead-end card is now rule 1; the others moved down one |
| `04-piece-chosen` | The dead-end piece has a heavy frame; the other five pieces are faded; the note reads "Now tap a rule to put this card in it." |
| `05-piece-placed` | Rule 2 shows the dead-end picture; no piece is faded; the note is gone |
| `06-repeat-edit` | Reached by clicking "+ Repeat" and then "+" twice: "Repeat ×4" with "-", "+" and "Remove" above a framed, indented block of rules; nothing cut off at the right edge |
| `07-repeat-pass-2` | "Repeat ×4   left: 2"; the hero one or two tiles on |
| `08-repeat-code` | `for _ in range(4):` with the rule indented under it, and no count comment once the run is over; no empty frame under the tabs |
| `08b-until-stuck` | Reached with the real Remove and "+ Until stuck" buttons: "Repeat until stuck" above the framed rules; the hero on the junction, three tiles right of the start; the strip ends with three arrows badged 3 |
| `08c-otherwise-skipped` | Rule 1 (the walker) shows a tick and "yes"; rule 2 carries an "otherwise" tag, is dimmed and shows a dash and "skipped"; the hero one tile on |
| `09-queue-held` | A large line "4 more Gos waiting (Esc stops)"; the Go button reads "Go (Space) +4" |
| `10-queue-esc` | The large line is gone; the note reads "Stopped: 4 waiting Go presses dropped."; the hint under the maze names "Esc: stop Gos" and still ends with "R: restart" |
| `11-map-list-stepped` | "Clean your map" with lines 1 and 2 selected; the help names Down, Up and Shift; the selected stretch is marked on the maze |
| `12-win-screen` | Stars and counts; buttons read "Play again (R)" and "Next maze (Enter)"; neither shows a focus frame |
| every shot | The speed row is at the top of the right column; every state reads without colour |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
