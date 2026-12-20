---
title: Design-batch review of ADR-0045 (one layout, the Test tab, the program on the panel)
type: audit
status: dispositioned
date_added: 2026-12-20
---

# Design-batch review, ADR-0045 (core-rule 12)

- **Under review:** `ADR-0045`, `design/rule-editor.md` (The Test tab, The program beside the
  maze, U24, U25), the banner on `ADR-0032`, blocks 4.21f and 4.21g in the plan.
- **Reviewer:** Codex, `gpt-6.3-astra`, effort high (pinned in
  `~/.claude/tools/agent_interop/config.json`, checked by `review.py`). Session
  `01a293ea-f878-7d91-8f14-a57c3d817c58`. Author: Claude (`claude-opus-5-5`).
- **Limits:** the code changed while the review ran (blocks 4.21g and 4.21f were being
  built); the reviewer says which versions it read. The tool refused the `ADR-0032`
  snapshot, so its banner was not reviewed. Evidence: `run-1/`.
- **Result:** 12 findings. 11 accepted and fixed, 1 accepted in part. None open.

| # | Finding (short) | Disposition |
|---|---|---|
| 1 | The maze's keys (R, arrows, the lab's keys) still reach the real attempt behind the editor | Accepted. They wait while the editor is open; a scene test, seen to fail without the guard |
| 2 | Panel toggles and keys 1-9 skip the editor's undo | Accepted. They go through `ProgramEditor.toggle`; a scene test undoes key 1, then the switch, seen to fail without it |
| 3 | The telemetry list does not name the Test exception | Accepted. `design/telemetry.md` gains "Test runs": nothing recorded |
| 4 | `ADR-0016` (three layouts) still says the player switches layouts | Accepted. Banner: Column is the one layout; Mini stays block 4.5 |
| 5 | The screen table and selection text still say "help and code" with nothing selected, and "both layouts" | Accepted. Rewritten for the remembered tab and one layout |
| 6 | The test hero's start and lifetime are not said | Accepted. A fresh attempt from the start with the maze's seed; kept across edits; Restart resets; Done drops it |
| 7 | Queue, held Space, Done and Programs during a test Go are not said | Accepted in part. Done, Programs, Test, the tabs, undo and New maze wait during a test Go. No queue of Gos for the test: one Go at a time, since the queue is a control of the maze (`ADR-0021`) |
| 8 | New maze on a hand-made or fixed-seed level | Accepted. Greyed where the lab's "New maze" is |
| 9 | A test log under `editor_test` loses what replays it | Accepted by dropping test logs: a test run is recorded nowhere |
| 10 | Undo after a switch lasts only the session | Accepted. Said in the design and `ADR-0045`; the note after a switch says how to go back |
| 11 | A long name can hide "changed" | Accepted. "changed" is its own label; the name is shortened with "…" |
| 12 | U24 and U25 prove too little | Accepted. U24 compares the real maze's next Go with an untested twin; U25 goes through the switch list, key 1 and the undo button |
