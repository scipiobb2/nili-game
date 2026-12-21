# Push review, 2026-12-21

**Status:** closed. Two runs. Reviewed code commit: `5997172`. 5 findings: 4 fixed, 1
deferred.

## Scope

`0e321c6..0ba770d`: block 4.36, the easy goal at a dead end (`ADR-0050`). Log in `log.txt`,
diff in `diff.patch`. Then a focused follow-up on the fix commit `5997172`.

## Runs

Both: target Codex, model `gpt-6.3-astra` (verified by `review.py`), effort `high`
(configured; applied effort is not independently reported), kind `acceptance`.

| Run | Brief | Reviewed | Codex session | Result |
|---|---|---|---|---|
| 1 | `brief.txt` | `0ba770d` | `01a298f7-7f94-76b2-bd15-de51370c84fe` | 4 findings, and a wrong line in the play-check record |
| 2 | `brief-2.txt` | `5997172` (`diff-fixes.patch`) | `01a298fc-bef0-78e0-91e6-8d4bc7d29a05` | 1 finding, low |

Desktop links: `codex://threads/<session>`.

## Dispositions, run 1

| # | Finding | Disposition |
|---|---|---|
| 1 | Medium: settings without the new key would make version 2 mazes while saying version 1 | Fixed: the setting defaults to off; `maze.tres` turns it on; a test asserts the default |
| 2 | Medium: the tie rule was untested | Fixed: 15 x 9, seed 19, difficulty 0 must give (29, 9), not (23, 15); seen to fail with ties reversed |
| 3 | Low: the old-maze test accepted any count behind the flag | Fixed: run `a855cfaf`'s maze pinned tile for tile, exactly 14 behind the flag |
| 4 | Low: an untyped failure list | Fixed |
| — | The play-check record said the flag opens above; Codex's model said left | Fixed: rebuilt, the flag at (41, 23) opens only to the left; record corrected |

## Dispositions, run 2

| # | Finding | Disposition |
|---|---|---|
| 1 | Low: the new fixture `RUN_A855CFAF` and `_drawn()` use untyped arrays | Deferred to block 4.26's commit, with its own review before its push: a typing fix to a test, and `5997172` stays the reviewed commit. Fix: declare them `Array[String]` |
