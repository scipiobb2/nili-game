**I recommend holding the push.** I found 16 issues across the 13 commits. The detailed record follows so each finding can be fixed independently.

1. **High — display and progress.** The 3D view can cover the win screen. Pressing Harder at 100 resets a run. Fix both before pushing.
2. **Medium — replay and tests.** Local builds cannot reliably reconstruct older mazes. Several tests would accept broken implementations. Fix these before relying on replay.
3. **Low — engineering and records.** Cache the hero reference, strengthen validation and correct the conflicting design records. These can be separate fixes.

No direct breach of core rule 9 (determinism) or core rule 5 (player privacy) found.

## High severity

| # | File and line | Problem and failing example | Fix |
|---|---|---|---|
| 1 | `game/src/views/game_root.gd:859–861` | The 3D view is added above the win overlay. Finish the bear's walk with 3D peek open. Its opaque viewport covers the central score and buttons. | Place the peek below the win overlay in the HUD drawing order. |
| 2 | `game/src/views/ui/maze_lab.gd:213–221` | A difficulty change that does nothing still resets the run. Walk ten steps at difficulty 100 and press `]`. The hero returns to the start. | Return before emitting the signal when the effective difficulty is unchanged. Disable the corresponding button at each limit. |

## Medium severity

| # | File and line | Problem and failing example | Fix |
|---|---|---|---|
| 3 | `game/src/views/world/world_view.gd:122–132` | Raised walls cover the route and chalk. In the stored 21 × 12 maze with seed 2000000000, the wall at `(2,4)` covers the route centre at `(2,3)` in Tilted view. | Draw visible route and chalk markings above raised walls, respecting fog. |
| 4 | `game/src/views/game_root.gd:216–220,870–878` | Changing angle during the bear's walk changes tile size, but its animation retains the old pixel destinations. At 1600 × 900, the 21 × 12 maze changes from 27-pixel tiles to 24 in Diamond view. | Animate the bear in grid coordinates or defer angle changes until its walk ends. |
| 5 | `game/src/views/world/world_view.gd:95–110` | Remembered sight depends on frame timing. With radius 1, moving from `(2,1)` through `(3,1)` to `(4,1)` in one frame misses the branch at `(3,2)` in the test maze. | Update remembered tiles for every successful displayed step, including multiple steps in one frame. |
| 6 | `game/src/data/telemetry_sink.gd:98–101,218–224` | Every unversioned local build records `dev`. Changing the candidate count from 12 to 1 leaves no way to identify which generator settings produced an older recorded maze. | Record a stable generator and configuration version that resolves to the original settings. |
| 7 | `game/src/data/telemetry_sink.gd:197–200` | Remaking a maze discards the active attempt without recording its end. Make a move and press Bigger. The log contains two starts and no failure for the abandoned attempt, contrary to `design/telemetry.md:84`. | Close unfinished attempts before replacing their identifiers, using the existing `other` reason for lab changes. |
| 8 | `game/src/views/game_root.gd:205–212` | Fixed-size levels receive no origin correction when rotated. In `demo_level.tres`, Diamond projects the centre of tile `(0,4)` to approximately −181 pixels horizontally. | Apply the projection offset to fixed-size levels too. |
| 9 | `game/tests/unit/test_maze_difficulty.gd:99–125` | The tests establish average difficulty and decoy presence without proving nearest-score selection. A maker choosing score 70 over 51 at difficulty 50 could pass. | Supply controlled candidate scores and assert the exact winner, including ties and missing decoys. |
| 10 | `game/tests/integration/test_game_root_scene.gd:1159–1163` | The test claims to verify the fixed seed reaching telemetry while disabling telemetry. Passing `null` instead of the maze specification would leave it green. | Inject a recording sink and assert the emitted seed, dimensions and difficulty. |
| 11 | `game/tests/integration/test_game_root_scene.gd:1260–1266` | The test compares the board with the game's own selected angle. Mapping every 2D button to Top would still satisfy these assertions. | Assert the requested angle and independently calculated screen directions for each button. |
| 12 | `_meta/plans/bootstrap.md:381,399–403` | The plan has a circular dependency. Looking ahead waits for the lamp decision, while that decision waits for the first capability group, which includes looking ahead. | Schedule the lamp decision after facing and before looking ahead. |

## Low severity and engineering drift

| # | File and line | Problem and failing example | Fix |
|---|---|---|---|
| 13 | `game/src/views/world/world_view.gd:103` | The lamp looks up `HeroView` every frame, against the caching rule in `_meta/engineering-standard.md:72`. A stationary hero still triggers repeated lookups. | Cache the reference once or supply it when wiring the scene. |
| 14 | `game/src/logic/maze_analyzer.gd:115–121` | Score settings accept invalid divisors. A `tortuosity_cap` of 1 produces division by zero for a straight route. | Validate score caps and weights when loading the configuration. |
| 15 | `game/tests/visual/play_check_maze_driver.gd:25,186,200` | The driver ignores directory and screenshot write errors. An unwritable destination can still produce the expected completion message. | Check every write result and exit unsuccessfully on error. |
| 16 | `_meta/decisions/ADR-0037-maze-styles.md:32–38,51–52` | The maze-style decision says hexagonal cells preserve the rules, then says they change what the player programs. `design/maze-research.md:85–86` repeats the older claim. | Apply the corrected distinction between relative rules, world representation and controls consistently. |

## Core rules and verification

- **Determinism.** The core boundary check passed. Both new random generators receive explicit seeds before drawing. Finding 5 affects displayed memory, not simulation outcomes.
- **Privacy.** Checked all 31 changed audit files for prohibited media and location information. Found no violation. The new telemetry fields contain maze parameters.
- **Independent review.** `_meta/plans/bootstrap.md:365–366` explicitly defers the capabilities roadmap's design review. Complete that review before closing the design batch under core rule 12.
- **Passed.** All 78 non-audit changed files matched the supplied snapshot hashes. Formatting passed across 80 files. All five Python regression tests passed.
- **Unverified.** Godot tests, live rendering and deliberate-break checks require writes. I did not run them. The display findings follow from static inspection and projection calculations.

No files changed. No delegation or web access.