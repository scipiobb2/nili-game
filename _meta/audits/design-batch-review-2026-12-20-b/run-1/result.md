**Recommendation: resolve findings 1–4 before building the hero’s map (block 4.32).** The remaining findings can wait until their respective builds.

I found 15 issues. The first four affect the shared simulation.

1. **High — Determinism.** Changing lamp size during playback could change a run. Apply changes between passes, or lock the control during Go.
2. **High — Map ownership.** Earlier decisions still say sight affects drawing alone. Amend them to distinguish the current prototype from the planned simulation.
3. **High — Map timing.** A two-move pass could reveal its destination too early. Record discoveries with each move, or reconstruct them during playback.
4. **High — Python verification.** Two libraries could remember different tiles and still pass today's tests. Compare their maps directly.
5. **High — Passage marks.** The proposed cards cannot express the complete backtracking method. Add the missing choice or narrow the guarantee.
6. **High — Pet progress.** A successful scouting trip could still cancel queued Gos. Use one progress definition throughout.
7–12. **Medium — Card behaviour.** Resolve map range, chalk, rule order, scouting, missed turns and numeric parameters before their builds.
13–15. **Low — Records and playtest claims.** Correct the lamp instructions, decision status and claims about what the child understands.

## Findings

File references below use `ADR` for a decision record in `_meta/decisions/`. `Exploring` means `design/exploring-in-the-dark.md`. `Plan` means `_meta/plans/bootstrap.md`.

### High severity

**1. Lamp changes lack a deterministic execution point.**  
`ADR-0047` (the hero’s map), lines 18–20 · `_meta/core-rules.md:44–45`

> “a change mid-run is a core event.”

> “Same level and same program give the same run.”

Recording a change does not define when it takes effect. The current keyboard handler accepts lamp changes during playback (`game/src/views/game_root.gd:836`, `game/src/views/ui/maze_lab.gd:322–323`).

- **Example:** Pressing L during a repeated program could reveal the exit before different passes at different playback speeds.
- **Fix:** Treat reach changes as ordered simulation inputs. Apply them at a defined pass boundary and replay them there. Define restart behaviour too.

This is a **core-rule 9 risk**, rather than a demonstrated failure in the current drawing-only prototype.

**2. Two earlier decisions retain rules the new map replaces.**  
`ADR-0011` (visible maze), line 10 · `ADR-0038` (lamp prototype), lines 10, 21–23 · `ADR-0047:12–20`

> “The hero's senses are unchanged.”

> “The rest of this record holds.”

> “the core, the hero's rules and the run do not change”

Against the new decision:

> “The map lives in the core beside the breadcrumbs”

- **Example:** A builder following the earlier banner could leave the lamp in the view and implement the new conditions separately.
- **Fix:** Mark neighbour-only sensing and drawing-only reach as the current implementation, superseded when block 4.32 lands. Keep the view switch drawing-only.

**3. The map has no defined update and playback sequence.**  
`Exploring:26–41` · `Plan:598–601` · `ADR-0030` (the way back), lines 22–26

The design requires the view to draw the core’s map without saying which moment in the run it draws.

> “the view draws the remembered lamp from it”

The earlier playback decision specifies:

> “During a playback it follows what is shown, not the core's end state”

The core completes a pass before playback begins (`game/src/views/game_root.gd:321–322`).

- **Example:** Two moves in one pass reveal the flag on move two. Reading the finished map during move one shows it early.
- **Fix:** Define initial lighting, successful moves, reach changes, restart and scouting as ordered map updates. Play back discoveries with their corresponding events.

Include full-map mode in the tests. The current view skips remembering walked tiles in that mode (`game/src/views/world/world_view.gd:132–135`).

**4. The existing Python comparison cannot prove map equality.**  
`Plan:598–601` · `ADR-0031` (hero-library verification), lines 26–31

> “both hero libraries keep the same map. No new card.”

The existing comparison checks:

