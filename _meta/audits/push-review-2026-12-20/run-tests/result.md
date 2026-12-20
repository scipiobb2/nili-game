**Hold the push.** I found two gameplay bugs and ten gaps in the tests and records. The numbered findings include the fixes.

## High severity

1. **Esc can miss a running test.** `game/tests/integration/test_editor_screen.gd:351` and `game/src/logic/manual_play.gd:116–119`. A completed Go remains marked as running internally. Finish a one-block Go, add another block, start Test and press Esc. The real maze claims the new block is pending and consumes Esc first. **Fix:** mark Go complete when its last pass ends and test this sequence.

2. **Old test results appear on edited rules.** `game/tests/integration/test_editor_screen.gd:319–348` and `game/src/views/ui/editor/editor_screen.gd:251–254,505–506`. The screen clears its results only when another test starts. Run a rule that says “yes”, then replace it with a different rule. The new rule inherits “yes” without running. **Fix:** clear results on edits, loads, restarts and maze changes. Assert each transition.

3. **The determinism test can miss shared dice.** `game/tests/integration/test_editor_screen.gd:295–343`. The demo starts with three open directions. I verified that seed 0 produces rolls `1, 1, 2`. Consuming one real roll during Test still gives the same next move as the untouched game. **Fix:** use seed 1, whose first two rolls are `0, 1`, and compare several rolls.

4. **The isolation test cannot detect unwanted recording.** `game/tests/integration/test_editor_screen.gd:23–25,295–343`. Telemetry and run logging are disabled. A Test move forwarded to both would escape detection. Neither program marks chalk, so clearing real chalk also passes. **Fix:** use isolated recording destinations, start with real chalk and crumbs, and compare all records and state before and after Test.

## Medium severity

5. **The save protection test compares a file with itself.** `game/tests/unit/test_program_library.gd:60–61`. Corrupting Owl's action while preserving its condition passes both assertions. **Fix:** capture Owl before the refused save and compare the complete reloaded program against that copy.

6. **The undo limit test accepts too little history.** `game/tests/integration/test_game_root_scene.gd:352–356`. A limit of one passes the test configured for three because failed undo calls are ignored. **Fix:** require three successful undos restoring counts 5, 4 and 3, then reject a fourth.

7. **Undo coverage was reduced.** `game/tests/unit/test_program_editor.gd:129–148`. The previous test compared the whole program after every undo. Its replacement misses incorrect rule order and does not exercise moving a block. **Fix:** restore the per-edit comparison using `ProgramEditor`, including block moves and rule removal.

8. **The tab-return test operates on a closed editor.** `game/tests/integration/test_editor_screen.gd:330–348`. After Done, the test emits signals on hidden cards. It can pass when the player cannot return to Test after editing. **Fix:** perform an actual edit before Done and assert the tab and test hero position remain visible and unchanged.

9. **The target-size test misses controls.** `game/tests/integration/test_editor_screen.gd:142–157`. Count buttons are checked only for width. A 52 × 25 button passes the stated 44 × 44 minimum. The slot, explanation and saved-program controls are omitted. **Fix:** check both dimensions of every interactive control against the design minimum.

10. **The visual procedure has contradictory pass conditions.** `game/tests/visual/play-check-editor.md:31,63,78`. The printed order puts chalk on rule 2 after dragging, but shot 04 requires a U-turn there. Every shot also requires the speed row, which the editor covers. **Fix:** correct rule 2 to chalk and limit the speed-row requirement to maze shots.

## Low severity

11. **The screen map predates the new controls.** `game/tests/visual/game-screen-map.md:13,17,42–46`. It omits Test and Switch. Its only New maze entry describes a real attempt with telemetry, which would be wrong for Test. **Fix:** map both controls, their disabled states and their separate effects before rerunning the driver.

12. **New tests omit required return types.** `game/tests/unit/test_program_editor.gd:9,24` and `game/tests/integration/test_editor_screen.gd:11,47`. I counted 50 added test and setup signatures without explicit returns. **Fix:** add `-> void` and type the new collection variables where their element type is known.

## Verification

- Read all four supplied patches and the commit log through the snapshot tool.
- The deterministic-core boundary check passed. All six Python tests passed, covering 33 stored runs.
- No prohibited child recording or location information found in the reviewed changes or the 22 changed audit files. No confirmed violation of deterministic simulation.
- **Unverified:** the Godot suite and visual drivers. Both write files, which this read-only review forbids. The two gameplay bugs were traced through code, without a live reproduction.

No files changed.