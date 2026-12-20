**I recommend holding the push for findings 1–3.** The review found a save-loss path, a privacy safeguard missing from telemetry, and an edit that can change the wrong rule.

## Findings ranked by severity

| # | Severity | Finding | Recommended fix |
|---|---|---|---|
| 1 | High | A failed backup can destroy a newer save. | Abort the save when the backup fails. |
| 2 | High | A block can put arbitrary text into telemetry. | Validate block modes before recording them. |
| 3 | High | Dragging another rule can redirect the selected edit. | Follow the selected rule by identity. |
| 4 | Medium | Old Test results appear on edited rules. | Clear results after edits and resets. |
| 5 | Medium | Empty blocks run too quickly for Esc to stop them. | Give each empty pass a playback step. |
| 6 | Medium | A failed Save as new gives no explanation. | Keep the typed name and show the failure. |
| 7 | Medium | The new-rule slot has insufficient contrast. | Draw its text and outline in dark ink. |
| 8 | Medium | The dice isolation test can miss a consumed roll. | Use a seed whose first two rolls differ. |
| 9 | Medium | The Esc test passes even if stopping is broken. | Use a program guaranteed to keep running. |
| 10 | Medium | Two damaged-save tests fail for the wrong reason. | Supply every required field. |
| 11 | Low | The saved-program test compares a file with itself. | Compare it with its original contents. |
| 12 | Low | Two new arrays lack static element types. | Declare both as `Array[Dictionary]`. |

## Correctness and core rules

