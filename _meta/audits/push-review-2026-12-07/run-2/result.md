**Hold the push.** Five of the six original findings are fixed. The next-maze test is only partly fixed. The first change I’d make is to let Esc stop a Repeat started from the editor.

### Findings, ranked by severity

1. **P2 · Esc cannot stop a Repeat started in edit mode.** Enable a rule, set Repeat ×20, stay in the editor, and click Go. Pressing Esc during pass 1 skips the stop handler. Clicking Go again also queues work that Esc cannot clear. Handle Esc during playback before checking edit mode, and test this path through the Go button. [game_root.gd:503](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:503>)

2. **P2 · Clearing the rule book between passes causes a script error.** `set_rules(null)` is a documented operation. Call it after pass 1 of Repeat ×3. `has_passes_left()` still returns true, and the next pass calls `get_rules()` on null after recording a false pass start. End the active Repeat when replacing or clearing its book. [manual_play.gd:57](</home/boris/claude_projects/Nili game/game/src/logic/manual_play.gd:57>) · [manual_play.gd:103](</home/boris/claude_projects/Nili game/game/src/logic/manual_play.gd:103>)

3. **P2 · An empty Repeat finishes before any pass can be seen or stopped.** Leave all starter rules off, add Repeat ×20, and press Go at normal speed. Each pass contains only `pass_started`, which skips the playback delay. All 20 labels are set and cleared in one frame. Give an otherwise empty pass one playback step, and test that Esc during that step prevents pass 2. [game_root.gd:222](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:222>)

4. **P2 · The next-maze test still accepts the first maze.** Removing `_initialize_world()` from the Next handler leaves the first maze on screen, but the index reaches `1` and the overlay closes. Both assertions pass. Check the loaded level and the generated world. For the current campaign, the second grid is 31 × 19 tiles and the first is 21 × 13. [test_game_root_scene.gd:444](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:444>)

5. **P3 · The Repeat display misses the countdown described in the curriculum.** During Repeat ×4, Pictures counts up from “pass 1 of 4.” Switching to Code hides progress altogether. Show the remaining count in both views while keeping `range(4)` fixed. [rule_panel.gd:455](</home/boris/claude_projects/Nili game/game/src/views/ui/rule_panel.gd:455>) · [curriculum.md:50](</home/boris/claude_projects/Nili game/design/curriculum.md:50>)

6. **P3 · The playback test counts core events without checking what the player sees.** Skipping the visible checks and moves on pass 3 still leaves three `pass_started` events and the expected final label. Use a timed corridor run and assert the visible pass number, hero tile, and move log for each pass. [test_game_root_scene.gd:386](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:386>)

7. **P3 · The Repeat control tests bypass the buttons.** Disconnecting `+ Repeat` leaves both the unit test and visual driver passing because they call `set_repeat()` directly. Click the actual controls and check the sequence from no card to ×2, ×3, ×2, then no card after Remove. [test_rules.gd:612](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:612>) · [play_check_editor_driver.gd:57](</home/boris/claude_projects/Nili game/game/tests/visual/play_check_editor_driver.gd:57>)

### Original six findings

| Run 1 | Verdict | Evidence |
|---|---|---|
| 1. Held Space refills the queue after Esc | **Fixed** | Esc stops the hold before the empty-queue check. The test advances another second with Space still held. [game_root.gd:544](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:544>) |
| 2. Disabled rules hide forbidden edits | **Fixed** | The test now compares each condition, action, and switch in order, plus the Repeat count. [test_rules.gd:473](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:473>) |
| 3. Enter can replay the same maze unnoticed | **Partial** | The campaign fixture catches Enter calling Restart. Finding 4 above shows the remaining gap. [test_game_root_scene.gd:434](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:434>) |
| 4. Arrow tests bypass keyboard handling | **Fixed** | The focused list receives key events through the viewport. Selection is checked after every key. [test_game_root_scene.gd:460](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:460>) |
| 5. Reordering tests accept a swap | **Fixed** | Both move directions and the drag test now assert the complete order. [test_rules.gd:400](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:400>) · [test_rules.gd:462](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:462>) |
| 6. Tray, tap, and drag lack visual checks | **Fixed** | The procedure names the expected result for each gesture, and the dated record covers all three. [play-check-editor.md:38](</home/boris/claude_projects/Nili game/game/tests/visual/play-check-editor.md:38>) · [visual record:14](</home/boris/claude_projects/Nili game/game/tests/visual/records/2026-12-07-editor.md:14>) |

**Core rules and verification.** The deterministic-core check passed. I found no child-privacy violation or clock-dependent simulation change in the reviewed commits. Both supplied patches matched the commit diff for their paths. The full Godot suite, GUI playback, and deliberate-break runs remain **unverified in this review** because they write files.