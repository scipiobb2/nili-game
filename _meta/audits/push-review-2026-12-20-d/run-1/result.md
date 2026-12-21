**Hold the push.** I found two high-priority gameplay bugs, four more correctness and governance issues, and seven gaps in the checks.

1. **High — Esc leaves the hero’s reach locked.** The lamp can show an exit the hero cannot see. Fix the stopped state.
2. **High — New maze loses the Test tab’s reach.** A reach of 5 becomes 2. Preserve it in the new header.
3. **Medium — Python accepts a negative reach.** It reveals the entire maze. Reject invalid values.
4. **Medium — The driver check can pass after a crash.** Preserve Godot’s exit status.
5. **Medium — A pending program name can survive Save as new.** Restore the identity-change check.
6. **Medium — The previous push broke the independent review rule.** Require review of the final commit.
7–13. **Test and engineering gaps.** Strengthen the checks before relying on them.

### Findings, ranked by severity

#### High

**1. Esc leaves the hero’s reach locked**

`game/src/logic/manual_play.gd:183–184,348–351` and `game/src/views/game_root.gd:1149–1156`

`stop_repeat()` sets `_stopped` but leaves `_go_running` true. The lab changes its drawing before the core accepts the new reach.

- **Example:** Stop a repeating Go with Esc. After playback finishes, change reach from 2 to 5. The board lights five steps, but the hero still knows two. No reach-change event is recorded.
- **Fix:** Clear `_go_running` when stopping the repeat. Test the board, core and log after Esc.

**2. New maze loses the Test tab’s reach**

`game/src/views/game_root.gd:981–989` and `game/src/views/ui/editor/test_maze.gd:185,341`

The header built for a fresh test maze omits `reach`, so the test silently uses the default.

- **Example:** Choose reach 5, open Test, then press New maze. The test hero uses reach 2. Its log also omits the starting reach.
- **Fix:** Build both headers through one method that includes the selected reach. Test with a non-default value.

#### Medium

**3. A negative reach reveals the whole maze in Python**

`game/hero_library/hero_body.py:103–118,170,189–195`

The search stops only when a distance equals the reach. Walking distances never equal a negative number.

- **Example:** I reproduced this in both Python libraries. On `S...G`, reach 1 hides the exit. `set_reach(-1)` makes `exit_known()` true.
- **Fix:** Reject negative reach values before changing state, both at construction and in `set_reach()`.

**4. The play-check driver check accepts a failed execution**

`game/run_tests.sh:53–57`

`|| true` discards the exit status. Only two error messages cause failure.

- **Example:** I ran the exact check with a fake Godot command. Exit 137 with `Killed` passed. Exit 1 with `SCRIPT ERROR: Compile Error` also passed.
- **Fix:** Fail on an unsuccessful execution or a script error, and print the captured diagnostic.

**5. Save as new leaves the old name field open**

`game/src/views/ui/editor/editor_screen.gd:291–304,1016–1019,1050–1055`

The replacement signal handles loads and undo, but the removed identity check also handled changes made by `mark_saved()`.

- **Example:** Start renaming Fox in the top bar. Open Programs and save a new copy as Owl. The pending Fox rename stays open until submission rejects it.
- **Fix:** Keep the replacement signal and cancel pending naming whenever the saved program identifier changes.

**6. The previous push included unreviewed changes**

`_meta/session-state.md:18–20` and `_meta/core-rules.md:55–58`

The session record says the final fixes were unreviewed. Local `origin/main` contains those fixes, commit `ace0a22`.

- **Example:** The driver check in finding 4 reached the remote before its independent review.
- **Fix:** Require the reviewed commit to match the commit being pushed. Review any later fixes before pushing.

### Tests that assert too little

**7. Medium — The Python comparison checks reported changes, not retained knowledge.**

`game/tests/regression/test_hero_library.py:41–58,71–75`

- **Example:** I made an in-memory version that forgets all walls upon reaching the goal. All 38 cases still matched in each library.
- **Fix:** Compare the actual `knows()` map against the expected accumulated tiles after every map-changing event, as required by `design/exploring-in-the-dark.md:68–73`.

**8. Medium — No stored Python case requires respecting chalk on the route.**

`game/tests/regression/hero_library/cases.json:340–369`

- **Example:** Both libraries matched all 38 runs with `is_chalked_tile()` deliberately returning false. On `S.G`, that broken version walks onto a chalked middle tile.
- **Fix:** Add stored cases with a blocked shortest route, an available detour and no available route.

**9. Medium — The known-route test never gives the hero a known exit with an unknown shortcut.**

`game/tests/unit/test_exit_known.gd:84–89`

- **Example:** A broken route finder could check whether the exit is known, then search the entire real maze. This test would pass because the exit itself is unknown.
- **Fix:** Give the hero a known long route and an undiscovered shorter route. Assert the first step follows the long one.

**10. Medium — The log-header test derives its expectation from production code.**

`game/tests/integration/test_editor_screen.gd:690–699` and `game/tests/integration/test_game_root_scene.gd:1513–1517`

- **Example:** Remove `reach` from `_run_header()`. The editor test loses it from both sides of the comparison. The main log test never checks it.
- **Fix:** Assert the exact header keys and independently chosen reach, including after New maze and Restart.

**11. Medium — The board test cannot detect early revelation.**

`game/tests/integration/test_game_root_scene.gd:297–316`

- **Example:** Show the entire pass’s final map before its first move. The zero-duration, single-move test still ends with the expected map.
- **Fix:** Run a timed two-move pass. Assert a tile discovered by the second move stays hidden during the first.

**12. Low — The goal-order test never exercises growth on the final move.**

`game/tests/unit/test_hero_map.gd:107–118`

- **Example:** Moving `goal_reached` before the final `map_grew` would pass because the fixture learns nothing on its last step.
- **Fix:** Use `S.G.` with reach 1. Assert the final events are `move`, `map_grew`, `goal_reached`, in that order.

### Engineering drift

**13. Low — New arrays lack element types.**

`game/src/entities/run_event.gd:189`, `game/tests/unit/test_hero_map.gd:53,68`, `game/tests/unit/test_exit_known.gd:107` and `game/tests/integration/test_game_root_scene.gd:269,280`

- **Example:** `var listed := []` accepts a string alongside the tile dictionaries. The engineering standard requires typed arrays.
- **Fix:** Declare the corresponding `Array[Dictionary]`, `Array[String]` and `Array[Vector2i]` types.

### Verification

- All seven supplied snapshots read. All 63 changed file hashes matched their snapshot versions.
- Core boundary check passed. All six Python tests passed, covering 38 stored runs per library.
- **Privacy:** No violation found in the changed files or the 43 changed audit files.
- **Determinism:** No clock or unseeded randomness found in the core. Findings 1 and 2 compromise agreement between the displayed game, simulation and replay inputs.
- **Unverified:** The full Godot suite and visual checks require writes. I did not run them under the read-only instruction. Remote visibility was also unverified.

No files changed.