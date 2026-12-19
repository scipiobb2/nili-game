# Play check: a Go and its playback

The visual half of the rules tests (`~/.claude/CLAUDE.md` § Code, a visual check is still a
test). The automated tests prove what the core decides; this check proves the screen shows
it. Controls and states are mapped in `game-screen-map.md`.

## Run

From the repository root. A game window opens for about 20 seconds.

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_driver.gd -- /tmp/nili-play-check
```

The driver prints `CODE PAGE full`, `LAYOUT workshop SIDE ...`, `WAY BACK (3, 1)`, `WALKER AT 5,2`, the two `STRIP` lines named below, `WIN SHOWN true`, and ends with `PLAY CHECK DONE at 8,4`. Any other
position is a fail before looking at the shots.

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `02-on-T-starter-rules-on` | The hero is on T (3, 1); the junction J (3, 2) under it, the tile it left, has a dashed outline: the way back (`ADR-0030`) |
| `03-pass-rule-1-no` | ">" beside rule 1; rule 1 dims and shows a cross with "no" |
| `04-pass-rule-2-yes` | ">" beside rule 2; tick and "yes"; the hero has started up |
| `05-pass-ended` | No pointer; badges "too late" (hollow tick, `ADR-0035`: rule 1 said no on T, then the hero stood in the dead end), yes, yes; the hero is back on T; the strip under the maze ends with an up arrow badged 2 and a down arrow badged 3; key presses carry a key cap |
| `06-code-view` | `# no, then yes: too late` (`ADR-0035`), `# yes`, `# yes` at the end of the three `if` lines; the strip reads `hero.move_right()` and so on, the same calls as the program |
| `06a-library-simple` | "Hero (simple)" is pressed under the view tabs; the column shows `child.py` as it is: the "Given" list, then `class Hero(Givens):` and its methods; no line runs past the column |
| `06b-library-full` | "Hero (full)" is pressed; the column shows `full.py` from its header to `ways_on` with its list. The driver prints `CODE PAGE full` |
| `06c-workshop-editing` | "Workshop" is pressed; the program fills about half the window with the card box on its left, its When drawer open, and all three rules and the "+ new rule" slot on its right; the maze, the strip and the hint shrink to the rest. The driver prints `LAYOUT workshop` and a `SIDE` wider than 376 |
| `06d-column-editing-code-scrolled` | Column, editing, Code tab, seven rules scrolled to the bottom: the card box's tabs and the undo icon still stand at the top of the column (`ADR-0041`), and the Python of the rules shows below |
| `07-hand-up-stays` | The hero stands on the top tile after Up: no bounce; no badges |
| `07a-bump-keeps-way-back` | After a bump at the top edge the hero is still on the top tile and the dashed outline is still on T below it. The driver prints `WAY BACK (3, 1)` |
| `09-seal-go-2` | Both branch tiles show chalk; the hero is on the junction; the strip's chalk cells carry badges 3 and 1 |
| `10-queue-shown` | The Go button reads `Go (Space) +3` |
| `11-queue-dropped` | `Go (Space)` again; the note says 3 waiting Go presses were dropped |
| `12-walker-one-tile` | One tile right of the junction's neighbour; rules 1, 3, 4 show "off" and no badge |
| `12a-strip-scrolled-back` | The strip starts at the first cell (three right arrows with key caps); the right end is an outlined "▶ 5 more" button, not a cell. The driver prints `STRIP HIDDEN BEFORE 5` |
| `12b-details-rule-card` | A card above the strip, over the tapped cell: "Moved up", `hero.move_up()`, "Because of rule 2", and rule 2's own picture card; the tapped cell has a middle frame |
| `12c-details-key-cap` | The card says "Moved right", `hero.move_right()`, and "Because of your key press" beside a key cap, with no rule card |
| `12d-strip-follows-again` | The card is closed; the left end is an outlined "◀ 5 more" button and the newest cell is last. The driver prints `STRIP FOLLOWING true DETAILS OPEN -1` |
| `13-goal-map-editor` | The map editor fills the column under the speed row; rule lines say `(rule)`; the hint under the maze does not reach the column |
| `14-bear-walking-strip-lit` | The strip shows the bear's route without badges; one cell has a heavy frame |
| `15-strip-in-code-view` | Code cells; the lit cell stays in view, between "◀ N more" and "N more ▶" buttons when hidden cells lie on both sides |
| `16-win-score` | After the bear's walk: the stars line, then the key presses, then "Bear's walk: N moves + B bumps x 2 + C cuts x 1 = cost   Best possible: n", then "Honey: +S jars (T in total)". The driver prints `WIN SHOWN true` |
| every shot | The speed row is at the top of the right column. No badge covers a card's picture, symbol or action icon; every state reads without colour |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
