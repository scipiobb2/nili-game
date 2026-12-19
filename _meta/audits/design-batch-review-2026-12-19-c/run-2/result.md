**Recommendation: revise before closing the batch.** Of the 16 original findings, 11 are resolved and 5 partly resolved. I found 3 high, 5 medium and 3 low severity issues in the revision.

1. **Replay.** An attempt number can change the random choices on restart. Keep the maze's seed for every retry.
2. **Locked cards.** A locked Repeat ×4 runs once, but Code can still show four passes. Generate all views from the program that actually runs.
3. **Lab controls.** The owner and child share the editor. Define explicitly whose card permissions and badges apply.
4. **Editor details.** Compare, structural cards and overlapping states need a few more rules before implementation.
5. **Playtest evidence.** The revised design correctly leaves comprehension and recognition open for play.

## 1. Original findings

Line numbers refer to `design/rule-editor.md` unless stated otherwise.

| # | Finding | Verdict | Why |
|---|---|---|---|
| 1 | Unfinished rule execution | Resolved | Lines 115–120 exclude unfinished rules from checks and chains, preserve numbering and supply `pass`. |
| 2 | Esc during playback | Resolved | Lines 106–108 give playback priority over editor controls. |
| 3 | Locked cards in retained programs | Partly | Lines 200–209 cover retained rules, loops and Undo. Lab permissions and locked joins remain unclear. |
| 4 | Fixed card positions | Resolved | Lines 90–92 promise relative order and allow movement. |
| 5 | Drawer overflow | Resolved | Lines 93 and 256 allow independent scrolling. |
| 6 | Sensors as conditions | Partly | Lines 84–87 require Compare, but its picker cannot select the scout report. |
| 7 | Whole-rule drop target | Resolved | Lines 122–124 restore the whole card as the target. |
| 8 | Structural card placement | Partly | Lines 126–133 define targets and cancellation. The decision record still gives the new-rule slot a conflicting behaviour. |
| 9 | Repeat count between builds | Resolved | Lines 164–166 retain the buttons, default of 2 and range of 2–20. |
| 10 | Playback states | Partly | Line 266 includes the missing states but gives no priority when several apply. |
| 11 | Python check coverage | Resolved | Lines 225–228 and 240–244 distinguish the libraries and require stored cases with boundary values. |
| 12 | Values in history and telemetry | Resolved | Lines 192–196 specify storage, historical copies, permitted values and a round-trip test. |
| 13 | Badge expiry | Resolved | Lines 210–219 separate the two lists and cover migration, first launch and reset. |
| 14 | Catalogue coverage and random draws | Partly | Plan lines 384–404 restore the missing families and specify when to draw. The proposed seed risks breaking replay. |
| 15 | Loop picture ownership | Resolved | Plan lines 254–259 and 374–379 split prototype and revision work. Vocabulary rows 66–71 exist. |
| 16 | Comprehension by inspection | Resolved | Lines 248–252, 268 and 277–287 separate wording checks from questions for play. |

## 2. New findings

Below, **Editor** means `design/rule-editor.md`. **Decision** means `_meta/decisions/ADR-0041-rule-editor-at-scale.md`, the rule editor decision. **Plan** means `_meta/plans/bootstrap.md`.

### High severity

**1. The proposed random seed can change on restart**

Plan 389–391

> proposed: the maze's seed and the attempt number

`design/capabilities.md:212–214`

> restart from the same seed on "Play again"

`design/telemetry.md:45` defines a restart as a new attempt. Using its number in the seed can violate core-rule 9, deterministic simulation.

- **Example.** The same program reaches the same crossroads on attempts 1 and 2 but receives different opening rolls.
- **Fix.** Derive the initial random state from the maze seed alone. Test identical rolls and moves after restart in Godot and both Python libraries.

The seed is still a proposal. This is a design risk, not an observed runtime failure.

**2. Locked loops and joins lack a matching executable representation**

Editor 207–209

> A locked loop card stays on the program but Go runs the list once

Editor 234

> `for _ in range(4):`

The view table provides no exception for a locked loop. It also gives no representation for a locked Otherwise card, which occupies neither rule half.

- **Example.** A retained Repeat ×4 runs once in the maze but four times when the displayed Python runs.
- **Fix.** Resolve permissions before generating code or executing rules. Comment out locked loops, print their body once without indentation, and specify that a locked join disables its rule.

Add stored Python cases for both situations.

**3. The lab override has no defined boundary**

Editor 200–215 permits all cards in the lab by default and promises separate badge histories. It never defines when an editor belongs to the owner.

The existing lab is a panel in the same game. `game/src/views/ui/maze_lab.gd:203–208` hides its button or toggles its panel. Neither operation establishes a separate player.

