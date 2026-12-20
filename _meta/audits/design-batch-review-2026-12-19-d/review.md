---
title: Design-batch review of block 4.21d, the editor screen and repeat blocks
type: audit
status: dispositioned
date_added: 2026-12-19
---

# Design-batch review, block 4.21d (core-rule 12)

- **Under review:** `design/rule-editor.md` (The editor screen, banners, U6 and U18 to U23),
  `ADR-0044`, `design/curriculum.md` (Blocks one after another), `design/telemetry.md`
  (`rules_changed`, run events), the banners on `ADR-0021`, `ADR-0024`, `ADR-0041`.
- **Reviewer:** Codex, `gpt-6.3-astra`, effort high (pinned in
  `~/.claude/tools/agent_interop/config.json`; checked by `review.py` from the native startup
  header). Session `01a2919b-03b5-7161-b5ba-0c9efff1a6fc`. Author: Claude (`claude-opus-5-5`).
- **Brief:** `brief.txt` (the design-batch brief of `_meta/review-briefs.md`). Evidence:
  `run-1/` (request, snapshots with hashes, reads, result). The first launch stopped before
  invoking Codex (relative paths refused by `review.py`); `console.log` holds the second.
- **Result:** 12 findings and one core-rule note. 11 findings and the note accepted and fixed
  in the batch; finding 2 accepted in part. No finding is left open.

| # | Finding (short) | Disposition |
|---|---|---|
| 1 | An empty ×N block "runs N empty passes at once" contradicts `ADR-0021` (every pass plays back) and an existing test | Accepted. Each pass plays back as its own step and Esc stops between them |
| 2 | The round limit: does it end the block or the whole Go? Proposed: the whole Go | Accepted in part. The gap is fixed: the block ends, the next block runs, the queue drops and held Space stops when the Go ends; a stored case covers it. Ending the whole Go is not taken: Python's `while` ends at the limit and the next block runs, so the game would need hidden library state to differ (`ADR-0044` point 14) |
| 3 | Finding the saved file by name can overwrite another program after rename and undo | Accepted. The current program keeps the saved id; undo carries it; `saved_id` in version 2 (`ADR-0044` point 15) |
| 4 | Hiding block heads when loops are locked can join rules across old block edges | Accepted. Blocks keep their edges; only a single once-block loses its head; the head offers only allowed ways (`ADR-0044` point 16) |
| 5 | Checks U1, U2, U8, U12 describe the drawers | Accepted. Rewritten for selection, choices, explanations and the owner's badge. The vocabulary rows in `design/visual-language.md` are added in block 4.21e when the controls are drawn, as 4.21a did |
| 6 | Drag targets: a half or the whole rule; Do-first on a new slot | Accepted. The whole rule is the target (`ADR-0023`); either kind starts a rule on the slot by drag; tap shows When first |
| 7 | Telemetry could miss block moves, loads and undo; `blocks` optional | Accepted. Sent on every change to what runs; `blocks` on every event from 4.21e; after locks; the size limit kept |
| 8 | The chalk example does not work mechanically | Accepted. Replaced with the reviewer's verified wall-left/wall-right case, in the design and the curriculum, and as stored cases |
| 9 | The test maze could replace the real attempt | Accepted. A play of its own; no telemetry attempt; Done resumes the maze unchanged; a test win's note defined |
| 10 | Seven rules in two blocks need a defined case; joined rules are 94 high | Accepted. U6 names the program: seven plain rules, both heads, block 1's slot; six with five joined |
| 11 | "Exactly one" against "nothing selected"; how Programs and name entry close | Accepted. Zero or one; Programs has Back; Esc's order covers test Go, name entry, box, Programs, selection |
| 12 | Banners leave live contradictions (`ADR-0041` point 1, `ADR-0024` one loop card, `capabilities.md` limit 30 and progress) | Accepted. Banners extended; catalogue notes point to the current rules |
| Note | Core-rule 3: the telemetry fields were written in two places | Accepted. The editor design now points to `design/telemetry.md` |
