# Design batch review, 2026-12-19 (c): the rule editor at scale

**Status:** run 1 dispositioned; focused follow-up run 2 below. Batch: `design/rule-editor.md`
and `ADR-0041` (block 4.21, commit `92251b0`), and `ADR-0040` (written at the end of
session 6, not reviewed then).

## Model

Announced to the owner's session as Codex `gpt-6.3-astra`, effort `high`, from
`~/.claude/tools/agent_interop/config.json`. The run verified `gpt-6.3-astra`; applied
effort is not independently reported.

## Run 1

Session `01a28fe8-fb10-7ae0-b9f4-92956ae50d8d`; brief `brief.txt`; evidence `run-1/`.
Sixteen findings: 3 high, 10 medium, 3 low. All accepted.

| # | Finding | Disposition |
|---|---|---|
| 1 | Unfinished rules had no execution contract: a comment then `elif`, or a loop of comments, is invalid Python | Design section 2, "Which rules run": a rule runs when on, finished and not locked; others leave checks, chains and the no-rules note; numbers kept; `pass` for an empty loop body. The code in progress already did this (`Rule.runs`) |
| 2 | Esc had two jobs during a Go | Section 1, "Esc does one job at a time": a playing Go first, then picker, chosen card, drawer. Checklist U16 |
| 3 | Hiding locked cards did not stop a kept program using them | Section 5: the level's list in `LevelData`; a kept rule with a locked card shows "locked" and does not run; a locked loop runs the list once with a note; checked before every Go; undo included. Build in 4.21b |
| 4 | Fixed positions conflict with hidden cards | Section 1: "stable relative order"; a new card may push later cards along |
| 5 | The two-tap check had no overflow rule | Drawer scrolls on its own; U1 now allows scrolling |
| 6 | Number sensors in the When drawer | Only yes-or-no cards are conditions; number sensors and L7's report sit in a Compare card's slot; an empty slot is unfinished |
| 7 | "A rule's half" narrowed `ADR-0023`'s whole-card target | Whole card is the target; the card's role picks the half, which is outlined |
| 8 | Repeat & join cards had no tap or drop rules | A table of targets per card, with an empty program, swapping loops, the first rule and cancelling |
| 9 | Repeat lost its count control between 4.21a and 4.21b | 4.21a keeps "−" and "+" as icon buttons, range 2 to 20, start 2 |
| 10 | U11 left out "too late" and other states | U11 lists rule, unfinished, locked, off and loop-head states |
| 11 | The Python check was described as running every program | Section 6: a fixed set of stored cases; each new card adds a case at each end of its range, and one with an unfinished rule; U8 changed |
| 12 | Values had no replay, history or telemetry format | Section 4: value stored in the rule, undo copies and run events; telemetry as a number or fixed name; round-trip test; `design/telemetry.md` in 4.21b |
| 13 | "New" badges had two expiry rules | Section 5: her list (until placed) and the owner's (until the drawer is opened), kept apart; first launch counts all as seen; save version moves on, keeping honey |
| 14 | `ADR-0040`'s "rest of the catalogue" left out B and L entries; no draw policy for random choice | Block 4.27 names B2 and L3 to L9; block 4.22 must settle the seed source and draws only with two or more ways |
| 15 | Loop pictures assigned to two blocks | 4.21a draws prototypes with vocabulary rows (`design/visual-language.md`, added); 4.1z revises them after play |
| 16 | The checklist let a screenshot settle comprehension | U13 checks the approved words automatically; understanding moved to the questions for play; "She already knows" reworded |

Also fixed: the plan's "You are here" line, which still named 4.21 as next.

## Run 2 (focused follow-up)

Session `01a28fee-5c4c-7433-b8f2-cea306a966ba`; brief `brief-2.txt`; evidence `run-2/`.
Verdict on run 1: 11 resolved, 5 partly (3, 6, 8, 10, 14). Eleven new findings, which also
cover the partly resolved ones. All accepted and fixed by targeted edits:

| # | Finding | Disposition |
|---|---|---|
| N1 | A seed with the attempt number changes rolls on "Play again" | Plan block 4.22: the random state starts from the maze's seed alone |
| N2 | A locked loop runs once but its code shows four passes; a locked "otherwise" had no form | Section 5: the loop line becomes a comment and the rules are unindented; a locked "otherwise" locks its rule; stored Python cases for both; view table rows |
| N3 | No boundary for the lab's "all cards" | Section 5: owner mode ("all") and her mode ("this maze's"), kept on the device, each with its own "new" list |
| N4 | Compare cannot take the scout's report | L7's place deferred to block 4.20; removed from Compare |
| N5 | Compare's empty slot broke the starting-value check | Exception written in section 4, U9 and `ADR-0041` |
| N6 | The new-rule slot had two meanings for loops | `ADR-0041` and section 2: only When and Do cards start a rule there |
| N7 | Overlapping states had no display order | Section 2: "locked", else "not finished", else "off", else the Go's result; a test per mix |
| N8 | The no-rules note could ask for the impossible | Section 2: the old note only with every switch off; otherwise it names the rule and why |
| N9 | Esc could close Workshop's always-open drawer | Section 1: the drawer closes on Esc only in Column |
| N10 | Two sources for display words | The vocabulary's Word column is the authority, corrected to the built words; `CardCatalogue` must match it by test; U13 changed |
| N11 | The plan copied the checklist's numbering | The plan now names the checklist section |

No third run: each fix is a narrow edit answering one quoted finding, and the review rule
asks for a focused follow-up rather than an author and judge loop. The batch is closed.
