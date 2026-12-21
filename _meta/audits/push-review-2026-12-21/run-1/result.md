1. **Medium — Version 1 replay.** Old settings can produce a version 2 maze. Default the new switch to `false` and keep it explicitly enabled in version 2.
2. **Medium — Untested tie-breaking.** Reversing the tie rule escapes the new assertions. Add a fixed example with two equally near dead ends.
3. **Low — Weak rollback test.** A different maze with 36 tiles behind the flag passes a test claiming 14. Pin the original maze.
4. **Low — Untyped test array.** Give the new failure list a declared element type.

**Recommendation:** Fix 1 and 2 before pushing. The other two can follow separately.

### Findings

| Severity | File and line | Problem and concrete example | Fix |
|---|---|---|---|
| Medium | `game/src/config/maze_config.gd:12,25` | Version 1 omits `easy_goal_at_dead_end`, so loading its settings under the new script defaults it to `true`. Seed `1455621676`, 10 × 6, difficulty 20 then produces different walls while reporting version 1. | Default the switch to `false`, retain `true` in `maze.tres`, and test loading version 1 settings. |
| Medium | `game/tests/unit/test_maze_difficulty.gd:92–94,102–112` | Changing `<` to `<=` in the goal selection reverses ties. At 15 × 9, seed 19, difficulty 0, it selects `(23,15)` instead of `(29,9)`. Both pass the dead-end checks. | Assert the exact goal `(29,9)` for this fixture. |
| Low | `game/tests/unit/test_maze_difficulty.gd:120–122` | The assertion accepts any positive count. Keeping the first candidate for the recorded seed gives 36 tiles behind the flag and still passes. | Compare the original walls and goal against a fixed version 1 fixture, including exactly 14 tiles behind the flag. |
| Low | `game/tests/unit/test_maze_difficulty.gd:104,111` | `var found := []` accepts arbitrary entries, including a string instead of the expected three values. This misses the engineering standard's typed-array requirement. | Declare `found: Array[Array] = []`, or collect typed diagnostic strings. |

### Verification

- **No crash, current-build determinism violation or player privacy breach found.** The replay issue concerns compatibility across versions.
- The snapshot matches commit `0ba770d` exactly. The core boundary, formatting and whitespace checks passed.
- An independent in-memory model matched all four stored maze examples and reproduced the recorded 173 of 200 affected mazes. Reversing ties changed nine of the 200 easy test cases without failing their applicable assertions.
- **Unverified:** The full Godot suite and visual check require file writes. The model also predicts an opening on the left of the flag for seed 4242, while `game/tests/visual/records/2026-12-20-dead-end-goal.md:12–13` says above. Recheck that screenshot before correcting the record.

No files changed.