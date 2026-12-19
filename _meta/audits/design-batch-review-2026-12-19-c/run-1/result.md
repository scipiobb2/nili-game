**Recommendation: revise the design before closing the batch.** I found 3 high, 10 medium and 3 low severity findings. The detail below includes the requested quotes and fixes.

1. **Execution.** An unfinished rule can leave an orphan `elif`. Define which rules can run and how they join.
2. **Editor controls.** Esc already stops loops. Keep that behaviour and close drawers only when idle.
3. **Scaling.** The drawer promises fixed positions and two taps. Keep a fixed order and allow scrolling.
4. **Unlocks.** A program survives a maze change. Define what happens when its cards become locked.
5. **Evidence.** A screenshot cannot establish that the child understands a word. Keep comprehension checks for playtests.

## High severity

### 1. Unfinished rules have no complete execution contract

`design/rule-editor.md:111–113`

> A rule with a "?" half is skipped by Go and shows "not finished" instead of "yes" or "no".

`_meta/decisions/ADR-0025-otherwise-per-rule.md:21–23`, the decision on rule chains

> The first switched-on rule of the program always starts a chain, whatever its switch says, so the code never begins with `elif`.

The design leaves unclear whether an unfinished rule counts as switched on for chains, empty loops, the pointer and the no-rules message.

- **Example.** Rule 1 is unfinished and rule 2 is joined. A comment followed by `elif` is invalid Python. A loop containing only a comment is invalid too. I verified both with Python.
- **Fix.** Define a runnable rule as enabled and complete. Use that definition throughout, retain original rule numbers, and emit `pass` for empty loop bodies.

The implementation in progress already handles both syntax cases. The design still needs the contract.

### 2. Esc has two competing jobs during a Go

`design/rule-editor.md:93–96`

> It stays open until she taps its tab again, presses Esc, or presses Done

`_meta/decisions/ADR-0021-go-queue-and-first-repeat-card.md:52–54`, the decision on queued runs

> Esc drops the waiting Gos and stops the Repeat after the pass playing now

Go works while editing. The design gives no priority to these two actions.

- **Example.** The drawer is open during Repeat ×20. Esc closes it, but the remaining 19 passes could continue.
- **Fix.** During playback, Esc always stops the loop and queue. When idle, it closes the picker or drawer. Test both states.

The existing regression test explicitly covers Esc during editing in `game/tests/integration/test_game_root_scene.gd:786–798`.

### 3. Hiding locked cards does not prevent their execution

`design/rule-editor.md:162–169`

> A locked card is not in its drawer, so she never sees a card she cannot use.

`game/src/views/game_root.gd:62–63`

> The hero's rules, kept across mazes and restarts; the panel switches them.

The design specifies drawer filtering but leaves existing programs, Undo and the lab override unrestricted.

- **Example.** Build Repeat ×10 with the lab set to all cards. Switch to a maze allowing only plain rules. The existing loop could still run.
- **Fix.** Define the level's allowed cards in `LevelData`, enforce them before execution and after Undo, and preserve unavailable work separately.

`game/src/data/level_data.gd:4–20` has no allowed-card field yet. `design/curriculum.md:30–32,55–56` describes teaching stages, not individual maze settings.

## Medium severity

### 4. Fixed positions conflict with hidden cards

`design/rule-editor.md:84–87`

> A section with none is hidden, and so is a tab.

> Inside a section, cards keep the catalogue's order, so a card never moves when another unlocks.

A fixed order does not guarantee a fixed position.

- **Example.** Unlock crossroads before the existing exit condition in the Around me section. The exit card moves one place.
- **Fix.** Promise stable relative order. Reserve empty positions only if fixed coordinates are essential.

### 5. The two-tap check has no overflow rule

`design/rule-editor.md:76,93–94,200,203`

> The drawer opens beside the column, over the right part of the maze, three cards wide.

> Every new card is reached in two taps from edit mode: its tab, then the card

The When drawer lists at least 25 entries when the three join operators are separate. At three across, that needs at least nine rows.

