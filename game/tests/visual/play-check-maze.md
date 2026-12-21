# Play check: the maze lab

The visual half of the maze tests (blocks 4.8 to 4.10, 4.13, 4.14, 4.18, 4.19, 4.29b and 4.31; `ADR-0036` to `ADR-0038`, `ADR-0046`). The
automated tests prove what the generator, the lamp and the lab decide; this check proves
the screen shows it. Controls are mapped in `game-screen-map.md`.

## Run

From the repository root. A game window opens for about 15 seconds.

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_maze_driver.gd -- /tmp/nili-maze-check
```

The driver prints `START SIGHT lamp, remembered, 2`, `SIGHT full map`, `LAB DIFFICULTY 80`, `LAB DIFFICULTY 20`, `STYLE Sketch`,
`SIGHT lamp only, 3`, `LAB SIZE 35 x 20`, `NEW MAZE GREYED true SEED KEPT true`, `COMPASS SHOWN true`, `DIAMOND STYLE Hedge`, `PEEK WALLS 572 OF 572`, and ends with
`PLAY CHECK DONE at 1,3`. Any other value is a fail
before looking at the shots.

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `m01-old-maze` | The game opens in the remembered lamp (`ADR-0046`): black everywhere but a small lit patch round the hero in the top-left corner, following the corridor, not through walls; the flag not shown; only the "Maze lab ▲" button, bottom-left above the strip |
| `m01-old-maze-grey` | The lit patch and the black read apart; the hero shows |
| `m02-lab-old-maze` | The panel opens upward from the button, which now reads "Maze lab ▼", and does not cover the hero. Rows: Run (empty here: the check writes no run log) and Copy greyed; Last run "none yet" and Copy greyed (block 4.29b); Difficulty "Easier none (old maze), level Harder Level's own"; Look with "▶ Blocks"; Sight with "▶ Lamp, remembered"; Lamp size 1 2 3 5 not greyed, "▶ 2"; the six measures; the shortcuts line. Then one click on "Full map" shows the whole maze for the shots that follow |
| `m03-difficulty-80` | A different, branchier maze; the flag is no longer in the corner; the difficulty reads "80, lab", a score near 80 and a decoy depth, not "none" |
| `m04-difficulty-20` | Longer corridors and fewer branches than `m03`; the flag back in or near the far corner, on a dead end with nothing behind it (`ADR-0050`); "20, lab" |
| `m05-look-lines` | The same maze as `m03`, panel closed, walls drawn as thin straight strokes with closed corners, no grid |
| `m06-look-hedge` | Thick dark green walls with rounded, slightly uneven edges on a sand floor |
| `m07-look-sketch` | Thin wavering strokes, as if drawn by hand; the corners still meet |
| `m05` to `m07` `-grey` | In each greyscale copy, walls and floor are told apart at a glance, and the hero and flag still show |
| `m08-lamp-remembered-2` | Black everywhere but a small lit patch round the hero, following the corridor, not through walls; the tiles lit at the start stay, dimmed |
| `m08-lamp-remembered-2-grey` | The lit patch, the dimmed tiles and the black still read as three levels |
| `m09-lamp-remembered-3-panel` | The panel is open: "▶ Blocks", "▶ Lamp, remembered", "▶ 3", lamp sizes not greyed; the lit patch reaches one step further along the corridor |
| `m10-lamp-only-3` | Panel closed; only the lit patch shows; the start tiles are black again. The driver prints `SIGHT lamp only, 3` |
| `m11-size-35x20` | A larger, finer maze filling the same area; the panel reads "35 x 20, lab" with Bigger greyed, "▶ Full map", and the measures of the new maze |
| `m12-new-maze-greyed` | The same maze as `m11` (this level fixes seed 4242); "New maze" greyed beside "seed 4242, fixed" |
| `m13-view-tilted` | The 21 x 12 maze squashed top to bottom; walls stand up with lighter tops and darker near sides; the hero two tiles down from the start |
| `m13-view-tilted-grey` | Floor, wall tops and wall sides read as three levels of grey |
| `m14-view-diamond` | The maze turned to a diamond with standing walls; beside "Maze lab ▲" a compass with Up pointing up and right, Right down and right |
| `m15-view-diamond-hedge` | The same diamond in the Hedge look: flat green strokes, turned, no standing walls |
| `m16-3d-peek` | The maze in 3D: shaded grey blocks on a light floor, seen at a slant, a blue goal post; the yellow hero ball near the start corner |
| `m17-3d-peek-turned` | Two seconds later, the camera has circled: the same maze from another side |
| every shot | The speed row is at the top of the right column; the rule cards are as before |

## Records

One dated file per run in `records/`: what was seen, and what was fixed.
