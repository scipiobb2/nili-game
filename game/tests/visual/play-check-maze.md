# Play check: the maze lab

The visual half of the maze tests (blocks 4.8 to 4.10; `ADR-0036` to `ADR-0038`). The
automated tests prove what the generator, the lamp and the lab decide; this check proves
the screen shows it. Controls are mapped in `game-screen-map.md`.

## Run

From the repository root. A game window opens for about 15 seconds.

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_maze_driver.gd -- /tmp/nili-maze-check
```

The driver prints `LAB DIFFICULTY 80`, `LAB DIFFICULTY 20`, `STYLE Sketch`,
`SIGHT lamp only, 3`, and ends with `PLAY CHECK DONE at 1,3`. Any other value is a fail
before looking at the shots.

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `m01-old-maze` | The 21 x 12 maze in blocks, the goal's flag in the bottom-right corner; no lab panel |
| `m01-old-maze-grey` | Walls and floor told apart at a glance; the hero and the flag show |
| `m02-lab-old-maze` | The lab panel sits bottom-left above the strip and does not cover the hero; it reads "Difficulty none (old maze), level", "Look: Blocks", "Sight: full map", then the six measures |
| `m03-difficulty-80` | A different, branchier maze; the flag is no longer in the corner; the panel reads "Difficulty 80, lab", a score near 80 and a decoy depth, not "none" |
| `m04-difficulty-20` | Longer corridors and fewer branches than `m03`; the flag back in the far corner; "Difficulty 20, lab" |
| `m05-look-lines` | The same maze as `m03`, walls drawn as thin straight strokes with closed corners, no grid |
| `m06-look-hedge` | Thick dark green walls with rounded, slightly uneven edges on a sand floor |
| `m07-look-sketch` | Thin wavering strokes, as if drawn by hand; the corners still meet |
| `m05` to `m07` `-grey` | In each greyscale copy, walls and floor are told apart at a glance, and the hero and flag still show |
| `m08-lamp-remembered-2` | Black everywhere but a small lit patch round the hero, following the corridor, not through walls; the tiles lit at the start stay, dimmed |
| `m08-lamp-remembered-2-grey` | The lit patch, the dimmed tiles and the black still read as three levels |
| `m09-lamp-remembered-3` | The lit patch reaches one step further along the corridor |
| `m10-lamp-only-3` | Only the lit patch shows; the start tiles are black again. The driver prints `SIGHT lamp only, 3` |
| every shot | The speed row is at the top of the right column; the rule cards are as before |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
