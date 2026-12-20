---
title: Push review of 2026-12-20, blocks 4.21d to 4.21g
type: audit
status: dispositioned
date_added: 2026-12-20
---

# Push review, 2026-12-20 (core-rule 12)

- **Under review:** the commits from `e0c8bce` to `cfaf9ea` (`log.txt`), the diff in nine parts
  under 64 KB each. Two runs, each with its own parts: `run-code` (core, data, views) and
  `run-tests` (tests, procedures, design and decision records).
- **Reviewer:** Codex, `gpt-6.3-astra`, effort high (pinned, checked by `review.py`). Sessions
  `01a293f7-f208-7f11-ab2e-b78c5827a217` (code) and `01a293f7-f208-7b20-8855-8907c198c4fa`
  (tests). Author: Claude (`claude-opus-5-5`). The first two launches stopped before Codex
  started: the file list was not quoted and the project path has a space.
- **Limits:** static review; the reviewer ran the core boundary check and the Python tests,
  not the Godot suite or the play checks (they write files).
- **Result:** 24 findings, 3 reported by both runs. All fixed but one accepted in part.
  357 tests after the fixes; the finished-Go, selection and telemetry fixes were each seen to
  fail on a planted break.

## Code run

| # | Finding | Disposition |
|---|---|---|
| 1 | A newer save can be overwritten when it cannot be set aside | Fixed: the save stops; a test with a folder in the way |
| 2 | A block's mode reaches telemetry unchecked | Fixed: off the fixed list, the event is dropped; test |
| 3 | Moving another rule redirects the selected edit | Fixed: the selection follows its own rule through any move; test |
| 4 | Test results survive edits | Fixed: cleared on edit, load, undo, restart, new maze and opening; test (also tests run, 2) |
| 5 | An empty block runs too fast for Esc | Fixed: a block's start is a playback step |
| 6 | A failed "Save as new" says nothing | Fixed: a note, and the typed name stays; test |
| 7 | The "+ new rule" slot at 1.18:1 | Fixed: ink on the editor screen; the 2026-12-19 record corrected |
| 8 | The isolation test's seed hides a stolen roll | Fixed: seed 1, a program that rolls several times (also tests run, 3) |
| 9 | The Esc test passes with stopping broken | Fixed: Repeat ×20 must end after exactly one pass |
| 10 | Two damaged-file fixtures fail for the wrong reason | Fixed: every field present; the same bad rules in version 2 |
| 11 | A saved-program test compares a file with itself | Fixed: compared with a copy taken before (also tests run, 5) |
| 12 | Two untyped arrays | Fixed: `Array[Dictionary]` |

## Tests run

| # | Finding | Disposition |
|---|---|---|
| 1 | A finished Go stays "running", so Esc goes to the maze | Fixed in `ManualPlay`; a core test and a scene test |
| 2, 3, 5 | As code 4, 8 and 11 | Fixed there |
| 4 | The isolation test cannot see recording | Accepted in part: it now compares the real play's position, facing, chalk, crumbs and events before and after, and its next Go with a twin. Not added: recording sinks in the test. `TestMaze` holds no telemetry sink or run log, so it has no way to record; a recording fake would test a path that does not exist |
| 6 | The undo-limit test accepts too little | Fixed: three undos restore 5, 4, 3; a fourth is refused |
| 7 | Undo coverage shrank | Fixed: ten edits, blocks moved and removed, each undo compared whole |
| 8 | The tab-return check ran on a closed editor | Fixed: an edit on the open screen, then the tab and the test hero checked |
| 9 | Target sizes half checked | Fixed: both sides of the count buttons; the slot, "Put it in", "Back", "Save as new" |
| 10 | Shot 04 and the speed row contradict the run | Fixed in `play-check-editor.md` |
| 11 | The screen map lacks Test and Switch | Fixed |
| 12 | New test functions lack `-> void` | Fixed in the four new test files |
