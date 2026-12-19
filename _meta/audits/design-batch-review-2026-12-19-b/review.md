# Design batch review, 2026-12-19 (b): the capabilities catalogue

**Status:** closed. Batch: `design/capabilities.md` (block 4.16), first draft in `a8eb8f3`.
Two runs; all findings fixed in the catalogue, with one plan reference corrected. No code
changed.

## Model

Announced to the owner as `gpt-6.2-astra`; the tool's pin had been changed to
`gpt-6.3-astra` in `~/.claude` during the session (commit `16c6670`). Both runs used and
verified `gpt-6.3-astra`, effort `high` from the config (applied effort not independently
reported). The announcement was stale, not the run.

## Run 1

Session `01a28fbc-30ec-7280-9f65-4db6878dc31b`; brief `brief.txt`; evidence `run-1/`.
Twenty findings. All accepted and fixed in the revision:

| # | Finding | Disposition |
|---|---|---|
| 1 | Random choice cannot fire: no condition holds at a fork | First slice pairs W4 with D13 |
| 2 | Random walking promised to solve every maze | Now: no promise within the round limit |
| 3 | Godot and Python number ways in different orders | R section requires one order, shared seeded draws and an equality test |
| 4 | "On the exit" can never fire | W10 is now "the exit is next to me" |
| 5 | Breadcrumbs treated as passage marks | W9 needs K3; selection rules added to Tarry and Trémaux |
| 6 | Turns and waits stop "repeat until stuck" | New X1 entry; listed as a need of each affected entry |
| 7 | Step forward reopens `ADR-0010` | Said in B1 and open decision 4 |
| 8 | Crossroads and "been here" defined wrongly | Two or more ways; visits before this arrival |
| 9 | The method ladder overstated guarantees | Table by assumptions, operations and promises |
| 10 | Look-ahead lacks return values | A Returns column; numbers need S8; build sizes raised |
| 11 | Basic capabilities missing | S5, S6, W7, W13, W14, K10, K11 added |
| 12 | No build sizes for random options and world elements | Added |
| 13 | World objects break the bear's edited route | X3 added |
| 14 | Timed hazards need a clock | X2 added |
| 15 | End turn and nested loops undefined | S11 and S15 say what they reopen |
| 16 | Probability claims beyond the paper | Trimmed |
| 17 | Framework table overstated | Engine versus she-programs columns |
| 18 | Micromouse and card-limit references | Qualified |
| 19 | Teaching outcomes read as settled | Turned into questions for play |
| 20 | Colour alone carries meaning | Colour always paired with shape |

## Run 2 (focused follow-up)

Session `01a28fc0-d424-7ca0-a8e5-ad0dbdb09f44`; brief `brief-2.txt`; evidence `run-2/`.
Verdict on run 1: 13 resolved, 7 partly. Eleven new problems from the revision. All fixed
by targeted edits:

| # | Finding | Disposition |
|---|---|---|
| N1 | The chalk sensor was named like the chalk action | `is_chalked_here()` |
| N2 | The exit sensor had no action to reach the exit | D14 `step_to_exit()`, in the first slice |
| N3 | Looking ahead came before facing in the first slice | Facing moved before looking ahead |
| N4 | Signs had circular needs | D15 reads into K10; W13 compares the note; E17 needs nothing |
| N5 | Chalk sealing promised too much at crossroads | Limited to branches walked into; needs a crossroads choice |
| N6 | "Turn back" cannot wind a thread | D16 added; K5 needs it |
| N7 | Map needs for planning disagreed | Exploring versus planning; shortest on the known map |
| N8 | "Always" and `else` behave differently | S5 always; S16 last otherwise |
| N9 | Ending a pass is `continue`, not `break` | S11 maps `return`, `continue`, `break` |
| N10 | The queue check was described wrongly | X1 separates the pass check from the whole-Go check |
| N11 | A plan reference pointed at the renumbered S11 | Plan block 4.20 now points at S14 |
| Partly 5, 9 | Selection and backtracking rules | Added to the Tarry and Trémaux rows |
| Partly 10 | Range and missing results of look-ahead | A working rule for all L entries; L7's report defined |
| Partly 11 | Reading a sign | D15 |
| Partly 16 | "A die remembers is common" | Now "familiar, not measured there" |
| Partly 17 | Breadcrumbs counted as programmed data | Moved to engine; reads and writes listed apart |
| Partly 19 | "Fun", "simple", "wanting tricks" | Reworded |

No third run: the run-2 fixes are narrow edits that each answer one quoted finding, and the
review rule asks for a focused follow-up rather than an author and judge loop. The owner's
review of the catalogue's decisions follows.
