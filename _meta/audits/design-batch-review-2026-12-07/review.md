# Design-batch review, 2026-12-07

**Status:** open. Six findings fixed; findings 1 and 3 wait on the owner.

## The batch

The outer-loop `/design` of 2026-12-07: ADR-0021 (the Go queue and the first Repeat card),
ADR-0022 (mechanics first, ladder later), the amendment note on ADR-0013,
`design/curriculum.md`, and that day's plan changes (blocks 4.1q to 4.1x). Brief:
`prompt.txt` (from `_meta/review-briefs.md`, Design batch).

## Run 1: timed out

Target Codex, model `gpt-6.1-sol`, effort `high` (configured). Kind `acceptance`, 5 files
attached. Codex session `01a25335-14eb-7b62-a523-950e38585aba`. Stopped by the tool's
900-second limit with no result (`console.log`, `run-1/`).

## Run 2: refused before launch

Asked for `--timeout 1800`; `review.py` refused: "Timeout is outside the configured
bound" (900 seconds, `~/.claude/tools/agent_interop/config.json`). No run folder.

## Run 3

- Same target, model (verified by `review.py`) and effort. Codex session
  `01a25343-bfc9-7623-b83c-3201ea2543a1`. Evidence in `run-3/`. An earlier launch failed
  on unquoted paths before running (`console-3-argparse.log`).
- 32 files attached: `CLAUDE.md`, the core rules, the plan, every decision record and
  design note.
- **The tool's read check failed:** "The reviewer did not read 27 of the 32 files it was
  given". The reviewer read the 5 batch files from the attached snapshots and the rest
  from the live project with its own commands, which the check does not count. Its
  quotes from those files were checked against the disk and match: `design/vision.md`
  line 127, `design/requirements.md` lines 84 and 134, ADR-0020 line 24, the plan's
  exclusions. Whether this run counts as the core-rule 12 review is the owner's call.

## Dispositions

| # | Finding | Disposition |
|---|---|---|
| 1 | High. A queued Go and Esc have no defined meaning during a Repeat ×N run | To the owner |
| 2 | High. The loop cards have no step limit; two rules can move the hero back and forth forever | Fixed: block 4.1v requires a core-enforced step limit, settled before it is built |
| 3 | Medium. Ladder planning (4.1x) starts before "end turn" can be played, against ADR-0022 | To the owner |
| 4 | Medium. The two-levels-per-mechanic rule versus owner-only prototypes | Fixed: ADR-0022 says prototypes are exempt; the rule applies when a mechanic reaches the player |
| 5 | Medium. Requirement R10 still asks for Replay focused, which brings the Space bug back | Fixed: R10 now names the buttons, their keys and no focus |
| 6 | Medium. The plan called the `/design` closed before its review was dispositioned | Fixed: the position row says the review is open on two points |
| 7 | Low. The plan's exclusions still list repeat and if | Fixed: the exclusion is narrowed and points to the rule and loop blocks |
| 8 | Low. "Python's `for` never" grows its count is too broad | Fixed: narrowed to a fixed `range(N)` |

Recorded, not acted on (text the batch did not touch): the same exclusions list still
defers procedural mazes, which block 4.1c built; `game_root.gd` has a doubled doc comment
above `_hand_over_to_bear`.
