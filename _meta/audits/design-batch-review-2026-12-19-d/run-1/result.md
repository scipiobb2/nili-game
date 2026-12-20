**I recommend fixing findings 1–4 before building the editor.** The remaining findings affect the design, its tests and later builds.

1. **High — Empty repeats.** Keep each pass visible and stoppable. Instant playback breaks an existing test.
2. **High — Round limit.** Stop the whole Go at 500 rounds. Continuing into another block changes the safety rule.
3. **High — Saved programs.** Keep the saved program’s ID. A reused name could overwrite another program.
4. **High — Locked blocks.** Preserve block boundaries when loops are unavailable. Flattening changes which rules run.
5. **Medium — Editor checks.** Replace the obsolete drawer and Code view checks.
6. **Medium — Dragging.** Keep whole-rule drop targets and specify how new rules start.
7. **Medium — Telemetry.** Record structural edits and require block details for multiple blocks.
8. **Medium — Teaching example.** Replace the chalk example with a verified puzzle.
9. **Medium — Test maze.** Keep its game state and attempt separate.
10. **Medium — Screen capacity.** Define which seven rules must fit.
11. **Low — Selection.** Allow zero selections and define how Programs closes.
12. **Low — Earlier records.** Complete the amendment banners and remove conflicting live instructions.

## Findings

### 1. High — Empty repeats contradict playback and Esc

