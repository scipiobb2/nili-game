**Recommendation — reopen findings 4, 5, 9, 10 and 13.** Ten findings are fixed and five partly fixed. I found four additional conflicts introduced or exposed by the fixes.

1. **Map verification.** Compare tile contents as well as coordinates. Otherwise a wall mistaken for floor can pass.
2. **Passage solver.** Make the proposed program expressible with available cards. The current editor cannot express its fallback.
3. **Replay.** Keep exact replay in the run log, or extend telemetry to record the new inputs. I recommend the run log.
4. **Records.** Correct the remaining conflicting instructions before marking the review closed.

## 1. The original 15 findings

`Exploring` means `design/exploring-in-the-dark.md`. `Plan` means `_meta/plans/bootstrap.md`. `ADR` identifies a decision record in `_meta/decisions/`.

| # | Finding | Verdict | Reason |
|---|---|---|---|
| 1 | Deterministic lamp changes | **Fixed** | Exploring 53–60 restricts changes to between Gos, records reach and defines restart behaviour. |
| 2 | Map ownership | **Fixed** | The visible-maze and lamp-prototype decisions, ADR-0011 and ADR-0038, line 10, explicitly identify when the old rules expire. |
| 3 | Map timing and playback | **Fixed** | Exploring 45–65 defines initial lighting, movement, scouting, restart and event-by-event playback, including full-map coverage. |
| 4 | Python map verification | **Partly fixed** | Exploring 66–69 requires known tiles after each event, but never explicitly compares what each tile contains. |
| 5 | Passage solver | **Partly fixed** | The passage-mark decision, ADR-0049, lines 15–33, specifies counting, fallback, ties and the round limit. Its program still requires an unavailable `else`. |
| 6 | Scouting progress | **Fixed** | The pet decision, ADR-0048, lines 16–20, covers the loop, queue, log and Python check, including unsuccessful sends. |
| 7 | Looking ahead versus discovering | **Fixed** | Exploring 31–38 separates discovery from reading and gives the five-step remembered dead-end example. |
| 8 | Exit routing | **Fixed** | Exploring 112–123 defines chalk, reversing, tie order and the no-route outcome. |
| 9 | One step per pass | **Partly fixed** | Exploring 113–117 and Plan 611–614 correct the execution rule. `design/curriculum.md:110` retains the old wording. |
| 10 | Pet direction, range and result | **Partly fixed** | ADR-0048 defines the behaviour, but `design/capabilities.md:133` still specifies a different call and range. |
| 11 | Looking back versus missed rules | **Fixed** | Exploring 102–105 explicitly separates unexplored branches from block 4.15's missed-rule feedback. |
| 12 | Numeric conditions | **Fixed** | Plan 485–490 includes the allowed values, default, picker, persistence, undo, Python, run events and validated numeric telemetry. |
| 13 | Lamp instructions | **Partly fixed** | The default-lamp decision, ADR-0046, lines 12–14, corrects the controls and persistence. Lines 26–28 and the plan still contradict it. |
| 14 | Answered catalogue decisions | **Fixed** | `design/capabilities.md:351–361` records the answers and distinguishes the owner's lamp choice from the recommended map behaviour. |
| 15 | Untested teaching claims | **Fixed** | ADR-0046:46–48 and ADR-0049:37–39 explicitly label both cited predictions as hypotheses. |

## 2. Remaining and new conflicts

Ranked by severity. Each entry identifies whether it continues an original finding or raises a new one.

### High

**1. The proposed passage program cannot be built — original finding 5.**

`Exploring:170–172`

> “came into a known place by a new way, turn back; otherwise, take the least-used way.”

`_meta/decisions/ADR-0025-otherwise-per-rule.md:14–15`, the decision defining Otherwise

> “In code a chain is `if` followed by `elif` lines”

`design/capabilities.md:231`

> “Last otherwise: runs only when nothing earlier in its chain did” — `else`

The proposed second action needs an unconditional fallback. Today's Otherwise requires another condition. `game/src/entities/rule.gd:84–86,102–104` confirms this.

- **Example.** At the start, the arrival condition is false. An action with an empty condition is skipped, so the hero stays put.
- **Fix.** Include Last otherwise in block 4.34, or specify a complete program using existing conditional cards. I recommend Last otherwise because it expresses the intended algorithm directly.

**2. Exact map replay is promised through telemetry without recording its inputs — new.**

`Exploring:45–47`

> “the playback, the run log, telemetry's replay and both hero libraries see the same order”

`design/telemetry.md:169–172`

> “Apart from telemetry, the game keeps one local file per run”
>
> “It is never sent and is not telemetry”

Plan 605–609 adds starting reach to the run log. The telemetry event list at `design/telemetry.md:81–101` has no initial reach, reach-change or pet-return event. The current sink at `game/src/data/telemetry_sink.gd:119–138` filters the core stream.

- **Example.** Two players walk the same route. One increases reach to five before pressing Go. Their movement records match, but their maps differ.
- **Fix.** Specify the local run log as the source of exact map replay. Extend telemetry only if a named learning question requires it.

