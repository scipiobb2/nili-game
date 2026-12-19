# Push review, 2026-12-19 (b): session 7's commits

**Status:** run 1 dispositioned; every finding fixed and checked. The push waits for the
owner's yes (core-rule 7). Commits reviewed: `093d301..53234bb` (12 commits, the rule editor
design and blocks 4.21a to 4.25); the diff in eight parts in this folder.

## Model

Codex `gpt-6.3-astra`, effort `high`, from `~/.claude/tools/agent_interop/config.json`;
the run verified the model; applied effort is not independently reported.

## Run 1

Session `01a29021-55e8-7bd0-8f7f-34b675c76cd1`; brief `brief.txt`; evidence `run-1/`.
Twenty findings: 10 correctness, 6 weak tests (the reviewer ran six broken Python
variants in memory and all passed), 4 drift. Recommendation: hold the push. All accepted.

| # | Finding | Disposition |
|---|---|---|
| 1 | Opening the game wrote over a save of another version | `ProgressStore` tells missing, readable and unreadable files apart; an unreadable one is never written at startup. Test with a version-3 file |
| 2 | A hand bump left the nose pointing the old way | The view takes the core's facing right after the move, before either branch. Test over four bumps |
| 3 | A restart during a roll left the coin or spinner up | `_stop_pass` hides it. Test; a planted removal fails it |
| 4 | The game ignored the configured undo limit | The program config loads before the panel. Test with a limit of 3 |
| 5 | An unfinished rule lost its badge in play mode; the code said "no rules on" | Play rows use the same check; the code says "no rule can run yet" when switches are on. Test; golden runs regenerated |
| 6 | The unfinished-rule hint could name a deleted rule | The hint is worked out again after every edit. Test |
| 7 | A move refused during a Go still moved the selection | Remove and both moves check the lock first. Test |
| 8 | Undo left the count picker marking the old count | Undo and leaving edit mode close the picker. Test |
| 9 | Two open games dropped each other's seen cards | Every write merges the saved list; reset still replaces it. Test |
| 10 | A blocked step counted as a move | `moves` counts only moves made; the bump event stays |
| 11 | Turn left and wall on my right had no stored case | Two cases; a test fails if any card has no stored case |
| 12 | The bump test could not see an extra visit | A case and a unit test bump on the start, then ask "been here" |
| 13 | A hidden roll or another seed-0 start word passed | A seed-0 case with a corridor then crossroads; a unit test pins the picks down, up, up |
| 14 | An always-true exit sensor passed | Two cases pair the sensor with "chalk it" |
| 15 | The undo test checked only the end | It compares the program after every undo |
| 16 | No test for turns and bumps in the Go queue's count | A scene test feeds a turn and a bump to the playback |
| 17 | Card words, drawer order and code widths were checked loosely | Words are matched by card through the vocabulary's Code column; the Do order and When sections are pinned; the width test measures the line's own room |
| 18 | `ADR-0042` said a step bumps on chalk and that chalk does not block it | Point 3 corrected; a stored case shows a step crossing chalk |
| 19 | Procedures named old controls and card places | Screen map, editor and random procedures corrected |
| 20 | Untyped arrays in new code | Typed: the roll's names, the picker's values, the held card |

The reviewer's six broken Python variants were replayed against the new cases: each now
fails the check (turn left turning right, wall on my right always false, a bump adding a
visit, a hidden roll on one way, another seed-0 start word, an always-true exit sensor).
Suite green, 324 tests.

No second run: each fix answers one quoted finding with a test seen to fail without it,
and the review rule asks for a focused follow-up only after material changes of design.
