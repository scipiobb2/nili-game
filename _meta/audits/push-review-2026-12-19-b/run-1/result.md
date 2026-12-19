**Recommendation: hold the push.** I found 10 correctness issues, six weak tests and three engineering or documentation issues.

1. **Saved progress.** Opening an older build can erase a newer save. Fix before pushing.
2. **Board playback.** A bump leaves the nose pointing the wrong way. Restarting can leave a spinner behind. Fix both.
3. **Editor.** Undo, unfinished rules and the number picker can show stale state. Fix before the next playtest.
4. **Tests.** Six deliberately broken Python variants passed all six Python tests. Strengthen the stored cases.
5. **Core rules.** I found no determinism or player privacy breach in the reviewed changes.

## Correctness

### High

**1. Opening the game can overwrite an unsupported save.**  
`game/src/data/progress_store.gd:30–38, 99–102`

- `_read()` returns the same empty dictionary for a missing file and an unknown version. Startup immediately writes a replacement.
- Example: open `{"version":3,"honey":50}` in this build. It replaces the save with version 2 and zero honey before the player acts.
- **Fix:** distinguish missing, invalid and unsupported saves. Automatically create or migrate only known formats.

**2. A manual bump leaves the hero facing the wrong way on screen.**  
`game/src/views/game_root.gd:269–277`

- The core changes facing on every attempt. The blocked branch returns before updating the view.
- Example: start facing right and press Up into a wall. The nose still points right, but `wall_ahead()` checks up.
- **Fix:** update the drawn facing immediately after `try_move()`, before either result branch.

### Medium

**3. Restarting during a roll leaves the coin or spinner visible.**  
`game/src/views/game_root.gd:425–430, 467–476`

- Cancelling playback returns before `hide_roll()`. `_stop_pass()` does not hide it either.
- Example: press R while a spinner shows. The old result follows the hero back to the start.
- **Fix:** call `chance_view.hide_roll()` in `_stop_pass()`.

**4. The normal game ignores the configured undo limit.**  
`game/src/views/game_root.gd:132–140, 173–175, 835–836`

- The panel reads the configuration before the default resource has loaded.
- Example: change `program.tres` to `undo_limit = 5`. The normal scene still keeps 20 edits.
- **Fix:** load the program configuration before building the panel.

**5. An unfinished rule loses its status in Play.**  
`game/src/views/ui/rule_panel.gd:830, 849, 898–901`  
`game/src/entities/rule_book.gd:197–199`

- Only the edit row supplies the “not finished” badge. Code also says no rules are on when unfinished rules are switched on.
- Example: add a When card to the new-rule slot, then press Done. The badge disappears despite the switch remaining on.
- **Fix:** use `_check_for()` in both rows and distinguish no runnable rules from all switches being off.

**6. The unfinished-rule hint can name a deleted rule.**  
`game/src/views/game_root.gd:870–877`

- The hint clears only when a runnable rule exists.
- Example: leave rule 4 unfinished with rules 1–3 off. Press Go, then delete rule 4. The note still asks for rule 4 to be finished.
- **Fix:** recompute or clear the no-run hint after every program edit.

**7. A rejected move changes which rule is selected.**  
`game/src/views/ui/rule_panel.gd:445–454, 506–509`

- `move_rule()` changes `_selected` before checking the playback lock.
- Example: select rule 1, start Go, then tap Down during playback. The rules stay put but selection moves to rule 2. The next bin tap can delete the wrong rule.
- **Fix:** change the selection inside the accepted edit.

**8. Undo leaves the number picker showing the previous count.**  
`game/src/views/ui/rule_panel.gd:459–464, 915–919`  
`game/src/views/ui/value_chip.gd:30–34`

- Undo updates the chip without updating an open picker.
- Example: change Repeat from 2 to 7, reopen the picker and press Ctrl+Z. The chip reads 2 while the picker still marks 7.
- **Fix:** close or refresh the picker on undo. Close it when leaving Edit too.

**9. Two open games can overwrite each other's seen-card lists.**  
`game/src/data/progress_store.gd:52–55, 70–76`

- Each save rereads honey but writes its own older copy of the seen cards.
- Example: game A opens the new Chance drawer. Game B then earns honey. On reopening, A's newly seen card is marked new again.
- **Fix:** merge the current saved list before ordinary writes, keeping reset as an explicit replacement.

**10. A blocked Step returns one move.**  
`game/src/logic/manual_play.gd:195–200`

- `moves` increases before the result is checked, although `run_rules()` promises the number of moves made.
- Example: `wall_ahead → step` against a wall returns 1 while the hero stays put and `is_stuck()` returns true.
- **Fix:** increment `moves` inside `result.is_moved()`. Keep the bump event.

## Tests that assert too little

I ran six deliberately broken Python variants in memory. **Every variant passed all six Python tests.** No files were changed.

