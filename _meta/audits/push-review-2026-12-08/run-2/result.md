**I recommend fixing the held-Space restart and mixed keyboard/mouse selection before pushing.** Eight original findings are fixed in the reviewed code. Findings 1 and 5 are partly fixed. I found no crash, deterministic-core violation, or disclosure of player information in the reviewed changes.

### Findings, highest severity first

1. **Medium · Holding Space defeats the round limit.** On the ring, hold Space through round 30. The game drops the queue, but the next key repeat starts another Go and clears the stop message. Stop the held-Space timer when the limit is reached. Test that the round count stays at 30 until a fresh press. [game_root.gd:293](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:293>)

2. **Medium · The map scrolls to the keyboard selection, but Shift-click loses it.** Step to line 34, then Shift-click line 36. Only line 36 is selected. The keyboard handler clears Godot’s current item, and scrolling leaves it unset. Call `set_current(_cursor)` followed by `ensure_current_is_visible()`. Test that lines 34–36 are selected and that stepping back up keeps the selected row visible. The current test checks only the downward scroll. [map_editor_panel.gd:128](</home/boris/claude_projects/Nili game/game/src/views/ui/map_editor_panel.gd:128>) · [scroll test:727](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:727>) · [Godot 4.7.2 selection handling](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/gui/item_list.cpp#L749-L767)

3. **Medium · The round-limit test still bypasses two connections it claims to cover.** Hard-code the scene limit to 30 or disconnect the Go button, and the test still passes. It compares against the shipped value of 30, sets the core directly to 5, then emits the panel signal. Supply a limit of 5 through scene configuration before startup, press the button, and assert five rounds and the exact note. [test_game_root_scene.gd:665](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:665>)

4. **Low · The no-rules hint can contradict the switches.** Press Go with all rules off, then press `1`. Rule 1 is on, but the panel still says “No rule is switched on.” Clear that hint when an edit enables a rule. [game_root.gd:202](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:202>) · [rule_panel.gd:393](</home/boris/claude_projects/Nili game/game/src/views/ui/rule_panel.gd:393>)

5. **Low · Dropping a queued Go erases the no-rules guidance.** With every rule off, start Repeat ×2 and press Go again during playback. The final note gives the dropped count but loses the instruction for switching on a rule. Keep both messages when both conditions apply. [game_root.gd:295](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:295>)

6. **Low · The Go-cell tests miss the original “nothing happened” case.** Marking a Go empty only when every rule is switched off would pass both new scene tests. An enabled rule that says “no” would leave a plain `# Go`. Add exact strip checks for an enabled rule that does nothing and for a Go that only adds chalk. [test_game_root_scene.gd:598](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:598>)

7. **Low · The editor playback test can pass with the wrong card marked.** It accepts any badge and any `# left:` text. Removing the pointer or the `# skipped` preview would leave it green. Run an `if`/`elif` chain under “Until stuck” and assert the skipped card, its pointer, its preview comment, and the round number. [test_game_root_scene.gd:694](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:694>)

8. **Low · The flipped-card test supplies the state the panel must supply.** Removing the panel’s `in_chain` assignment would put `if` back on the displayed card while the test still passes. Flip the second card built by the panel and compare its first line with the Code view. [test_rules.gd:909](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:909>)

9. **Low · The telemetry writer trusts rule names despite its fixed-list requirement.** A caller can assign `rule.action = "sample text"` after construction, and `record_rules()` will write that text. The current player controls supply fixed choices. Validate both names against `Rule.CONDITIONS` and `Rule.ACTIONS` before writing, and test that an invalid event is dropped. [telemetry_sink.gd:131](</home/boris/claude_projects/Nili game/game/src/data/telemetry_sink.gd:131>) · [telemetry requirement](</home/boris/claude_projects/Nili game/design/telemetry.md:35>)

### Disposition of all ten original findings

| Original finding | Verdict | Evidence from the follow-up |
|---|---|---|
| 1. Queued Go hides the limit note | **Partial** | A second tap is dropped. Held Space restarts the run. |
| 2. Flipped card says `if` instead of `elif` | **Fixed** | The panel passes chain membership to the shared formatter. |
| 3. Editor hides playback feedback | **Fixed** | Edit cards receive the badge and pointer. The preview receives the checks and loop count. |
| 4. Telemetry loses chain and loop changes | **Fixed** | The event includes effective chain flags, loop kind, and repeat count. |
| 5. Limit test bypasses scene wiring | **Partial** | The ring exercises five real rounds. The button and nondefault configuration paths remain untested. |
| 6. Disabled rule shows “otherwise” | **Fixed** | Disabling the rule hides its tag and preserves its switch for re-enabling. |
| 7. Ordinary Go reports the wrong stuck state | **Fixed** | A completed pass is tracked independently of the loop counter. Restart clears it. |
| 8. Lock test misses “Until stuck” | **Fixed** | The test calls the setter while locked and compares its value afterward. |
| 9. Chain test checks only one skip | **Fixed** | The test requires skips for rules 2 and 3, then a check of rule 4. |
| 10. Plan says one match per pass | **Fixed** | The plan says “per chain” and marks the old wording superseded. |

The core-boundary check passed. The formatter found all 53 scripts clean. The full Godot suite and visual playback remain **unverified in this read-only review** because their runners write caches, test output, or screenshots.