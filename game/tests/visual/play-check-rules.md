# Play check: a Go and its playback

The visual half of the rules tests (`~/.claude/CLAUDE.md` § Code, a visual check is still a
test). The automated tests prove what the core decides; this check proves the screen shows
it. Controls and states are mapped in `game-screen-map.md`.

## Run

From the repository root. A game window opens for about 20 seconds.

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_driver.gd -- /tmp/nili-play-check
```

The driver ends by printing `PLAY CHECK DONE at 5,2`. Any other position is a fail before
looking at the shots.

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `03-pass-rule-1-no` | ">" beside rule 1; rule 1 dims and shows a cross with "no" |
| `04-pass-rule-2-yes` | ">" beside rule 2; tick and "yes"; the hero has started up |
| `05-pass-ended` | No pointer; badges no, yes, yes; the hero is back on T; log ends `rule 2: move_up()`, `rule 3: move_down()` |
| `06-code-view` | `# no`, `# yes`, `# yes` at the end of the three `if` lines |
| `07-hand-up-stays` | The hero stands on the top tile after Up: no bounce; no badges |
| `09-seal-go-2` | Both branch tiles show chalk; the hero is on the junction; the log names rules 3 and 1 for the chalk |
| `10-walker-one-tile` | The hero moved one tile right of the junction's neighbour; rules 1, 3, 4 show "off" and no badge |
| every shot | No badge covers a card's picture, symbol or action icon; every state reads without colour |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
