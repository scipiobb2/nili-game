**13 resolved, 7 partly resolved, 0 unresolved. I found 11 new problems.**

1. **Fix the chalk sensor first.** It writes chalk when asked to read it. Give it a separate Python method.
2. **Correct the prototype order.** Looking ahead requires facing, which comes later. Move facing earlier or redesign the sensors.
3. **Keep random choice first.** Its original blockers are addressed. The remaining problems concern other capabilities.

## The 20 earlier findings

All line numbers refer to the revised `design/capabilities.md` snapshot.

| # | Finding | Verdict |
|---|---|---|
| 1 | Random choice cannot fire | **Resolved.** Lines 325–328 include the crossroads condition in the first prototype. |
| 2 | Random walking guarantees | **Resolved.** Lines 68 and 327 explicitly exclude guaranteed completion within the round limit. |
| 3 | Reproducible random choices | **Resolved.** Lines 202–209 require shared ordering, reproducible draws, restart behaviour and matching moves. |
| 4 | Unreachable exit condition | **Resolved.** Line 107 checks an adjacent exit. A separate action problem remains below. |
| 5 | Breadcrumbs and passage marks | **Partly resolved.** Lines 72–73 and 163 distinguish them, but passage counts alone still promise guaranteed solving. Selection and backtracking rules remain missing. |
| 6 | Progress after turning or waiting | **Resolved.** Line 240 requires progress, queue, log and Python changes together. Its description of the existing queue needs correction below. |
| 7 | Relative movement decision | **Resolved.** Lines 88 and 344–345 explicitly reopen movement, starting direction, blocked steps and arrow controls. |
| 8 | Crossroads and previous visits | **Resolved.** Lines 101 and 105 distinguish two or more ways and visits before arrival. |
| 9 | Maze-solving guarantees | **Partly resolved.** Lines 62–76 separate methods, but several guarantees still exceed the listed operations. Examples below. |
| 10 | Looking-ahead return values | **Partly resolved.** Lines 117–130 add types and comparisons. The scout report, range limits and missing-result behaviour remain undefined. |
| 11 | Missing basic capabilities | **Partly resolved.** The new entries cover most gaps. Reading a sign still lacks an action, and the chalk reader calls the writer. |
| 12 | Missing build estimates | **Resolved.** Lines 193–198 and 248–267 give individual estimates, and the undefined world references are gone. |
| 13 | World changes and route editing | **Resolved.** Lines 242 and 269–275 require replay validation and restrict the growing-bag check to retained keys. |
| 14 | Timed hazards | **Resolved.** Line 241 defines an action-driven clock independent of playback speed. |
| 15 | End turn and nested loops | **Resolved.** Lines 228 and 232 separate the three stopping scopes and flag the existing loop restriction. |
| 16 | Probability evidence | **Partly resolved.** Lines 183–187 remove age and cure claims. The [paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC4310748/) does not establish how common the belief that a die remembers is. |
| 17 | Framework coverage | **Partly resolved.** Line 314 still counts automatic breadcrumbs as data the child programs. The [variable standard](https://csteachers.org/wp-content/uploads/2025/03/csta-k-12-computer-science-standards-revised.pdf) requires storing and modifying data. |
| 18 | Game references | **Resolved.** Lines 78–82 and 226 distinguish fastest from shortest and [fewer cards](https://legacy.thinkfun.com/wp-content/uploads/2014/09/Robot-1900-Instructions.pdf#page=12) from [limited program space](https://lightbot.com/Lightbot_HowDoesLightbotTeachProgramming.pdf#page=3). |
| 19 | Teaching outcomes | **Partly resolved.** Lines 211 and 289 ask useful playtest questions. Lines 188–196 and 230 still present ease, fun and wanting tricks as outcomes. |
| 20 | Colour distinctions | **Resolved.** Lines 162 and 251 pair colour with shape for chalk, keys and doors. |

## New problems introduced by the revision

### High severity

| # | Lines | Problem and example | One-line fix |
|---|---|---|---|
| 1 | 104, 142 | **The chalk sensor writes chalk.** `chalk_here()` already marks the tile and returns `None`. I reproduced this in both Python libraries. | Name the sensor `is_chalked_here()` and retain `chalk_here()` for writing. |
| 2 | 107, 331 | **The adjacent-exit sensor cannot choose the exit.** At a fork with the goal above and another opening beside it, `take_that_way()` stays put. See `rule_runner.gd:50–53`. | Add `step_to_exit()` alongside the sensor and include it in the estimate. |
| 3 | 88, 122–123, 332–333 | **The recommended order breaks its own dependencies.** Both look-ahead sensors require facing, planned one prototype later. | Move facing before looking ahead, or define look-ahead using the incoming passage. |
| 4 | 110, 170, 266 | **Signs have circular dependencies.** The sign requires the stored note, which requires the sign. The supposed Read action is actually a comparison. | Define the sign, a `read_sign()` action, stored message and comparison in dependency order. Follow `design/requirements.md:103–106`. |

### Medium severity

| # | Lines | Problem and example | One-line fix |
|---|---|---|---|
| 5 | 70 | **Chalk cannot seal every dead branch in a perfect maze.** At a junction with three ways on, every existing condition is false. I reproduced this with the documented working rule order. | Limit the promise to sealing entered branches and require a separate junction choice. |
| 6 | 74 | **Turn back cannot unwind a stored route.** After two right steps, two `turn_back()` calls move left then right. Both Python libraries reproduce this. | Add an action that removes and follows the last stored return direction. |
| 7 | 62, 75 | **The map requirements disagree.** Planning allegedly requires the whole map first, yet flood fill may discover it while walking. An unseen shortcut can change the shortest route. | Separate exploration from planning and qualify shortest paths by the known map. |
| 8 | 222 | **An unconditional action and `else` behave differently.** After a successful `if`, an unconditional step runs while `else` does not. An isolated `else` is invalid Python. | Give unconditional actions and final `else` separate entries and estimates. |
| 9 | 228 | **The Python examples omit the pass-ending operation.** Inside Repeat ×5, `break` discards the remaining rounds. The structure decision `ADR-0022:16–17` specifies `continue` for ending a pass. | Map function exit, next pass and loop exit to `return`, `continue` and `break` respectively. |
| 10 | 240 | **Queue cancellation is described incorrectly.** A Go that moves once and then stalls retains queued Gos. `game_root.gd:387–420` totals changes across the whole Go. | Distinguish the last-pass loop check from the whole-Go queue check. |
| 11 | 228, 231 | **Renumbering broke a plan reference.** `_meta/plans/bootstrap.md:376` points to S11 for multiple scouts. S11 now means ending execution, while S14 means two walkers. | Update the plan reference to S14 or preserve the previous identifier. |

**Verification.** I read both supplied snapshots and compared the revision with the committed earlier draft. I checked the relevant decisions, design records, Godot code and Python libraries. Both Python implementations reproduced the reported examples.

Unverified: Godot runtime behaviour, the full test suite, the four original research passes and the child's response to the proposed mechanics.

No files changed. No delegation.