**Hold the push.** I found 13 issues. The first three can lose a saved program or load the wrong one.

1. **Saved programs.** Reject damaged saves and protect the last good copy. Otherwise a full disk can erase a working program.
2. **Run logs.** Prevent overwrites, limit storage and report failed writes. Otherwise a copied run ID may point to nothing.
3. **Tests.** Check actual events, saved fields and the 500-round limit. The current tests can pass with those features broken.
4. **Engineering and records.** Restore type checks and correct the push range. It currently excludes one of the 19 local commits.

## Findings, ranked by severity

| # | Severity | File and line | Problem and failing example | Recommended fix |
|---|---|---|---|---|
| 1 | High | `game/src/data/program_store.gd:41–45` | The save replaces the previous file without checking whether the write succeeded. A full disk can leave an empty or partial replacement. | Check the write result and flush for errors before renaming. Keep the previous file on failure. |
| 2 | High | `game/src/data/program_store.gd:73–89,96–97` | A damaged program can load successfully. `{"version":1,"rules":[]}` removes the starter rules. A repeat count of 99 silently becomes 20. Both loop modes can be set together. | Validate every required field, its type, the repeat range and the loop combination before restoring anything. |
| 3 | High | `game/src/data/program_store.gd:36–45,73–75`, `game/src/views/game_root.gd:929–930` | A newer save is rejected on launch but destroyed by the first edit. Opening a future version 2 program in this build and pressing `1` replaces it with version 1. | Preserve the unreadable original before allowing a replacement, or save the older build's edits separately. |
| 4 | Medium | `game/src/data/run_log.gd:35–41` | Eight hexadecimal characters can repeat. Two IDs beginning `3f2b8c1e` open the same file for writing and erase the earlier run. | Check for an existing file and retry with a fresh ID, with a bounded failure path. |
| 5 | Medium | `game/src/data/run_log.gd:37–42,68–76` | The lab displays an ID even when no log exists. An unwritable directory produces a debug message and a usable-looking Copy button. Later write failures also go unchecked. | Return a failure result, disable logging for that run and show that the log is unavailable. |
| 6 | Medium | `game/src/data/run_log.gd:34–42,54–76` | Storage grows without a limit. Every restart adds a file. Repeated Go presses and edits keep growing the active file. The 500-round limit only bounds one Go. | Set a configurable storage budget for completed logs and the active file. Preserve gameplay when the budget is exhausted. |
| 7 | Medium | `game/src/data/program_store.gd:36–45` | Two open games share `current.json.new`. One can truncate the other's pending save or rename it before the other finishes writing. | Give each writer a unique temporary file and make replacement safe between running instances. |
| 8 | Medium | `game/src/views/game_root.gd:709–715` | The run header omits the maze settings version. A change to the generator's candidate count can produce different walls from the same seed, size and difficulty. | Record `_maze_spec.generator_version` as `maze_version`, as telemetry already does. |
| 9 | Medium | `game/tests/integration/test_game_root_scene.gd:1544–1562` | The run-log test passes if every core event disappears. Remove `_run_log.record(events)` and the header, program and second file still satisfy its assertions. | Compare the exact ordered events, program contents and maze fields in both files. Check a rule edit and restart. |
| 10 | Medium | `game/tests/integration/test_game_root_scene.gd:998,1117–1126`, `game/tests/regression/test_hero_library_runs.gd:17` | Reverting the shipped limit to 30 still passes these checks. The scene checks only a positive limit or an injected limit of five. The stored cases use 30. | Keep the fixed cases and add a ring test using the shipped configuration, asserting exactly 500 passes and the stop event. |
| 11 | Medium | `game/tests/unit/test_program_store.gd:22–51` | The save test compares the writer with its own reader. Renaming `repeat` to `count` in both would pass while breaking existing version 1 files. The damaged-file cases also omit invalid loop fields. | Add a fixed valid version 1 file, assert the serialized keys and test malformed fields and failed writes. |
| 12 | Low | `game/src/data/run_log.gd:15,23`, `game/src/data/program_store.gd:26,84,93` | The new code departs from the project's static typing rule. For example, the ID provider accepts any object, including one without `next()`. | Type the provider and its fake, use typed collections and declare `Variant` explicitly at JSON boundaries. |
| 13 | Low | `_meta/session-state.md:23–30` | The proposed push range `093d301..HEAD` contains 18 commits. It excludes `093d301`, the session 6 handoff. The local branch is 19 commits ahead. | Use `origin/main..HEAD`, which includes all 19 commits against the recorded remote branch. |

## Core rules and verification

- **Determinism:** No new violation found. Random run IDs stay outside the simulation. The missing maze version affects later replay.
- **Telemetry and privacy:** No prohibited child recording, school, location or player-entered text found in the reviewed changes or the tracked review evidence checked for privacy.
- **Test isolation:** Every game-scene test and all four visual drivers redirect or disable the new stores. The dedicated persistence tests write to separate test directories.
- **Passed:** Both supplied patches match the six commits. The core boundary check, formatting check across 106 files, six Python tests and Git whitespace check passed.
- **Unverified:** The Godot suite, clipboard behaviour, disk-failure handling and concurrent saves. Running those checks would require writes. The reported 328 passing tests remain independently unverified.

I recommend fixing findings 1–3 before the push. The remaining findings can then be dispositioned by number. No files changed.