> “each effect: moves, bumps and chalk marks.”

The Python test still compares `effects` alone (`game/tests/regression/test_hero_library.py:66–70`).

- **Example:** Python forgets a wall touching a lit floor. Godot remembers it. Every move still matches.
- **Fix:** Add stored cases comparing known tiles and their contents after each relevant input, including reach changes and restart.

**5. The three passage cards do not implement the promised maze solver.**  
`ADR-0049` (passage marks), lines 10–25 · `Exploring:103–109,128` · `design/capabilities.md:76,171`

> “arriving by an old one, take a passage not yet used”

> “It finds the goal in any maze”

The catalogue requires:

> “never take a passage marked twice”

The design omits what to do when every passage has a mark. It also leaves unclear who increments the marks.

- **Example:** A junction has passage counts 2, 2 and 1. No unused passage remains. The hero must leave through the passage marked once.
- **Fix:** Specify automatic or player-controlled marking, both ends of a passage, the once-marked fallback and tie order. Demonstrate a complete program on a looped maze.

The 500-round limit also prevents an unconditional promise that one Go reaches every goal. Distinguish the algorithm’s guarantee from the game’s execution limit.

**6. Scouting changes progress in only one of several places.**  
`ADR-0048` (the helper pet), lines 14–15 · `ADR-0042` (facing and turns), lines 25–27 · `design/capabilities.md:249`

> “A send that adds tiles counts as progress for ‘repeat until stuck’”

The existing decision covers:

> “for ‘repeat until stuck’ and for dropping the Go queue”

The catalogue explicitly requires:

> “The loop, the queue, the log strip and the Python check change together”

- **Example:** The pet discovers three tiles without moving the hero. The loop continues, but the screen says nothing happened and drops a waiting Go.
- **Fix:** Count newly discovered tiles from scouting in all four places. Specify the scouting event and its log entry.

### Medium severity

**7. Looking ahead both adds knowledge and reads it.**  
`ADR-0047:12–15` · `Exploring:29–35,45–51`

> “everything that looks adds tiles to the map”

> “Nothing: it reads the map”

The range of remembered information is also unclear.

- **Example:** A dead end was discovered five steps away. The lamp currently reaches two. Does the hallway card still answer yes?
- **Fix:** Separate discovery from reading. Lamp and pet add tiles. Conditions read remembered tiles, with an explicit distance limit where the card names one.

**8. The exit route lacks movement and tie rules.**  
`Exploring:77–82` · `ADR-0042:28–30` · `Plan:472–474`

> “one step along the shortest way over known tiles”

> “Senses treat chalk as a wall”

> “chalk and the way back do not matter to these cards”

The last statement concerns the existing adjacent-exit cards. It does not settle a longer route.

- **Example:** The shortest known route crosses chalk. An equally short route starts in another direction.
- **Fix:** Specify whether routing crosses chalk, whether it can reverse the last move, and what happens without a route. Use the shared up, right, down, left order for ties.

**9. One step per pass conflicts with the execution model.**  
`Exploring:77–79` · `design/curriculum.md:108–110` · `ADR-0014` (plain conditional rules), lines 12–14, 36–37

> “one step a pass”

> “Every rule whose condition holds acts.”

> “One Go can move the hero several tiles.”

- **Example:** Two enabled “exit known → head for exit” rules can both move during one pass.
- **Fix:** Say “one step each time the action runs.” Show a single-rule repeat as the example.

I confirmed that two matching movement rules make two moves in one pass in both existing Python libraries.

**10. The pet’s direction, reach and result remain ambiguous.**  
`ADR-0048:10–15,20–24` · `design/capabilities.md:133` · `Exploring:54–60`

> “one way from the hero”

> “Send a scout that walks ahead and reports”

> “nothing to read”

> “Functions that return a value”

Updating the shared map and returning a value teach different Python mechanisms.