### Medium

**11. Two facing cards have no stored Python case.**  
`game/tests/regression/hero_library/cases.json:188–204`

- Making `turn_left()` turn right, or making `wall_right()` always return false, passes.
- Example: facing right in a corridor, a left turn should face up.
- **Fix:** add cases exercising both cards and check catalogue coverage automatically.

**12. The bump test cannot detect an extra visit.**  
`game/tests/unit/test_breadcrumbs.gd:29–36`  
`game/tests/regression/hero_library/cases.json:161–167`

- The unit test checks distinct tiles. The Python case walks away before asking about the bumped tile.
- Example: incrementing the current tile's visit count on every bump passes.
- **Fix:** bump at the start, immediately run `been_here → chalk_here`, and assert no chalk.

**13. The dice tests miss two ways to break replay agreement.**  
`game/tests/unit/test_random_choice.gd:124–134`  
`game/tests/regression/hero_library/cases.json:122–149`

- Consuming a hidden roll on a single-way move passes. Replacing Python's seed 0 with seed 7 also passes.
- Example: seed 0 produces two-sided rolls `1, 0`. Seed 7 produces `1, 1`.
- **Fix:** add a seed-0 walk with a forced corridor followed by multiple crossroads. Assert the exact picks.

**14. The exit test lets a broken sensor pass.**  
`game/tests/regression/hero_library/cases.json:179–185`

- Making `exit_next_to_me()` always return true passes because `step_to_exit()` independently checks for an exit.
- Example: on `S...G`, a false positive still produces no movement.
- **Fix:** pair the sensor with `chalk_here()` so a false positive leaves a visible effect.

**15. The undo test checks only the final program.**  
`game/tests/unit/test_rule_editor.gd:356–372`

- Eight undo operations can restore incorrect intermediate programs and still return to the starting program.
- Example: undoing a deletion could restore the rule without its Otherwise setting. Later undos hide the error.
- **Fix:** capture the expected program before each edit and compare after each undo.

**16. The Go queue has no test for the new progress rules.**  
`game/tests/integration/test_game_root_scene.gd:293–306`  
`game/tests/unit/test_facing.gd:84–109`

- The facing test covers the core loop. The queue test covers a rule that says no.
- Example: removing the turn increment at `game_root.gd:390` would drop queued Gos after a turn.
- **Fix:** add timed scene cases proving a turn retains queued Gos and a bump drops them.

### Low

**17. The card-box tests can accept wrong words, order and widths.**  
`game/tests/unit/test_rule_editor.gd:142–152, 158–173, 449–462`

- The words test accepts any vocabulary word. The order test largely compares the catalogue with itself. The width test measures the whole card.
- Example: swapping “turn left” and “turn right” passes. Removing the arrow-tip allowance can also pass while clipping code.
- **Fix:** compare words by card key, pin section order independently and measure the actual text rectangle.

## Engineering and documentation drift

### Medium

**18. The facing decision contradicts itself on chalk.**  
`_meta/decisions/ADR-0042-facing-and-turns.md:20–27`

- Point 3 says Step bumps against chalk. Point 5 says Step crosses chalk.
- Example: chalk the start, move right, turn twice and step back. Both Python levels cross the chalk. The Godot movement code agrees.
- **Fix:** keep point 5 and remove chalk from point 3. Add that sequence to the stored cases.

### Low

**19. The visual procedures describe superseded controls and card positions.**  
`game/tests/visual/game-screen-map.md:17`  
`game/tests/visual/play-check-editor.md:51–54`  
`game/tests/visual/play-check-random.md:34`

- The map still names minus and plus buttons. The editor procedure expects two Move cards. The random procedure puts the exit card third.
- Example: the current catalogue has six Move cards, with Step third and Step to the exit sixth.
- **Fix:** update the procedures against the current catalogue and count picker before the next recorded run.

**20. New code leaves avoidable untyped arrays.**  
`game/src/entities/run_event.gd:142`  
`game/src/views/ui/number_picker.gd:61`  
`game/src/views/ui/rule_panel.gd:601`

- These arrays have known element types but lose the static checks required by the engineering standard.
- Example: the roll's direction names can accept a number without an array type error.
- **Fix:** use `Array[String]` for names and held-card data, and `Array[int]` for picker values.

## Verification

- Read all nine supplied snapshots. All 90 changed files matched the reviewed commit's file hashes.
- The core boundary check passed. All six Python tests passed against 21 stored runs.
- The dice algorithm, way order, facing calculations and progress rules agree by inspection across both implementations.
- I found no prohibited child recording, school or location in the changed material or tracked review evidence.
- **Unverified:** the Godot suite, formatting check and live visual behaviour. The normal suite creates an import cache and temporary files, which this read-only review prohibits.

No files changed. No web access or delegation used.