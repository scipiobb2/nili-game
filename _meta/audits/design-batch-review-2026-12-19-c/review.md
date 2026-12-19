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
