---
title: Follow-up push review of 2026-12-20, three commits after the first push review
type: audit
status: dispositioned
date_added: 2026-12-20
---

# Follow-up push review, 2026-12-20 (core-rule 12)

- **Under review:** `f186a1d` (the first push review's fixes), `55fe8d3` (name and save in the
  editor's top bar; speed in the Test tab), `ddccfc2` (Step, Stop and the test run's log and
  id). Diff in three parts; the brief asked for the fixes to be checked against
  `push-review-2026-12-20/` too.
- **Reviewer:** Codex, `gpt-6.3-astra`, effort high (pinned, checked by `review.py`). Session
  `01a2945c-9594-7362-9d8c-61e47cb7ff7f`. Author: Claude (`claude-opus-5-5`).
- **Limits:** static review; Godot suite and play checks not run by the reviewer.
- **Result:** 12 findings, all fixed. 363 tests after; the rename, swap and log-folder fixes
  were each seen to fail on a planted break (the log-folder break first stopped at the
  format check and was planted again so the test itself failed).

| # | Finding | Disposition |
|---|---|---|
| 1 | A name field left open can rename another program after a load | Fixed: the field keeps the id it opened for; a load, undo or close cancels it with a note; test |
| 2 | The test's log pruning can delete the maze's active log | Fixed: test logs go to `runs/editor_test/` with their own retention, and a run's log starts at its first Go or Step, so opening the editor writes nothing; test compares the maze's log byte for byte |
| 3 | Enter saves a name while a test plays or is paused | Fixed: the field is read-only and Enter waits during a test Go; test |
| 4 | Two identical rules swapped lose the selection | Fixed: the selection follows its rule after every move, changed or not; test |
| 5 | Restart logs "start" | Fixed: Restart resets the same play, so the new log says "restart"; test |
| 6 | The restart test checked cards already clear | Fixed: a program that stops before the exit; results asserted before the edit and the restart |
| 7 | The log test accepted a missing program and a damaged maze log | Fixed: the whole log compared line by line; the maze's log compared byte for byte |
| 8 | The isolation test could not see telemetry | Fixed: an isolated sink in the test; play telemetry compared before and after; the real maze starts with chalk. This closes the part left open in `push-review-2026-12-20/` (tests run, 4) |
| 9 | Step could pass without a rule running | Fixed: the real buttons, a moving walker, position and a "yes" checked each round |
| 10 | The play-check driver waits a fixed 2.2 s for round 2 | Fixed: it waits for "round 2" on the head, at most 6 s |
| 11 | Untyped arrays in new tests | Fixed: typed helpers (`Array[String]`) |
| 12 | The screen map says the test records nothing | Fixed: no telemetry, a local log in `runs/editor_test/`; the two "New maze" told apart |
