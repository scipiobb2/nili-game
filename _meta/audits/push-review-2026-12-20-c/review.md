---
title: Focused follow-up review of 2026-12-20, the fixes of push-review-2026-12-20-b
type: audit
status: dispositioned
date_added: 2026-12-20
---

# Focused follow-up review, 2026-12-20 (core-rule 12)

- **Under review:** `20ae2be`, the fixes of `push-review-2026-12-20-b/`'s 12 findings. The
  brief asked only whether each fix holds, whether the fixes add bugs, and which tests would
  pass with a fix removed.
- **Reviewer:** Codex, `gpt-6.3-astra`, effort high (pinned, checked by `review.py`). Session
  `01a29466-56f7-7dc1-9839-8bbd9634a35f`. Author: Claude (`claude-opus-5-5`).
- **Result:** 9 findings, all fixed in the next commit; 363 tests. The undo, close and sink
  fixes were each seen to fail on a planted break.
- **Not reviewed again:** the commit fixing these nine. `~/.claude/CLAUDE.md` § Independent
  governance reviews asks for a focused follow-up, not an author and judge loop; this was
  that follow-up. The next push review starts from that commit. The owner asked for the push
  at the end of this session (2026-12-20).

| # | Finding | Disposition |
|---|---|---|
| 1 | The editor play-check driver does not parse (a second `waited`) | Fixed. And `run_tests.sh` now parses every play-check driver, so this cannot hide again; that check was dead at first (a `grep -q` on a pipe under `pipefail`), found by a planted break, fixed, and then seen to fail on one |
| 2 | Undo can still save another unsaved program under a pending name | Fixed: any load or undo cancels the name field (`program_replaced`); test |
| 3 | Restart before a Go puts two opening events in one log | Fixed: a run that never had a Go drops its events on Restart |
| 4 | The log test accepts an incomplete header | Fixed: a generated maze, every replay field compared |
| 5 | The telemetry check passes with no sink | Fixed: the sink is shown recording the maze's moves first |
| 6 | Step can pass with disabled buttons and stale checks | Fixed: buttons asserted enabled; each round's checks compared exactly with its events |
| 7 | Nothing tests that Done closes a pending name | Fixed: Done, reopen, field closed |
| 8 | Untyped arrays in the tests | Fixed |
| 9 | The behaviour map has one "New maze" | Fixed: the Test tab's and the maze lab's told apart |
