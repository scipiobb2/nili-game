**Hold the push.** I found nine issues in the follow-up commit, including one confirmed Godot parse failure.

1. **High — Visual check cannot run.** Rename the duplicate variable.
2. **High — Undo can still save the wrong program.** Cancel pending naming on every successful undo.
3. **Medium — Restart can produce duplicate start events.** Discard pending events before resetting.
4. **Medium — Four tests still accept broken behaviour.** Strengthen their assertions.
5. **Low — Two engineering and documentation fixes remain incomplete.**

## High

### 1. The visual driver fails to parse

[play_check_editor_driver.gd:183](game/tests/visual/play_check_editor_driver.gd#L183)

The new `waited` declaration repeats the variable declared at line 53 in the same function.

- **Example.** Godot 4.7.2 confirmed `Parse Error: There is already a variable named "waited" declared in this scope.`
- **Fix.** Rename the second variable to `round_waited` throughout its loop.

### 2. Undo can still save another program under a pending name

[editor_screen.gd:292](game/src/views/ui/editor/editor_screen.gd#L292), [editor_screen.gd:949](game/src/views/ui/editor/editor_screen.gd#L949)

The cancellation and submission checks treat all unsaved programs as identical because their `saved_id` is empty.

- **Example.** Start with an unsaved program. Load Fox, remove its saved file, and start naming its remaining rules Bee. Undo the load and press Save. The original unsaved program becomes Bee.
- **Fix.** Cancel pending naming explicitly on successful undo and load, independently of the saved ID.

## Medium

### 3. Restart before Go puts two start events in one log

[test_maze.gd:218](game/src/views/ui/editor/test_maze.gd#L218), [test_maze.gd:316](game/src/views/ui/editor/test_maze.gd#L316)

The delayed log consumes every pending event, including starts from attempts abandoned before their first Go.

- **Example.** Open Test, press Restart, then Go. The new file contains `start`, `restart`, then the program. Pressing Restart twice adds another `restart`.
- **Fix.** Drain pending events before `_play.reset()` and test that the new log contains exactly one opening event.

### 4. The log test still accepts an incomplete maze header

[test_editor_screen.gd:638–664](game/tests/integration/test_editor_screen.gd#L638)

The test uses a hand-made maze and checks only context, level ID and run ID.

- **Example.** Remove the seed, dimensions, difficulty and generator version from the test header. Every new assertion still passes.
- **Fix.** Use a generated maze and compare every replay field against its actual specification.

### 5. The telemetry test accepts a missing sink

[test_editor_screen.gd:516–534](game/tests/integration/test_editor_screen.gd#L516)

The test compares an empty baseline with an empty result without proving that the sink records play.

- **Example.** Remove the new `TelemetrySink.new(...)` assignment. Both reads return empty arrays and the assertion still passes.
- **Fix.** Record a real maze start through the isolated sink and assert its presence before opening Test.

### 6. Step can pass with disabled buttons and stale checks

[test_editor_screen.gd:602–609](game/tests/integration/test_editor_screen.gd#L602)

Directly emitting `pressed` bypasses the button's disabled state, and checking for any yes accepts the previous round's result.

- **Example.** Disable Step permanently or suppress all card updates during round two. The test can still pass.
- **Fix.** Assert each button is enabled before pressing it and compare each round's complete card results against its events.

### 7. The naming test misses the close fix

[test_editor_screen.gd:685–710](game/tests/integration/test_editor_screen.gd#L685)

The new test never closes and reopens the editor with a pending name.

- **Example.** Remove `_top_naming = false` from `close()` at [editor_screen.gd:209](game/src/views/ui/editor/editor_screen.gd#L209). The test still passes.
- **Fix.** Start naming Fox, press Done, reopen the editor and assert the field is closed and Fox unchanged.

## Low

### 8. New arrays remain untyped

[test_editor_screen.gd:545–556](game/tests/integration/test_editor_screen.gd#L545), [test_editor_screen.gd:667](game/tests/integration/test_editor_screen.gd#L667)

The check-name helper is fixed, but `runs`, `lines`, `rolls` and `expected` still lack element types.

- **Example.** `expected.append(42)` remains valid despite the expected log containing only strings.
- **Fix.** Use `Array[String]` for line collections and `Array[Array]` for the collection of runs.

### 9. The behaviour map still conflates the two New maze buttons

[game-screen-map.md:46](game/tests/visual/game-screen-map.md#L46)

The updated screen description distinguishes the controls, but the behaviour section still gives one unqualified New maze entry.

- **Example.** Following that entry for Test's New maze incorrectly predicts a `level_start` telemetry event.
- **Fix.** Give the maze lab and Test separate behaviour entries, including their recording effects.

## Verification

- Both supplied snapshots read. The patch exactly matches commit `20ae2be`, the follow-up fixes.
- Godot parsed the other six changed scripts successfully.
- Core boundary check passed.
- Full suite, visual playback and deliberate regression runs remain **unverified** because they require writes. Findings 2–9 follow from code inspection.

No files changed.