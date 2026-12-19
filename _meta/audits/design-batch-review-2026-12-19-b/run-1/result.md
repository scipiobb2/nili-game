**Revise the catalogue before choosing the first prototype.** I found four issues that change the proposed build order, plus gaps in the later options.

1. **Random choice.** No existing condition fires at a crossroads. Build the crossroads condition with random choice, or introduce an unconditional action first.
2. **Memory.** Breadcrumbs cannot distinguish two passages into the same tile. Keep them for exploration, and reserve guaranteed solving for richer memory.
3. **Execution.** Turning, waiting and stopping change how a run ends. Review these together, or defer them and keep the current execution model.
4. **Research.** Several guarantees and teaching claims exceed their evidence. Narrow them before using them to choose a mechanic.

I recommend starting with **1**, because it makes the proposed first prototype playable.

## High severity

All catalogue line numbers below refer to the supplied snapshot of `design/capabilities.md`.

### 1. Random choice cannot fire where needed

- **Lines 131, 276–280.** The proposed build order puts an action before its required condition.
- **Contradiction.** Line 276 says “Random choice (D13 with R1).” Line 280 says “Crossroads and the exit (W4, W10). Two small senses the above need.”
- **Example.** At a fork with two open ways, all three existing conditions return false. I reproduced this in both Python libraries. `game/src/logic/rule_runner.gd:29–39` agrees.
- **Fix.** Include the crossroads condition in the random-choice prototype. Remove the exit condition from its prerequisites.

### 2. Random walking has no guarantee within a run

- **Lines 55, 166, 276–277.** The catalogue promises more than the game can deliver.
- **Contradiction.** Line 276 says “The smallest change that solves every maze.” `_meta/decisions/ADR-0024-repeat-until-stuck.md:20–23` says “A round limit stops a loop that never gets stuck” and specifies 30 rounds.
- **Example.** Both Python libraries stopped one tile short in a straight corridor requiring 31 moves. At junctions, random choices can waste arbitrarily many moves.
- **Fix.** Say that random walking can eventually reach a reachable goal under suitable assumptions. Give no completion guarantee within the game's limit.

### 3. A shared seed can still produce different moves

- **Lines 175–181.** The replay proposal omits the order in which choices are numbered and how Python reproduces the rolls.
- **Contradiction.** `game/src/logic/maze_generator.gd:18` orders directions “UP, RIGHT, DOWN, LEFT”. `game/hero_library/hero_body.py:80` uses “UP, DOWN, LEFT, RIGHT”.
- **Example.** With left and right open, choice zero selects right in Godot and left in Python.
- **Fix.** Specify one choice order, reproducible draws across both implementations, a restart rule and an identical-effects test.

This is a risk to the Python equivalence decision and core-rule 9 on determinism. The proposed seeded generator alone does not resolve it.

### 4. The exit condition is unreachable

- **Lines 90, 128, 280.** A rule checking whether the hero reached the exit never gets its turn.
- **Contradiction.** Line 90 promises “On the exit” for “Stopping on purpose”. `game/src/logic/rule_runner.gd:25–26` says `if world.is_goal(position): return false`. `manual_play.gd:180–181` ends the pass immediately.
- **Example.** `if hero.at_goal(): hero.stop()` cannot fire after the winning move.
- **Fix.** Offer an adjacent-exit sensor instead, or flag goal handling as a separate execution decision.

### 5. Breadcrumbs do not implement Tarry or Trémaux

