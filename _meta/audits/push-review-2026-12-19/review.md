# Push review, 2026-12-19

**Status:** closed; pushed with the owner's yes ("do the push"). Covers the thirteen commits
after `1b208d7` (`e569d87` to `540900e`): the maze research, the difficulty dial, looks,
the lamp, the maze lab, sizes, view angles, the 3D peek and the capabilities catalogue.
All sixteen findings fixed in one commit before the push; each code fix's test was seen to
fail on a planted break (eighteen breaks; one escaped at first and its test was
strengthened). Suite: 263 Godot tests passing, 8 warnings as before; the maze play check's
printed lines all matched, and the driver was seen to fail on an unwritable folder.

## Run 1

- Target Codex, model `gpt-6.3-astra` (verified by `review.py`), effort `high` (from the
  config; the applied effort is not independently reported). Kind `acceptance`. Session
  `01a28fcb-a4bf-7192-bbf3-93dac0d2004d`. Evidence in `run-1/`; brief `brief.txt`;
  attached `log.txt` and six diff parts, each under 65,536 bytes.
- An earlier launch stopped before running: the file list split on the space in "Nili
  game". Rerun with a quoted list.
- Codex found no determinism or privacy breach and recommended holding the push.

| # | Finding | Disposition |
|---|---|---|
| 1 | The 3D peek covers the win screen | Fixed: the peek is first in the HUD, under the win screen and panels; test |
| 2 | "Harder" at 100 resets the run | Fixed: no change, no remake; Easier and Harder grey out at the limits; test |
| 3 | Standing walls hide the route and chalk | Fixed: over standing walls, chalk and the route are drawn after the walls; chalk in the fog is left out; test on the layer order |
| 4 | A new angle during the bear's walk misplaces it | Fixed: the View buttons wait, like the maze, while the win screen or map editor is up; test |
| 5 | The remembered lamp depends on frame timing | Fixed: the hero view announces every tile it walks through; the board remembers them at once; test |
| 6 | Local builds cannot tell which settings made a maze | Fixed: `generator_version` in `config/maze.tres`, carried by `MazeSpec`, sent as `maze_version`; a regression test fails if a maze setting changes without a new version |
| 7 | A remade maze leaves its attempt open | Fixed: the lab's remake closes it as `level_fail` "other" (`abandon_attempt`); moving on to the next level still records no fail, as an existing test pins; tests |
| 8 | A fixed-size level turned to Diamond goes off screen | Fixed: every board is shifted so its turned corner lands at its home; test |
| 9 | The maker's tests did not prove nearest-score selection | Fixed: a fake analyzer with chosen scores; exact winner, ties and decoys |
| 10 | The fixed-seed telemetry test had telemetry off | Fixed: a real sink in a test folder; seed, size, difficulty and version read back |
| 11 | The views test compared the game with itself | Fixed: expected axes worked out in the test for each button |
| 12 | The plan's lamp decision and looking ahead waited on each other | Fixed: 4.20 runs after 4.25 and before 4.26 |
| 13 | The lamp looked up the hero every frame | Fixed: `watch_hero` caches it; test with a hero that is not a child |
| 14 | Score settings could divide by zero | Fixed: `MazeConfig.problems()`; the analyzer refuses settings with problems; test |
| 15 | The play-check driver ignored write errors | Fixed: a failed write stops the check with exit code 1 and no "done" line; seen on an unwritable folder |
| 16 | Hex cells described two ways | Fixed in `ADR-0037` and `design/maze-research.md` |

Codex also noted that `ADR-0040` has not had its design review; the plan sends it with
block 4.21's review.

No follow-up run: each fix is pinned by a test seen to fail or is a record correction, and
the owner's yes covers the push.