**1. High — An unreadable save can be overwritten.**  
[program_store.gd:34–36,54–63](game/src/data/program_store.gd#L34)

- `_set_aside_unreadable()` reports a failed move, but `save()` continues writing.
- Example — A nonempty directory occupies `current.unreadable.json`. Moving a version-3 save fails. The new version-2 save can still replace `current.json`.
- **Fix** — Return a success flag from the backup operation and abort on failure. Add a regression test for this case.

This defect predates the refactor and remains in the reviewed save path.

**2. High — Telemetry accepts arbitrary block text.**  
[telemetry_sink.gd:160–166](game/src/data/telemetry_sink.gd#L160) · [rule_book.gd:54–57](game/src/entities/rule_book.gd#L54)

- The sink validates rule names but copies each mutable block's `runs` string unchecked.
- Example — `book.get_blocks()[0].runs = "sample text"` followed by `record_rules(book)` records that text.
- **Fix** — Reject the event unless every mode belongs to `RuleBlock.RUNS`. Extend the existing free-text rejection test.

This breaks the telemetry safeguard. I found no normal editor path that sends a typed program name.

**3. High — Reordering can redirect an edit.**  
[program_editor.gd:327–336](game/src/logic/program_editor.gd#L327)

- The selection follows the dragged rule only when that rule itself was selected.
- Example — Select rule 1's Do half, preview Step, then drag rule 2 above rule 1. Pressing “Put it in” changes the new rule 1.
- **Fix** — Remember the selected rule object before every reorder and find its new index afterwards.

**4. Medium — Test results survive changes to the program.**  
[editor_screen.gd:249–259,503–506](game/src/views/ui/editor/editor_screen.gd#L249)

- Results are stored by rule number and cleared only when another Test Go starts.
- Example — Rule 1 says “yes”. Remove it. The former rule 2 can inherit that “yes” without running.
- **Fix** — Clear results on program changes, Test restart, New maze and reopening the editor.

**5. Medium — An empty block cannot be stopped between passes.**  
[game_root.gd:391–393,448–459](game/src/views/game_root.gd#L391)

- A block-start event bypasses the playback delay. An empty block running once has no other event.
- Example — Put an empty block before a walker block. The walker starts immediately, before Esc can stop it.
- **Fix** — Give an otherwise empty pass one timed playback step, as specified in `design/rule-editor.md`.

**6. Medium — Save as new can fail silently.**  
[editor_screen.gd:832–852](game/src/views/ui/editor/editor_screen.gd#L832)

- A valid name followed by a failed disk write leaves no failure message. Refreshing also rebuilds the name field.
- Example — Type “Fox” while the saved-program folder is unwritable. Saving fails and the field returns to its default.
- **Fix** — Preserve the typed name and display a save-failure message when `save_new()` returns an empty ID.

**7. Medium — The new-rule slot fails the project's contrast requirement.**  
[editor_screen.gd:445,466–473](game/src/views/ui/editor/editor_screen.gd#L445) · [new_rule_slot.gd:72–83](game/src/views/ui/new_rule_slot.gd#L72)

- The slot uses light text and a light dashed border against a light block background.
- Example — The declared colours give **1.18:1** contrast. The project's usability check U5 requires at least **3:1** for controls.
- **Fix** — Use `RuleCard.INK` on this background. The calculated contrast becomes **10.39:1**.

The visual record of 2026-12-19 already calls the words faint, yet marks U5 passed.

## Tests that assert too little

**8. Medium — The Test isolation check can miss a shared dice state.**  
[test_editor_screen.gd:295–343](game/tests/integration/test_editor_screen.gd#L295)

- The fixture uses seed 0 at a three-way crossroads. I checked its first three rolls with the project's Python implementation.
- Example — The rolls are `[1, 1, 2]`. Consuming one extra roll still produces the expected first choice.
- **Fix** — Use seed 1, whose first two rolls are `[0, 1]`. Also exercise chalk explicitly.

**9. Medium — The Esc test does not prove that Esc stops execution.**  
[test_editor_screen.gd:351–377](game/tests/integration/test_editor_screen.gd#L351)

- The enabled walker rule cannot move from the demo maze's three-way start. Its loop ends naturally after one pass.
- Example — Remove `_play.stop_repeat()` and the stop flag while retaining the displayed message. The test still finishes.
- **Fix** — Run a repeating turn that would continue without Esc and assert exactly one completed pass.

**10. Medium — Damaged-rule fixtures are rejected before rule validation.**  
[test_program_store.gd:52–53](game/tests/unit/test_program_store.gd#L52)

- Both version-1 fixtures omit `repeat` and `until_stuck`.
- Example — Removing the rejection of the unknown `"fly"` condition still leaves the fixture invalid.
- **Fix** — Add `"repeat": 0` and `"until_stuck": false` to each fixture. Test the same malformed rules in version 2.

**11. Low — A saved-program assertion compares two fresh reads of the same file.**  
[test_program_library.gd:60–61](game/tests/unit/test_program_library.gd#L60)

- The assertion cannot detect damage that leaves the separately checked condition unchanged.
- Example — A failed overwrite changes Owl's action or enabled switch. Both reads still match.
- **Fix** — Keep a copy of Owl before the attempted overwrite and compare the complete reloaded program against it.

## Engineering-standard drift

**12. Low — New block arrays are untyped.**  
[program_file.gd:31](game/src/data/program_file.gd#L31) · [telemetry_sink.gd:160](game/src/data/telemetry_sink.gd#L160)

- Both use `var blocks := []`, contrary to the project's typed-array rule.
- Example — An accidental `blocks.append("once")` is accepted by the array.
- **Fix** — Declare `var blocks: Array[Dictionary] = []` in both places.

## Verification

- Read the commit log and all five supplied snapshots. The reviewed file hashes match commit `cfaf9ea`.
- Core boundary check passed. Formatting passed across 115 files. All six Python regression tests passed.
- **Determinism** — No simulation violation found. Finding 8 weakens the evidence for isolation.
- **Player privacy** — No prohibited recordings, school or location information found in the reviewed changes or tracked audit evidence. Finding 2 remains a telemetry risk.
- **Unverified** — The Godot suite and visual play checks require writes. I did not run them under the read-only restriction.

No files changed.