### Medium

**3. Map equality can still miss incorrect tile contents — original finding 4.**

`Exploring:66–68`

> “stored cases that compare the known tiles, walls included, after each event”

`Exploring:200`

> “The hero's map: tile to what is there”

The check does not explicitly require equality of the dictionary's values.

- **Example.** Both libraries remember coordinate `(4, 2)`. Godot stores a wall and Python stores floor. Comparing known coordinates passes.
- **Fix.** Require equality of every coordinate and its tile type after each event. Plant a wrong-type failure alongside the forgotten-wall failure.

**4. The pet has two incompatible public calls — original finding 10.**

`design/capabilities.md:133`

> “`scout(5)`”
>
> “what it lit within 5 steps joins the hero's map”

`ADR-0048:12–15`

> “`hero.send_pet()` with no argument”
>
> “after 5 steps”
>
> “it lights the tiles next to it”

- **Example.** In a straight corridor the proposed pet walks five steps and reveals a sixth floor tile. The catalogue suggests a five-step limit on discovery.
- **Fix.** Change catalogue entry L7, the scouting action, to `send_pet()`. Distinguish walking five steps from lighting one additional step.

**5. The new pet log cell is absent from the telemetry contract — new.**

`Exploring:89–90`

> “the log strip (a pet cell, showing how many tiles it added)”

`design/telemetry.md:136`

> “`kind`: `move`, `bump`, `chalk`, `goal`, `go`, `turn_left` or `turn_right`”

The existing test at `game/tests/unit/test_telemetry_sink.gd:353–355` requires the allowed telemetry kinds and log-strip kinds to match.

- **Example.** Adding `pet` to the strip alone fails that test. An unrecognised cell kind also causes the sink to drop its opening event.
- **Fix.** Include `pet` in both lists and the telemetry record during block 4.35. Keep the discovery count in the local cell.

**6. The passage guarantee assumes a clean start — new.**

`ADR-0049:15–16`

> “each time the hero goes through a passage end, leaving or arriving, that end gets one more mark, up to 2.”

`ADR-0049:31–33`

> “Trémaux's method reaches the goal in any finite maze.”

`game/src/logic/manual_play.gd:95`

> “Go: starts a run of the hero's program from where it stands”

The method's guarantee does not extend to arbitrary marks accumulated before the program starts.

- **Example.** In a three-tile corridor, walk from the start to the middle and back by hand. The only entrance at the start now has two marks. The proposed program cannot leave, although the exit is reachable.
- **Fix.** State that the guarantee assumes a reachable exit, fresh marks and uninterrupted execution of the method. Test a manually pre-marked start separately.

**7. The plan requires discoveries to be revealed in every sight mode — new.**

`Plan:608–609`

> “The view reveals tiles with the event that found them, in every sight mode.”

`Exploring:39–41`

> “Full map, remembered lamp or lamp only decide what is drawn, never what the hero knows.”

`game/src/views/world/sight.gd:73–77`

> “if mode == Mode.FULL or _all_revealed or _lit.has(tile):”
>
> “return false”

The plan conflates updating the hero's knowledge with revealing tiles to the player.

- **Example.** In full-map mode the player already sees the exit before the hero discovers it. In lamp-only mode remembered tiles outside the lamp remain hidden.
- **Fix.** Require event-by-event knowledge updates in every mode. Apply each mode's visibility rules separately.

### Low

**8. The curriculum retains the old movement limit — original finding 9.**

`design/curriculum.md:109–110`

> “walks it straight there over known tiles, one step a pass.”

`Exploring:113–115`

> “each time the action runs”
>
> “two such rules in one pass make two steps”

- **Example.** Two matching exit rules move twice in a pass when the exit is three tiles away.
- **Fix.** Describe the curriculum example as a single-rule repeat, with one step each time the action runs.

**9. The lamp default still contradicts the saved sight choice — original finding 13.**

`ADR-0046:13–14`

> “The sight she picks is kept when she moves on to the next maze.”

`ADR-0046:27–28`

> “the game opens every level in the lamp”

`Plan:598,764`

> “every level opens in the lamp”

`game/src/views/ui/maze_lab.gd:115–123` resets difficulty and size on a new level and retains sight.

- **Example.** Select Full map, then enter the next maze. Full map remains selected.
- **Fix.** Replace all three remaining claims with “The game launches in the remembered lamp. Changing levels preserves the selected sight.”

## Review disposition

`Plan:593` says “15 findings, all fixed in the records.” **Correct that closure statement** after dispositioning this follow-up.

I recommend settling map verification and replay before building block 4.32, the hero's map. The passage-program blocker belongs before block 4.34.

All nine snapshots were read through `review_files.read_file`. I checked the relevant earlier records, implementation and existing tests. **Unverified:** runtime behaviour of the proposed features and the reported 366-test result. I did not run the suite, delegate, access the web or change files.

I can walk through the findings by number as an interview.