- **Lines 88–89, 125, 140–144, 278–279.** The catalogue treats visited tiles and traversed passages as interchangeable.
- **Contradiction.** Line 89 says “K1 or K3”. Line 142 describes the latter as “marks between tiles, not on them”.
- **Example.** A junction reached from the north already has a crumb. An unused passage approaching it from the west remains unexplored. [Tarry’s algorithm](https://courses.grainger.illinois.edu/CS473/fa2024/notes/06-dfs.pdf#page=24) also remembers direction and the first entrance.
- **Fix.** Separate “unvisited tile” from “unused passage”. Add the selection and backtracking rules required by each algorithm.

### 6. Turning and waiting can stop a working program

- **Lines 123, 127–129, 192.** The proposed actions change state that the current loop ignores.
- **Contradiction.** Line 192 says “Repeat until nothing changes”. `game/src/logic/manual_play.gd:182` defines change as `_last_changed = moves + marks > 0`.
- **Example.** A pass turns the hero left to face an open corridor. The loop stops before the next pass can walk forward.
- **Fix.** Define what counts as progress for turns, waits, erasing and inventory changes. Update the loop, Go queue, log and Python check together.

## Medium severity

### 7. Relative movement reopens an accepted decision

- **Lines 72, 122–124, 281, 292–293.** The open question mentions visible facing but understates the movement decision.
- **Contradiction.** Line 122 proposes “Step forward”. `_meta/decisions/ADR-0010-moves-and-facing.md:15–16` says “There is no turn-and-forward movement.”
- **Example.** At restart, `manual_play.gd:231` sets facing to zero. A forward step has no direction.
- **Fix.** Explicitly reopen the movement decision and specify starting direction, blocked moves and whether arrow keys stay absolute.

### 8. Two condition descriptions give wrong answers

- **Lines 84, 88, 140.** Both descriptions confuse distinct states.
- **Contradiction.** Line 84 calls crossroads “the complement of W1”, while `rule_runner.gd:30–32` distinguishes exactly one way from zero. Line 88 says “a breadcrumb under me”, while line 140 says “every tile walked gets a crumb”.
- **Example.** A dead end is not a crossroads. A newly entered tile already has a crumb if marking happens on arrival.
- **Fix.** Define crossroads as at least two ways. Make `been_here()` inspect visits before the current arrival.

### 9. The research ladder is not a progression of guarantees

- **Lines 48–62, 72–73, 143–147.** Several methods solve different problems or lack required operations.
- **Contradiction.** Line 50 says “Each rung fixes the failure of the one before”. Line 55 lists random walking as failing on “nothing”, while line 56 lists wall following as failing on “loops round the goal, islands”.
- **Example.** Wall following lacks the forward action in its dependency list. Pledge needs a preferred heading and a zero-turn test. A stack alone does not prevent revisiting a loop.
- **Fix.** Compare methods by assumptions, required operations and guarantees. Separate walking through an unknown maze from planning over a known map.

### 10. Looking ahead lacks usable return values

- **Lines 101–109, 282.** The small build estimates assume the existing rule engine can use parameters, numbers and directions.
- **Contradiction.** Line 101 proposes `look(2)`. `game/src/entities/rule.gd:56` generates `hero.%s()` with no arguments.
- **Example.** `echo()` returns 3. The player has no comparison card to express “if the wall is fewer than four steps away”.
- **Fix.** Define each sensor's result, range, obstruction and failure behaviour. Price parameter editing and comparisons separately.

### 11. Important basic capabilities are missing

- **Lines 75–91, 115–131, 185–200, 224.** Several existing requirements and obvious partners to listed actions have no entries.

| Missing capability | Concrete example | Fix |
|---|---|---|
| Unconditional action or default `else` | Step when no earlier condition holds | Add a default action structure |
| Several actions under one condition | Turn left, then step, after one check | Add a grouped action body |
| Read and remember a sign | Turn left if the last sign said left | Add Read, stored message and matching condition, as required by `design/requirements.md:103–106` |
| Read a mark on the current tile | Erase chalk only if it is present | Add `chalk_here` as a distinct sensor |
| Read and change stored values | Increase a gem count and test whether it reached three | Add assignment, increment and comparison |
| Read a directional mark | Follow an arrow drawn earlier | Pair drawing with reading and following |

### 12. Build costs are missing for whole families

- **Lines 30–35, 109, 173–178, 206–225.** Random devices and all 18 world elements lack individual build estimates.
- **Contradiction.** Line 15 says “this file gives the cost to build”. Line 206 provides only “Element”, “The hero needs” and “Makes needed”.
- **Example.** A timed spike needs a simulation clock, hazard rules and playback. A sign needs stored text and a read action. Their costs differ substantially.
- **Fix.** Add dependencies and build sizes to both tables. Replace undefined references such as `E-items` with actual entries.

### 13. Moving objects can invalidate the bear's edited route

- **Lines 208–223, 227–230.** The world options omit their consequences for replay and route editing.
- **Contradiction.** Line 208 introduces “Key and locked door”. `game/src/entities/route.gd:82–87` permits a cut whenever the starting and ending tile match.
- **Example.** The hero walks down a branch, collects a key and returns. Cutting that detour leaves the bear without the key.
- **Fix.** Add world-state replay and route validation as dependencies of persistent objects. Limit the growing-bag solvability check to permanent, non-consuming keys.

### 14. Timed hazards need an explicit clock

- **Lines 127, 213–215, 222.** “Walls that move on a clock” leaves the source of time undefined.
- **Core-rule risk.** `_meta/core-rules.md:44–45` prohibits “frame time, wall clock or unseeded randomness inside the core”.
- **Example.** Running the same program at double playback speed must not let the hero dodge a spike.
- **Fix.** Define a deterministic turn counter and which actions advance it. Keep animation speed separate.

### 15. End turn and nested loops need their scope defined

- **Lines 193, 200.** The proposed structures conflict with the current meaning of Go and loop ownership.
- **Contradiction.** Line 193 promises “One action per Go”. `_meta/decisions/ADR-0021-go-queue-and-first-repeat-card.md:51–53` says “one Go always runs her whole program once”. The repeat-until-stuck decision, line 43, permits one loop card at a time.
- **Example.** With Repeat ×5, returning from a function called once per pass can still perform five actions.
- **Fix.** Distinguish ending a function, a pass and the whole Go. Flag nested loops as reopening the one-loop decision.

## Research and teaching claims

### 16. The probability paper does not support the age-specific advice

- **Lines 158–165.** The cited research does not establish the claims about children aged 7–10, the proposed cure or most children's first encounter with randomness.
- **Example.** [Gauvrit and Morsanyi](https://pmc.ncbi.nlm.nih.gov/articles/PMC4310748/) report that some probability training actually worsened reasoning about short sequences. The [Scratch discussion](https://scratch.mit.edu/discuss/topic/560295/?page=2) concerns a proposed seeded block.
- **Fix.** Keep the general misconception as background. Remove the age, prevalence and cure claims unless supported by appropriate studies.

### 17. The framework table overstates what the cards provide

- **Lines 253–269.** The named concepts and three cited standard numbers are correct. Some mappings claim operations absent from the catalogue.
- **Example.** Line 265 lists “K4 comparisons”, but line 143 supplies only a turn counter. The [CSTA variable standard](https://csteachers.org/wp-content/uploads/2025/03/csta-k-12-computer-science-standards-revised.pdf) requires programs that store and modify data. [Brennan and Resnick](https://scratched.gse.harvard.edu/ct/files/AERA2012.pdf) distinguish operators from stored data.
- **Fix.** Separate what the engine does internally from what the child can program. Add the missing operations before claiming coverage.

### 18. Two game references need qualification

- **Lines 64–66, 243.** The research presents particular strategies as general rules.
- **Example.** Micromouse competitors may explore repeatedly and choose a longer but faster route. Robot Turtles' Function Frog encourages fewer cards, while Lightbot limits available program space. [Micromouse builder's account](https://micromouseonline.com/2015/11/21/all-japan-micromouse-2015-qualifiers/) · [Robot Turtles rules](https://legacy.thinkfun.com/wp-content/uploads/2014/09/Robot-1900-Instructions.pdf#page=12) · [Lightbot guide](https://lightbot.com/Lightbot_HowDoesLightbotTeachProgramming.pdf#page=3)
- **Fix.** Distinguish shortest from fastest, and a reward for fewer cards from a hard card limit.

### 19. Teaching outcomes read as settled in places

- **Lines 50–51, 168–171, 175, 204, 243.** The draft header correctly labels teaching claims as hypotheses, but individual entries sound conclusive.
- **Example.** “Fair by sight” assumes the child understands equal spinner slices. “A card budget that makes her want a trick” assumes her response.
- **Fix.** Turn these into observable playtest questions. Can she identify the fair spinner? Does she request a reusable trick when space runs out?

### 20. Colour carries an undefined distinction

- **Lines 141, 209.** Coloured chalk and matching keys need another visible distinction.
- **Example.** Two equally dark chalk colours can look identical in greyscale. `design/visual-language.md:27–30` says “Shape carries meaning; colour only helps.”
- **Fix.** Pair each colour with a distinct shape or pattern across the board, cards and log.

## Core rules and verification

- **No confirmed core-rule breach.** The batch remains a draft. Findings 3 and 14 identify implementation risks to determinism. Finding 19 concerns the wording required by core-rule 11.
- **Existing features confirmed.** The three conditions, three actions, four structures, stored facing and separate way back match the code.
- **Coverage completed.** I read the supplied snapshot, all 39 decision records, all eight other design files, the three requested Godot files and all four Python library files.
- **Unverified.** The live-rule highlighting attributed to Final Fantasy XII and Gladiabots, the four original research passes, and the child's response to the proposed mechanics. I did not run Godot or the full suite.
- **Read-only.** No files changed. No delegation.

I recommend resolving findings **1–6** before choosing the first build. The remaining findings can be addressed in the catalogue while the later mechanics stay open.