**Hold the design close.** I found three high-severity gaps that could affect a real attempt or lose edits.

1. **Isolate Test completely.** Pressing R can restart the real maze. Block real-maze input while the editor is open.
2. **Use one undo history.** Switching programs and toggling a rule currently follow different paths. Route both through the editor.
3. **Separate test events.** A test win could contaminate the real attempt's records. Give Test its own event handling and log.

The remaining findings cover conflicting records, controls and acceptance checks.

**Review coverage.** I read the three available snapshots and checked the other decision and design records. The review tool rejected the snapshot of ADR-0032, the Workshop and Code pointer decision. I checked its original committed text. **The new banner remains unverified.** The working code changed during review. Code references below describe the versions inspected.

## High severity

### 1. Real-maze input remains active behind the editor

`design/rule-editor.md:523–525`, `game/src/views/game_root.gd:278–285,499–500,805–814`, `game/src/views/input/manual_input_adapter.gd:42–52,64–68`

The design promises that “the maze's attempt, hero, chalk and dice are left as they were.” The existing movement, restart and maze-lab handlers do not enforce that promise.

- **Example.** Open Test halfway through a maze and press R. The existing handler calls `_reset_run()` on the real attempt. Holding an arrow before opening the editor can also continue moving the real hero.
- **Fix.** Block real-maze movement, restart and lab controls while editing. Clear held inputs on entry and test these paths.

### 2. Panel switches and rule toggles do not share undo

`design/rule-editor.md:174–175,502–504,542–546`, `game/src/views/ui/rule_panel.gd:290–293,438–447`, `game/src/logic/program_editor.gd:183–187,345–355`

The design says “Switching a rule on or off is an edit too” and “Every program edit is undoable.” The panel changes the rule directly without recording history.

- **Example.** Switch from Fox to Owl, press 1 to disable Owl's first rule, then undo. Undo restores Fox and skips the toggle.
- **Fix.** Route panel toggles and keys 1–9 through `ProgramEditor.toggle()`. Test that two undo presses restore Owl, then Fox.

### 3. Test events could enter the real attempt

`design/rule-editor.md:531–532`, `design/telemetry.md:81–84,92,135`, `game/src/views/game_root.gd:690–710`, `game/src/data/telemetry_sink.gd:120–138`

The new design says “A test run is not a telemetry attempt.” The telemetry specification still says “Every move a rule makes during a Go” produces an `auto_move` event.

The exception is missing from the document that owns the event list.

- **Example.** Forwarding Test's goal event through the existing telemetry service marks the real attempt won. Forwarding its start creates another attempt.
- **Fix.** Define the exception in `design/telemetry.md`. Keep Test execution events entirely separate, retain normal program-edit telemetry and verify both with a recording fake.

## Medium severity

### 4. Two accepted layout decisions disagree

`_meta/decisions/ADR-0045-one-layout-test-tab-program-on-the-panel.md:12–14,47–48`, `_meta/decisions/ADR-0016-three-program-layouts.md:10–15`

The new layout decision says “One layout: Column.” The earlier three-layout decision says “The player switches between them at any time; the maze can be run in all three.”

The new decision supersedes the first Workshop implementation but leaves the original three-layout decision active.

- **Example.** A builder implementing Mini later could restore Workshop to satisfy the earlier decision.
- **Fix.** Mark the three-layout decision partly superseded. Retain Column, the later Mini block and the pointer requirement.

### 5. The editor still has two definitions of its idle state

`design/rule-editor.md:302–313,345–347,516–519`

The earlier screen description says “With nothing selected, the right side shows the help line and the code.” The new section says “it comes back to the tab last shown.”

The earlier description also says “in both layouts” and “The maze is not shown.”

- **Example.** Select Test, change a rule, then release the selection. One instruction returns to Code and the other returns to Test.
- **Fix.** Update the screen table and selection rules to describe the remembered tab, the Test exception and the single layout.

### 6. The test hero's starting state and lifetime are unspecified

`design/rule-editor.md:516–525`, `game/src/logic/manual_play.gd:57–69,324–331,355–359`

The design identifies the maze but leaves open which point in the attempt Test starts from and when that state resets.

- **Example.** The real hero has reached a crossroads and used three random rolls. Testing from that tile and testing from the start can produce different results.
- **Fix.** Start a fresh test attempt from the same seed. Keep it across edits and tab changes, discard it on Done, and reset all state on Restart.

