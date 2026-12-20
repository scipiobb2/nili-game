# Maze lab and editor play checks, 2026-12-20

Blocks 4.31 (the remembered lamp as the default, `ADR-0046`) and 4.29b (the Last run row),
and the editor check's Test, Step and Switch steps, written in session 8 and not run until
now. Godot 4.7.2, 1600x900, the window in front.

## Maze lab (`play-check-maze.md`)

Printed lines: all matched, `START SIGHT lamp, remembered, 2` and `SIGHT full map` included,
ending `PLAY CHECK DONE at 1,3`.

- m01: pass. Black everywhere but a lit patch round the hero, top-left; no flag shown; only
  the "Maze lab ▲" button. The greyscale copy: lit patch and black read apart.
- m02: pass after a fix. Run row empty (the check keeps no log), Last run "none yet" with
  Copy greyed, Sight "▶ Lamp, remembered", Lamp size "▶ 2" and not greyed.
- m03: pass. One click on "Full map" shows the whole maze; "▶ Full map", lamp sizes greyed.
- m04 to m17: unchanged from the last record; the printed lines match.

### Found and fixed

- The Run row's "Copy" was light while there was no id to copy (here because the check keeps
  no log; in the game the id arrives with the first run). It now starts greyed; a unit test
  holds it (`test_the_last_run_row_keeps_the_run_before`). Rerun after the fix: all lines
  matched.

## Editor (`play-check-editor.md`)

Printed lines: all matched the procedure, ending `EDITOR CHECK DONE overlay=false hero=0,2`.

- 01b: pass. Test tab filled; Go and Step greyed, Stop and Restart light, New maze greyed;
  "Test run: no log", Copy greyed; the speed row; the maze drawn to fit with the test hero;
  rule 2 framed with "yes"; Done, Programs and the tabs greyed.
- 01c: pass. The test hero one tile on; Go and Step light, Stop greyed; Done and the tabs
  light again; rule 2 still "yes".
- 08g: pass. "Program: Program 1", "Switch", and the list showing "Program 1". The list
  covers the "Code" tab while open.
- 08 to 12: the maze now opens in the lamp, so these shots show dark round the lit corridor;
  each pass condition still holds. 12: the exit lit the whole maze; stars, counts, "Play
  again (R)" and "Next maze (Enter)".
- The Test tab keeps the full map (`ADR-0046`, taken on recommendation): it is for seeing
  what a program does.

### Seen, not changed

- At exit Godot prints leaked-texture and ObjectDB warnings. Earlier records do not mention
  them; whether they are new was not checked. The check's verdict lines come before them.