- **Example:** At a fork, `hero.scout(5)` has no direction argument. A pet walking five steps with a lamp reaching one can also reveal a sixth floor tile.
- **Fix:** Define facing, bends, blocked sends, chalk, maximum walking and lighting distances. Describe the first version as a function that updates the map unless it returns readable data.

**11. Looking back replaces a different debugging problem.**  
`Exploring:69–70` · `Plan:331–342`

> “a side way I passed and never took”

> “a rule that says no but would have said yes on a tile the hero left earlier in the same Go”

These answer different questions.

- **Example:** A chalk rule misses the second tile of a straight dead-end corridor. There is no side way anywhere.
- **Fix:** Keep block 4.15’s missed-rule feedback separate from remembering an unexplored branch.

**12. The first numeric condition has no complete build requirement.**  
`Plan:485,738–740` · `design/rule-editor.md:208,215–224` · `design/telemetry.md:135`

> “values in rules come with the first card that takes one.”

> “A value is part of the program.”

The looking-ahead block introduces `dead_end_within(3)` without naming its allowed numbers or the required storage and event changes.

- **Example:** Within three steps and within five steps could produce indistinguishable telemetry records.
- **Fix:** Include the numeric picker, default, allowed values, save/load, undo, generated Python, run events and numeric telemetry field in block 4.26.

The telemetry field must remain a validated number under `ADR-0003` (telemetry privacy), lines 14–18.

### Low severity

**13. The lamp instructions overstate what the build does.**  
`ADR-0046` (default lamp), lines 12, 24–27 · `Plan:589–594`

> “The full map stays one switch away (`V` in the maze lab)”

> “every level opens in the lamp”

The existing test shows one V press selects lamp-only and a second selects full map (`game/tests/unit/test_maze_look_and_sight.gd:130–140`). Changing levels resets size and difficulty but retains the chosen sight mode (`game/src/views/ui/maze_lab.gd:115–123`).

- **Example:** Select full map, then enter the next maze. The chosen mode persists.
- **Fix:** Say the game launches with the remembered lamp. Full map takes one button click or two V presses from that default.

**14. The catalogue still presents answered decisions as open.**  
`design/capabilities.md:349–359` · `ADR-0040` (capabilities roadmap), lines 10–27 · `Plan:683–685,748–752`

> “Which first slice, and in what order”

> “Facing: does the hero get a visible facing and turns”

The earlier decision records:

> “The owner accepted the five recommendations”

The catalogue also groups the owner's lamp choice with the recommended map decision.

- **Example:** A new session could ask the owner to choose facing again or treat the default lamp as awaiting approval.
- **Fix:** Mark questions 1, 2 and 4 answered. Separate the owner’s lamp decision from the proposed map behaviour in question 3.

**15. Two decision records state untested learning claims too strongly.**  
`ADR-0049:24–25,29–32` · `ADR-0046:44–45` · `_meta/core-rules.md:48–51`

> “when the hero turns back she can see why”

> “a dark first maze makes that harder”

Core-rule 11 says:

> “Until then it is a hypothesis, and records say so.”

- **Example:** She may see two passage marks without understanding why the hero reversed direction.
- **Fix:** Label these predictions as hypotheses in the decision records. Keep the existing playtest question about explaining the turn.

The curriculum and exploration document already label their teaching claims appropriately.

## Coverage and limits

- Checked all 49 decision records and 11 design files. Read the seven available batch snapshots through `review_files.read_file`.
- **Unverified at launch:** the snapshot tool rejected `ADR-0011`, `ADR-0038` and `design/capabilities.md`. I checked their on-disk versions. I recommend attaching those three files to the review evidence.
- No further privacy, publication or telemetry-blocking violation found. The previous-run identifier feature raises no separate finding.
- No recorded child playtest was available. I did not rerun Godot or independently verify the reported 366-test result.
- No files changed. No delegation or web access.

I recommend resolving findings **1–4 together** before implementation. The remaining findings can be dispositioned by number with their respective build blocks.