- **Example.** The owner selects all cards, closes the panel and hands over the game. The builder must guess whether Repeat remains available and whose badges change.
- **Fix.** Define an explicit owner mode. Outside it, enforce the maze's list and use the child's history. Inside it, use the owner's history under either switch setting.

### Medium severity

**4. Compare cannot select or interpret a scout report**

Editor 84–86

> A sensor that answers with a number (L6, L8) or a report (L7) ... sits in the slot of a Compare card

Editor 184

> The number sensors the maze allows

The picker excludes the report. The existing comparison operators in `design/capabilities.md:232` compare numbers.

- **Example.** The scout reports an exit. There is no specified way to build `hero.scout(5) == "exit"`.
- **Fix.** Add a report picker with fixed outcomes and equality, or explicitly defer scout placement to the helper design block.

**5. Compare contradicts the starting-value check**

Editor 189–190

> Only a Compare card's sensor slot starts empty, which makes the rule unfinished.

Editor 264

> the card starts with one

Decision 37

> every card starts with a value.

The automated check would reject the intended empty sensor slot.

- **Example.** A freshly placed Compare card correctly shows `?` and fails the starting-value check.
- **Fix.** Exempt the sensor slot in both the decision and checklist. Test that it starts unfinished and cannot run.

**6. The new-rule slot has two meanings for Repeat**

Editor 129

> With no rules, tap the slot: the loop wraps an empty program

Decision 28–29

> A card dropped on the "+ new rule" slot starts a rule whose other half is a dashed "?"

The decision's unrestricted wording allows a structural card to create an unfinished rule.

- **Example.** Dropping Repeat onto an empty program could create one incomplete rule, while tapping creates none.
- **Fix.** Restrict the decision's new-rule sentence to When and Do cards. Refer to the target table for structural cards.

**7. Playback states overlap without a display priority**

Editor 139–140

> An unfinished rule shows "not finished" on its card at all times.

Editor 266

> a switched-off rule shows "off"

Both instructions apply when the player switches off an unfinished rule. A locked rule can also be unfinished.

- **Example.** A rule has a locked condition, an empty action and its switch off. Three labels qualify.
- **Fix.** Define one display priority, such as locked, unfinished, off, then execution result. Test each combination.

**8. The no-rules message can give an impossible instruction**

Editor 115–118 excludes unfinished and locked rules from the check for an active program.

`_meta/decisions/ADR-0026-go-shows-it-ran.md:18–19`, the decision on feedback after Go

> No rule is switched on. Press 1-9 or Edit rules to switch one on.

A program can now have every switch on and still trigger this message.

- **Example.** The only rule is enabled but lacks its action. Switching it on cannot repair it.
- **Fix.** Keep the existing message when all switches are off. Otherwise name the missing half or locked card that prevents execution.

### Low severity

**9. Idle Esc can close an always-open drawer**

Editor 103–104

> It is always open.

Editor 107–108

> When nothing plays, Esc closes an open picker (section 4), else a chosen card, else the drawer.

The final action has no layout restriction.

- **Example.** In Workshop, pressing Esc with nothing selected could hide the permanently open drawer.
- **Fix.** Restrict drawer closing to Column. In idle Workshop with nothing selected, Esc does nothing.

**10. The approved wording check has competing sources**

Editor 268

> The words on screen are the catalogue's approved words

`design/capabilities.md:227`

> Repeat until nothing changes

`design/visual-language.md:67`

> "until stuck"

The new automated wording check has two plausible expected strings.

- **Example.** A button labelled “until stuck” matches the vocabulary but fails a literal catalogue comparison.
- **Fix.** Make the vocabulary's Word column the authority for display labels. Keep catalogue descriptions for meaning.

**11. The plan counts one fewer checklist item**

Plan 372–373

> the UX checklist U1 to U16

Editor 272

> U17 | The owner played it, or the block says the owner's play is still to come

The former final check moved when Esc was added.

- **Example.** A builder following the plan's range can omit the owner's play record.
- **Fix.** Refer to the complete checklist by section name without copying its numbering.

## Core-rule 11 verdict

**No new unsupported teaching claim found.** The revised checklist tests visible behaviour. The questions about recognition, comprehension and ease of use remain explicitly open for play.

The icon test itself remains unverified. No `playtests/` directory was present.

## Verification

- Read both supplied design snapshots through `review_files.read_file`.
- The snapshot tool rejected the plan and visual-language paths. Their workspace copies match revision `87c5e74`. Their launch snapshots remain unverified.
- Checked the prior review, dispositions, relevant decisions, catalogue, telemetry definitions and existing game code.
- Runtime behaviour, rendered layout, external research and the cited 2026-12-19 editor screenshots remain unverified.

No files changed. No delegation or web access.