[rule-editor.md:415–416](design/rule-editor.md#L415) says “a ×N block runs N empty passes at once.”

[ADR-0021:62–64](_meta/decisions/ADR-0021-go-queue-and-first-repeat-card.md#L62), the repeat and queue decision, says “Every pass plays back at the chosen speed”.

An empty Repeat ×20 currently shows 19 remaining passes. Esc stops it after pass 1. The [existing integration test:947–959](game/tests/integration/test_game_root_scene.gd#L947) requires exactly that.

**Fix:** Keep one playback step per empty repeat pass, including its event and Esc handling.

### 2. High — The round limit has two possible outcomes

[rule-editor.md:405–412](design/rule-editor.md#L405) says “counted per block” and explicitly ends the Go on reaching the goal or pressing Esc.

[ADR-0024:29–31](_meta/decisions/ADR-0024-repeat-until-stuck.md#L29), the until-stuck decision, says “the run stops after that round”.

The distinction matters when block 1 reaches the limit and block 2 moves the hero. In both Python libraries, I reproduced 500 turns followed by that extra move. The current `stuck()` returns true at the limit, which lets Python continue after the loop.

The existing game also clears waiting Gos and stops held Space at the limit ([game_root.gd:462–465](game/src/views/game_root.gd#L462)).

**Fix:** Specify that the limit ends the whole Go, clears the queue and stops held Space. Add a Python comparison case with a visible action in the next block.

### 3. High — A saved name cannot reliably identify its file

[rule-editor.md:454–472](design/rule-editor.md#L454) keeps “the name of the program it came from”, but stores each saved program under a random ID. Version 2 has no field for that ID.

Load Fox, load Owl, remove Fox, rename Owl to Fox, then undo the load. A name-based Save can overwrite the former Owl.

The existing [undo history:8–19](game/src/entities/edit_history.gd#L8) stores only copies of the rule book.

**Fix:** Keep a nullable saved-program ID in the current file and undo history. Resolve the name by ID and detach the current program if its saved file disappears.

### 4. High — A retained program can lose its block boundaries

[rule-editor.md:446–450](design/rule-editor.md#L446) says “A maze whose card list has no loop card shows one block without a head”.

The same section says “Locks apply per block”, while [lines 236–243](design/rule-editor.md#L236) say “A program keeps its cards when the maze changes.”

Suppose block 1 has a successful rule. Block 2 starts with an otherwise switch retained after a move. Flattening joins those rules and skips the second one. Running separate blocks once keeps both independent.

There is also no rule for a maze allowing Repeat ×N alone. [Lines 391–394](design/rule-editor.md#L391) offer all three modes.

**Fix:** Preserve existing blocks and their chain boundaries. Hide the head only for a single plain block. Offer only allowed modes and define when adding another block unlocks.

The [plan:414–418]( _meta/plans/bootstrap.md#L414) defers maze restrictions until the teaching ladder. The stored program structure still needs to support them.

### 5. Medium — The mandatory editor checks describe the old editor

[ADR-0044:43–44]( _meta/decisions/ADR-0044-editor-screen-details.md#L43), the editor details decision, says “The ‘Repeat & join’ drawer goes”.

The retained [editor checks:513–520](design/rule-editor.md#L513) require “Every new card is reached by its tab” and “The card shows in all four views and the drawer”.

[Lines 311–313](design/rule-editor.md#L311) explicitly say “Code is not a view here”.

The new editor cannot pass the checks as written. The owner’s new-card badge also clears when its drawer opens, an interaction that disappears.

**Fix:** Rewrite checks U1, U2, U8 and U12 for selection, explanations, play views and badge clearing. Update the [visual vocabulary:89,102–104](design/visual-language.md#L89) with the new controls.

### 6. Medium — Dragging has competing target rules

[ADR-0023:14–16]( _meta/decisions/ADR-0023-cards-drag-or-tap.md#L14), the drag and tap decision, says “wherever on the card it lands”.

[rule-editor.md:367–368](design/rule-editor.md#L367) says “a card dropped on a half that fits goes in at once”.

The earlier [target table:149](design/rule-editor.md#L149) also lets a Do card start a rule. [Line 341](design/rule-editor.md#L341) says “a rule starts with its When”.

A builder must decide whether dropping a Do card over the When half succeeds, and whether dropping it on a new slot creates a rule. The [current slot:35–38](game/src/views/ui/new_rule_slot.gd#L35) accepts both kinds.

**Fix:** Keep the whole existing rule as the target, highlight the affected half, and explicitly allow or reject Do-first drops on new slots.

### 7. Medium — Telemetry can miss a changed program

[telemetry.md:135](design/telemetry.md#L135) triggers `rules_changed` when the player edits a rule, loop card or otherwise switch. It describes `blocks` as optional.

Moving two whole blocks changes execution order without changing any individual rule or loop setting. Loading a saved program and undoing a load also lack explicit triggers.

An event containing `loop: blocks` without `blocks` cannot distinguish two rules repeated together from two separately repeated rules.

**Fix:** Emit on every effective program change, including block edits, Load and Undo. Require `blocks` when `loop` is `blocks`, and specify that counts and chains describe what executes after locks.

Keep the existing size safeguard. The [telemetry sink:298–301](game/src/data/telemetry_sink.gd#L298) drops records over 4,096 bytes. Large programs must still run and save normally.

### 8. Medium — The teaching example lacks a working puzzle

[curriculum.md:83–86](design/curriculum.md#L83) says “sealing every dead end with chalk until stuck, then walking the one way left” and “Two blocks ... solve it.”

The supplied [code example:430–436](design/rule-editor.md#L430) only calls `hero.chalk_here()` in its first block. [hero_body.py:168–174](game/hero_library/hero_body.py#L168) marks the current tile. It never moves the hero to another dead end.

I tested a small alternative in both Python libraries.

```text
.##
S.G
```

`S` is the start, `G` the goal and `#` a wall.

- First block, until stuck — if there is a wall on the left, turn right.
- Second block, until stuck — if there is a wall on the right, step forward.

Together in one loop, the hero stalls in the middle. Separate loops reach the goal. This example requires the facing and turn cards.

**Fix:** Supply a verified maze and both complete programs, with their required cards. Keep whether the child discovers the split as a playtest question.

### 9. Medium — The test maze may replace the real attempt

[rule-editor.md:496–501](design/rule-editor.md#L496) says test runs are “recorded like a lab run, under the level id `editor_test`”.

The [current maze lab:542–548](game/src/views/game_root.gd#L542) abandons the unfinished attempt and rebuilds the world. The [telemetry sink:210–213](game/src/data/telemetry_sink.gd#L210) clears the attempt ID on a level change.

Opening Test maze halfway through a real maze could therefore record a failure and lose the hero’s position, chalk and random-choice state.

**Fix:** Give the test maze separate simulation, attempt and run-log state. Done resumes the original attempt unchanged. Define what happens on a test win.

### 10. Medium — Seven visible rules need a defined test case

[rule-editor.md:516–518](design/rule-editor.md#L516) requires cards at least 76 pixels high and seven visible rules across two blocks.

[rule_card.gd:84–92](game/src/views/ui/rule_card.gd#L84) uses 94 pixels for joined rules. The [new-rule slot:14](game/src/views/ui/new_rule_slot.gd#L14) uses 76.

With two plain rules, five joined rules, two slots, two minimum-height heads and the top bar, the existing sizes need **926 pixels**. The screen has 900, before spacing or the view controls.

**Fix:** Define the exact seven-rule test program and either fit joined rules into 76 pixels or specify separate capacity checks for joined rules.

### 11. Low — Selection and Esc disagree

[rule-editor.md:531](design/rule-editor.md#L531) says “Exactly one thing is selected” and Esc lets it go.

[Lines 345–347](design/rule-editor.md#L345) allow “nothing selected”. [Lines 476–478](design/rule-editor.md#L476) close the explanation first.

Programs also clears the selection, yet replaces the code with a saved-program list. Nothing says how to close that list or cancel a name entry.

**Fix:** Specify zero or one selection, define Programs as a separate panel state, and test Esc once per state, including text entry and test playback.

### 12. Low — The amendment banners leave live contradictions

- [ADR-0041:8–11]( _meta/decisions/ADR-0041-rule-editor-at-scale.md#L8) supersedes “points 2 to 4”. Point 1 still requires “Three tabs, by where a card goes: When, Do, Repeat & join.” [ADR-0044:43]( _meta/decisions/ADR-0044-editor-screen-details.md#L43) removes that drawer.
- [ADR-0024:50]( _meta/decisions/ADR-0024-repeat-until-stuck.md#L50) still says “The program can carry one loop card at a time.” [ADR-0043:22–24]( _meta/decisions/ADR-0043-editor-screen-and-repeat-blocks.md#L22), the owner’s editor decision, says “The program is a list of blocks.”
- [capabilities.md:43–55](design/capabilities.md#L43) says “a round limit of 30” and “a pass moves nothing and marks nothing”. [rule-editor.md:405–407](design/rule-editor.md#L405) specifies 500 and includes turns. The latter matches the [shipped configuration](game/src/config/program.tres#L7) and [current simulation](game/src/logic/manual_play.gd#L188).

**Fix:** Extend the banners to cover the obsolete clauses, retain the historical text, and point the catalogue to the current execution rules.

## Core rules and verification

- **Core rule 3, one home per fact.** The telemetry schema is repeated in [rule-editor.md:488–492](design/rule-editor.md#L488) and [telemetry.md:135](design/telemetry.md#L135). Keep the field definitions in telemetry and link to them from the editor design.
- **Core rule 11, played beats planned.** No new teaching claim is presented as proven by the child’s play. Finding 8 concerns whether the example works mechanically.
- **Privacy, determinism and telemetry independence.** No direct breach found. The proposed exclusion of typed names from telemetry and run logs follows the privacy decision.

I read all seven snapshots through `review_files.read_file` and checked all 44 decision records and ten design files. The six existing Python regression tests passed.

The proposed Godot implementation, screen layout and child playtest remain unverified. The Python examples simulated the proposed per-block reset using the existing `new_go()` method.

No files changed. No delegation or web access.