- **Example.** Nine rows at the stated minimum height take 684 game pixels before headings, gaps or tabs. The configured viewport is 720 pixels high (`game/project.godot:20–24`).
- **Fix.** Specify independent drawer scrolling and define the check as two taps plus scrolling, or open directly at the new card.

The exact rendered fit remains unverified.

### 6. The drawer accepts values that cannot act as conditions

`design/rule-editor.md:76`

> Every card for a rule's WHEN half

> Looking ahead (L1–L8)

`design/capabilities.md:94–95`

> Sensors that return a number or a direction are in L and need comparison cards (S8) before a rule can use them.

The drawer includes numeric sensors and a scout report without specifying their required partners.

- **Example.** Echo returns a distance. `if hero.echo():` tests whether the distance is nonzero, which differs from asking whether a wall is within three steps.
- **Fix.** Require a comparison for numeric sensors and a report reader for the scout. Define incomplete combinations as unfinished rules.

### 7. The new drop target changes an accepted interaction

`design/rule-editor.md:105–109`

> Drag a card onto a rule's half or onto the dashed slot.

`_meta/decisions/ADR-0023-cards-drag-or-tap.md:14–16`, the decision on placing cards

> A "when" piece replaces the condition, a "do" piece the action, wherever on the card it lands.

The new wording suggests that dropping on the wrong half fails. The earlier decision accepts the whole rule.

- **Example.** Drop Turn back on the left half. The existing editor replaces the action.
- **Fix.** Keep the entire rule as the target and use the card's role to choose the half. Highlight the receiving half.

### 8. Structural cards have no complete tap and drop rules

`design/rule-editor.md:105–113,129–137,202`

> A card dropped there starts a rule

> Every edit the block adds can be made by tap alone

The new-rule slot appears to accept every card, while loops and Otherwise have different destinations. Their tap sequences are missing.

- **Example.** Tap Repeat until stuck with an empty program. There is no rule or loop head to tap next.
- **Fix.** Define valid targets for each card type, including an empty program, swapping loops, joining rules and cancelling a selection.

### 9. Repeat loses its count control between the two builds

`design/rule-editor.md:133,138–139`

> The count is a value on the head

> Removed: "+ Repeat", "+ Until stuck", the "-" "+" "Remove" line

`_meta/plans/bootstrap.md:372–379`

> 4.21a ... the loop as a bracket

> 4.21b ... the chip and its picker, the Repeat count first

The first build removes the count controls before the second build provides their replacement.

- **Example.** The existing editor play check requires changing Repeat from 2 to 4. The first build has no specified way to do it.
- **Fix.** Keep the count controls through the first build, or move the Repeat picker into it. Preserve the existing 2–20 range and default of 2.

### 10. The UX checklist excludes an existing execution state

`design/rule-editor.md:210`

> During a Go the card shows "yes", "no", "skipped" or "not finished", with its value

`_meta/decisions/ADR-0035-missed-mark.md:13–15`, the decision on rules checked too early

> The playback shows it on that rule's card as a hollow tick and the words "too late", replacing its "no"

The checklist would reject an existing correct state. Loop heads also show counts rather than condition results.

- **Example.** A chalk rule says no, then the walker enters a dead end. The chalk rule correctly changes to "too late".
- **Fix.** List expected states separately for rules, unfinished rules, disabled rules and loop heads. Include "too late".

### 11. The Python check is described as more complete than it is

`design/rule-editor.md:188–190`

> The hero library check (`ADR-0031`) runs every program text the game shows.

`_meta/decisions/ADR-0031-hero-library-files-and-check.md:26–30`, the decision on Python equivalence

> A Godot test plays fixed cases

The check covers ten stored cases. It does not automatically exercise every card, parameter, drawer fragment or program combination.

- **Example.** A new `hero.dead_end_within(3)` card could have the wrong Python method name while all existing cases still pass.
- **Fix.** Require a runnable example for every new card in both libraries, including parameter boundaries and unfinished programs.

Also distinguish the shared card catalogue from the separately written Python library files in `design/rule-editor.md:176–177`.

### 12. Values have no replay, history or telemetry format

`design/rule-editor.md:143–158`

> A value sits on the card as a chip

`design/telemetry.md:135`

