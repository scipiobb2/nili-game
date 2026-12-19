# Design batch review, 2026-12-19

**Status:** closed. Batch: `ADR-0036`, `ADR-0037`, `ADR-0038` and `design/maze-research.md`
(blocks 4.8 to 4.10), as committed in `9ad839b`. All fourteen findings fixed in one commit;
each code fix's test was seen to fail on a planted break (six breaks; one escaped at first
and its test was strengthened). Suite: 237 Godot tests, all passing, 8 warnings as before.

## Run 1

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high` (from the
  config; the applied effort is not independently reported). Kind `acceptance`. Session
  `01a28f3d-6411-7541-8424-e8e862855c53`. Evidence in `run-1/`; brief `brief.txt`; the
  four batch files attached.
- An earlier launch stopped before running: "Output and root-request paths must be
  absolute". Rerun with absolute paths.
- Codex found no determinism or privacy breach and recommended fixing the replay contract
  first.

| # | Finding | Disposition |
|---|---|---|
| 1 | Old recordings rebuild with the E1 levels' new difficulty | Fixed: a record without `maze_difficulty` reads as `-1`; golden test on `e1_maze_1`; rebuilding a newer maze names the level file and `maze.tres` of the build in `app_version` (`ADR-0036`, `design/telemetry.md`) |
| 2 | A fixed-seed level records no seed | Fixed: the game keeps the seed it built from; scene test with seed 7 |
| 3 | `V` or `L` erases what was seen and the exit's light | Fixed: a new sight carries over what was seen and the reveal; unit and scene tests |
| 4 | Decoy "ends within 4" but the code checks any tile; plan said "from 60" | Fixed the wording to "comes within", the plan to "preferred", and the fallback when no candidate has one |
| 5 | The research table's metrics differ from the shipped score | Fixed: labelled as proposed; the analyzer and `maze.tres` are the single definition |
| 6 | Child-facing effects written as settled | Fixed: the view and memory-load claims and the score's meaning labelled hypotheses |
| 7 | Plan block 4.12 placed looks per level, the ADR left it to the ladder | Fixed: 4.12 nominates; placement is 4.1x |
| 8 | A picture mask was called a skin | Fixed: masks and islands are generator changes; a style keeps every move |
| 9 | Research said chalk handles loops; today's chalk is one mark per tile | Fixed the research wording |
| 10 | Research described the old generator as today's; R-list seed promise unqualified | Fixed: dated "before 2026-12-19"; `requirements.md` qualifies by level, difficulty and config |
| 11 | "Move the goal only" was said to give no decoys | Fixed: "no control over how often a decoy occurs" |
| 12 | The lab cannot pick any difficulty; `]` closed the win screen | Fixed: steps of 10 documented; difficulty keys do nothing while the win screen or map editor is up; scene test |
| 13 | A new style file alone does not appear in the lab | Fixed: the registration steps are in `ADR-0037` and `MazeStyle`'s doc |
| 14 | Web timing and Blocks in greyscale were claimed, not recorded | Fixed: web timing marked unmeasured and added to block 4.12; greyscale Blocks shot added and seen |

No follow-up run: each fix is a wording change or is pinned by a test seen to fail.