### 7. Test playback leaves several controls undefined

`design/rule-editor.md:420–425,495–498,526–530`, `_meta/decisions/ADR-0021-go-queue-and-first-repeat-card.md:16–18,51–58`

The Test design says “Go runs the current program once, as Go does on the maze.” The existing Go queue decision says “Pressing Space while a pass plays back adds a Go to the queue.”

The design leaves the queue, held Space and navigation during playback open.

- **Example.** Start Repeat ×20, press Space twice, then press Done during pass three. The builder must decide what continues running.
- **Fix.** Give Test its own Go queue with the existing Esc rules. Disable Done, tab changes, Programs and maze replacement during playback.

### 8. Restart and New maze lack rules for some supported levels

`design/rule-editor.md:520–522`, `game/src/data/level_data.gd:44–64`, `game/src/views/ui/maze_lab.gd:151–155`

The design promises a fresh random maze of the same size, but a fixed-seed level ignores a replacement seed and a hand-made level has no generated-maze size.

- **Example.** `game/src/data/levels/demo_level.tres:7–11` defines a hand-made 6×5 board. Its generated-maze dimensions are zero.
- **Fix.** Keep the effective size and difficulty for generated mazes, draw an independent seed, and disable New maze for hand-made levels until a conversion is defined.

### 9. Test logs can lose the information needed for replay

`design/rule-editor.md:531–532`, `design/telemetry.md:159–165`, `game/src/data/run_log.gd:45–70,105–120`

The new specification uses `editor_test` as the level identifier. The existing log specification requires “the maze's level, seed, size and difficulty.”

- **Example.** Two hand-made mazes with different walls can both produce an `editor_test` header with seed zero. The recorded start event contains no walls.
- **Fix.** Keep `editor_test` as the run category and preserve the source level identifier, effective maze settings and generator version in an independent log.

### 10. Undo recovery ends when the game closes

`_meta/decisions/ADR-0045-one-layout-test-tab-program-on-the-panel.md:25–26,50–51`, `game/src/entities/edit_history.gd:7–21`, `game/src/views/game_root.gd:903,991–992`

The decision says an unsaved program “comes back only through undo, within its 20 edits.” Undo history lives in memory while switching immediately replaces the current file.

- **Example.** Change Fox, switch to Owl and close the game. Relaunching loses the Fox changes after zero further edits.
- **Fix.** State the session limit explicitly and show an immediate recovery hint after switching. A persistent recovery copy would provide stronger protection.

## Low severity

### 11. A valid program name can hide its changed state

`design/rule-editor.md:476–479,539–544,564`, `game/src/views/ui/rule_panel.gd:156–165`

The design permits 30-character names and requires the changed state to remain visible. The new panel label clips its text.

- **Example.** A name containing 30 wide letters can push “· changed” beyond the column's right edge.
- **Fix.** Reserve space for the status, shorten only the displayed name, and test a maximum-width name.

### 12. The two new acceptance checks prove too little

`design/rule-editor.md:581–582`, `_meta/plans/bootstrap.md:426–431`, `game/tests/integration/test_editor_screen.gd:243–271`

The Test isolation check (U24) omits dice, crumbs, logs and rewards. The program-switch check (U25) can pass without exercising the player's actual recovery controls.

- **Example.** A shared random generator can change the real hero's next roll while every listed isolation check passes. The existing switch test calls `_program_editor.undo()` directly.
- **Fix.** Compare the next real roll against an untouched control run. Exercise switching and undo through the visible controls, including unsaved edits.

## Playtest claims and core rules

- **Core-rule 11, played beats planned.** No unsupported teaching claim found in the reviewed additions. The owner can settle controls. Whether the child understands Test and can recover from an accidental switch remains open.
- **Core-rule 3, one home per fact.** Finding 3 leaves a telemetry exception outside the document that owns the event list.
- **Core-rule 9, deterministic simulation.** Findings 6, 8, 9 and 12 leave reproducibility insufficiently specified or checked. I found no instruction requiring unseeded randomness inside the core.
- **Privacy and telemetry independence.** No explicit violation found. The existing prohibition on recording typed program names remains applicable.

**Verification limits.** Static review only. The Workshop banner and runtime behavior remain unverified. No files were changed, and no web requests were made.