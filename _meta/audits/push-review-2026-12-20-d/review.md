# Push review, 2026-12-20 (d)

**Status:** closed. Four runs. Reviewed code commit: `e895ce1`. 23 findings: 21 fixed, 1
fixed as a governance rule with its own review, 1 deferred.

## Scope

`20ae2be..HEAD` without `_meta/audits/`: from `ace0a22` (push review `-c`'s fixes, pushed
unreviewed) to the exit cards. 63 files; log in `log.txt`, diff in six parts. Then three
focused follow-ups, each on the fix commit before it.

## Runs

All: target Codex, model `gpt-6.3-astra` (verified by `review.py`), effort `high`
(configured; applied effort is not independently reported), kind `acceptance`.

| Run | Brief | Reviewed | Codex session | Result |
|---|---|---|---|---|
| 1 | `brief.txt` | `20ae2be..55cab52`, six diff parts | `01a295d0-f84f-7841-ab03-584cf3f3ae57` | 13 findings |
| 2 | `brief-2.txt` | `d730846` (`diff-fixes.patch`) | `01a295dc-c7a2-7092-826c-7fe635926633` | 6 findings |
| 3 | `brief-3.txt` | `05701d5` (`diff-fixes-2.patch`) | `01a295e2-9de1-77c1-bb13-a8ca0b8f65b0` | 3 findings |
| 4 | `brief-4.txt` | `e895ce1` (`diff-fixes-3.patch`) | `01a295e5-f9c0-7a00-be47-d6cafb9020cb` | 1 finding, low |

Desktop links: `codex://threads/<session>`.

## Dispositions, run 1

| # | Finding | Disposition |
|---|---|---|
| 1 | Esc left the hero's reach locked | Fixed in `d730846`: `stop_repeat` ends the Go in the core |
| 2 | New maze lost the Test tab's reach | Fixed: one `_maze_header` for both headers |
| 3 | Python accepted a negative reach | Fixed: `_check_reach` at construction and in `set_reach` |
| 4 | Driver parse check passed a crash | Fixed: non-zero exit or `SCRIPT ERROR` fails, output shown; seen to fail with stand-ins exiting 137 and printing a script error |
| 5 | A top-bar name survived "Save as new" | Fixed: cancelled when the saved program changes |
| 6 | `ace0a22` was pushed unreviewed | Fixed as a rule in `review-briefs.md` (`fe9c3fb`, scope review `reviewed-commit-rule-review-2026-12-20/`, clean) |
| 7 | Python compared reports, not the kept map | Fixed (final map), then strengthened in runs 2 and 3 |
| 8 | No chalk-on-route case | Fixed: a detour case and a no-route case |
| 9 | No known-exit, unknown-shortcut test | Fixed |
| 10 | Header expectations taken from the code | Fixed: exact keys and a chosen reach (5), strengthened in run 2 |
| 11 | Board test could not see early reveals | Fixed: a timed two-step test |
| 12 | Goal order not tested on a growing last step | Fixed |
| 13 | Untyped arrays | Fixed |

## Dispositions, run 2

| # | Finding | Disposition |
|---|---|---|
| 1 | A refused lamp change still reached the board | Fixed in `05701d5`: the lab and the board go back to the hero's reach |
| 2 | Python checked only the final map | Fixed, then replaced in run 3's fix |
| 3 | The chalk detour was not longer | Fixed: the lower way is six steps against four |
| 4 | Test-tab headers partly unchecked | Fixed: first run, restart and new maze against keys written in the test |
| 5 | Playback test checked memory only | Fixed: `is_hidden` too |
| 6 | Negative reach could change state first | Fixed: knows, effects and reach unchanged |

## Dispositions, run 3

| # | Finding | Disposition |
|---|---|---|
| 1 | Switching the sight mid-playback showed later tiles (a bug added by run 2's fix) | Fixed in `e895ce1`: a sight switch changes only the drawing |
| 2 | Library-made map copies can be spoilt and mended unseen | Fixed: the check reads each library's map from outside after every move, bump and reach change |
| 3 | The rollback test did not check the marked size | Fixed |

## Dispositions, run 4

| # | Finding | Disposition |
|---|---|---|
| 1 | Low: the dark-tile test switches sight before its first darkness check, so a tile lit (not remembered) early by the first step would pass | Deferred to block 4.26's commit, which gets its own review before its push. Fixing it now would need a fourth follow-up for one assertion, and `e895ce1` stays the reviewed commit. Fix: check `is_hidden(found_late)` just before switching sight too |

## Every planted break

Each new or strengthened check was seen to fail on a planted break, restored from a saved
copy: listed in the commit messages of `d730846`, `05701d5` and `e895ce1`.