> `rules`: the switched-on rules in order, as `condition->action` names from the fixed lists

The existing format cannot distinguish two rules that differ only in a parameter. The historical log must also retain the original value.

- **Example.** Change look-ahead distance from 3 to 5 after a run. Both rules have the same method name, but can give different answers.
- **Fix.** Store typed values in the program, Undo copies, historical rule causes and approved telemetry fields. Test the round trip.

### 13. New-card badges have two different expiry rules

`design/rule-editor.md:165–170`

> In the drawer, the card carries the same badge until she first places it.

> The "new" badges still mark cards added since the last build the owner played

The design does not say whether opening another build clears an unplaced card's badge, or whether owner actions affect the child's progress.

- **Example.** The owner opens a build containing crossroads, never places it, then opens another build. One rule retains the badge and the other removes it.
- **Fix.** Keep separate sets for cards the player has placed and cards the owner has seen in a build. Define first launch, reset and save migration.

This matters because `game/src/data/progress_store.gd:3–5,58–63,78` currently stores only honey and rejects other save versions.

## Low severity

### 14. The roadmap omits accepted catalogue families

`_meta/decisions/ADR-0040-capabilities-roadmap.md:29–30`, the capabilities roadmap

> Then the rest of the catalogue

`_meta/plans/bootstrap.md:393–396`

> the remaining senses and actions (W, D), memory (K, with 4.20), structures (S), the dice unlock (R3), execution (X2, X3), then world elements (E)

The remaining body and looking-ahead capabilities have no named follow-up block.

- **Example.** The compass and home direction (`design/capabilities.md:90`) and echo distance (`:132`) fall outside the listed families.
- **Fix.** Add the remaining body and looking-ahead entries to block 4.27, or explicitly defer them.

The roadmap also needs a defined seed source and draw policy for random choice. For example, specify whether picking with one available way consumes a roll.

### 15. The plan assigns loop pictures twice

`_meta/plans/bootstrap.md:254–257`

> They get a look of their own in the visual language ... after the teaching ladder (4.1x).

`design/rule-editor.md:129,233–234`

> A C-shaped frame: a head with the loop's picture and its value

> The card box, placing and changing cards, the loop and "otherwise" as cards

The earlier picture work waits for the teaching ladder, while the new build requires it beforehand.

- **Example.** Two builders could independently design the Repeat until stuck symbol.
- **Fix.** Move prototype pictures into the card-box build and reserve the earlier block for player-tested revisions. Add vocabulary rows before implementation.

Also refresh `_meta/plans/bootstrap.md:14`, which still names the completed design as next.

### 16. The checklist treats comprehension as a visual inspection

**Core-rule 11 finding.**

`design/rule-editor.md:80,87,153–154,212`

> She already knows a rule's two halves

> She finds it again by where it was.

> The words are hers ... no word she would need explained

`_meta/core-rules.md:48–51`

> A design or teaching claim is settled only by a recorded playtest

The draft disclaimer correctly identifies these as hypotheses, but the checklist still lets a screenshot establish comprehension.

- **Example.** An adult can confirm that the label says "crossroads". Only her play can establish whether she understands it.
- **Fix.** Make the visual check verify the approved wording. Move comprehension, recognition and finding cards again into explicit playtest questions.

## Core-rule verdict

- **Rule 11, played beats planned.** Finding 16 needs correction.
- **Rule 12, independent review.** `_meta/plans/bootstrap.md:364–366` confirms that the capabilities roadmap missed its previous session's closing review. This review covers it. Record the dispositions before closing this batch.
- **Rule 9, deterministic simulation.** No direct breach found. Seeded random choice is consistent with the rule. Its exact draw policy remains unspecified.
- **Other core rules.** No further breach found.

## Verification

- Read all three requested design snapshots through `review_files.read_file`.
- Checked all 41 decision records and 10 design files, the plan, editor code and relevant tests.
- Used commit `92251b0` as the code baseline because implementation changed during the review.
- **Unverified:** the proposed layout in Godot, external research claims, and the cited 2026-12-19 editor screenshots. The available editor check record ends on 2026-12-08. No child playtest record was present.

No files changed. No delegation or web access.