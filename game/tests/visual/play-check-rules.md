# Play check: a Go and its playback

The visual half of the rules tests (`~/.claude/CLAUDE.md` § Code, a visual check is still a
test). The automated tests prove what the core decides; this check proves the screen shows
it. Controls and states are mapped in `game-screen-map.md`.

## Run

From the repository root. A game window opens for about 20 seconds.

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_driver.gd -- /tmp/nili-play-check
```

The driver prints `WALKER AT 5,2` and ends with `PLAY CHECK DONE at 8,4`. Any other
position is a fail before looking at the shots.

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `03-pass-rule-1-no` | ">" beside rule 1; rule 1 dims and shows a cross with "no" |
| `04-pass-rule-2-yes` | ">" beside rule 2; tick and "yes"; the hero has started up |
| `05-pass-ended` | No pointer; badges no, yes, yes; the hero is back on T; the strip under the maze ends with an up arrow badged 2 and a down arrow badged 3; key presses carry a key cap |
| `06-code-view` | `# no`, `# yes`, `# yes` at the end of the three `if` lines; the strip reads `hero.move_right()` and so on, the same calls as the program |
| `07-hand-up-stays` | The hero stands on the top tile after Up: no bounce; no badges |
| `09-seal-go-2` | Both branch tiles show chalk; the hero is on the junction; the strip's chalk cells carry badges 3 and 1 |
| `10-queue-shown` | The Go button reads `Go (Space) +3` |
| `11-queue-dropped` | `Go (Space)` again; the note says 3 waiting Go presses were dropped |
| `12-walker-one-tile` | One tile right of the junction's neighbour; rules 1, 3, 4 show "off" and no badge |
| `13-goal-map-editor` | The map editor fills the column under the speed row; rule lines say `(rule)`; the hint under the maze does not reach the column |
| `14-bear-walking-strip-lit` | The strip shows the bear's route without badges; one cell has a heavy frame |
| `15-strip-in-code-view` | Code cells; the lit cell stays in view, earlier cells counted as `+N` |
| every shot | The speed row is at the top of the right column. No badge covers a card's picture, symbol or action icon; every state reads without colour |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
