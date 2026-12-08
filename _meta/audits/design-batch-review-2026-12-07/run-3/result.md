Eight findings, ranked below. Quotes and fixes follow because several affect what a builder would implement.

1. **High — Repeat and queued Go:** with N=5, another Go could add one pass or five. Define this; alternatively disable queueing during Repeat.
2. **High — Loop limits:** rules can keep moving forever. Define a deterministic budget; alternatively defer the `while` card.
3. **Medium — Ladder prerequisite:** “End turn” is postponed beyond the ladder review. Build its prototype first; alternatively narrow the prerequisite.
4. **Medium — Two-level rule:** mechanic prototypes have no stated exemption. Exempt owner-only prototypes; alternatively schedule two levels per mechanic.
5. **Medium — Win-screen focus:** requirements would restore the Space-key restart bug. Amend them; alternatively retain focus with an explicit Space guard.
6. **Medium — Review status:** the batch says “closed” before this review is dispositioned. Mark acceptance pending.
7. **Low — Plan scope:** Repeat is both included and excluded. Amend the exclusion; deferring Repeat would retain the smaller milestone.
8. **Low — Python rationale:** Python can iterate over a growing collection. Narrow the claim to fixed `range(N)`.

Evidence, in the same order:

1. **High — Gap: queued Go and Esc have no defined meaning during Repeat.**

   [ADR-0021, the Go queue and first Repeat decision:12](/home/boris/claude_projects/Nili%20game/_meta/decisions/ADR-0021-go-queue-and-first-repeat-card.md:12) says:

   > “Pressing Space while a pass plays back adds a Go to the queue”

   Its cancellation rule at line 48 says:

   > “lets the current pass finish”

   But [curriculum.md:48](/home/boris/claude_projects/Nili%20game/design/curriculum.md:48) says she sets N and “presses Go once.”

   **Problem:** the records do not define whether a queued Go means one pass or another complete Repeat.
   **Example:** during Repeat ×5, Space could produce six total passes or ten; Esc could leave either one pass or the whole Repeat running.
   **Fix:** define the queue unit, cancellation boundary, and whether queued repetitions retain the original N.

2. **High — Gap: the new loops lack an explicit execution-limit contract.**

   [ADR-0022, the mechanics-first build decision:14](/home/boris/claude_projects/Nili%20game/_meta/decisions/ADR-0022-mechanics-first-ladder-later.md:14) specifies:

   > “Repeat until nothing changes”

   [vision.md:127](/home/boris/claude_projects/Nili%20game/design/vision.md:127) requires:

   > “A step limit stops endless loops.”

   **Problem:** the new build blocks do not say what consumes that limit or how stopping appears in code and playback.
   **Example:** two matching “one way on: turn back” rules can move left and right each pass forever. The existing queue counts move events as changes.
   **Fix:** specify a core-enforced budget, its counting unit, the stop boundary, and the matching Python behavior before building the loops.

3. **Medium — Contradiction: ladder planning starts before every structure exists.**

   [ADR-0022:19](/home/boris/claude_projects/Nili%20game/_meta/decisions/ADR-0022-mechanics-first-ladder-later.md:19) requires:

   > “once every structure exists and the owner has played them”

   [bootstrap.md:199](/home/boris/claude_projects/Nili%20game/_meta/plans/bootstrap.md:199) says:

   > “‘End turn’ waits for the first function (a later phase).”

   Yet line 201 starts ladder planning after playing only blocks 4.1u through 4.1w: Repeat, while, and otherwise.

   **Problem:** the plan omits one required playable structure from the ladder’s prerequisites.
   **Example:** the owner must place End turn in the teaching order without trying it.
   **Fix:** add a playable function/End-turn prototype before ladder planning, or explicitly amend the decision’s prerequisite.

4. **Medium — Gap: the mechanics-first plan leaves the existing two-level gate unresolved.**

   [requirements.md:134](/home/boris/claude_projects/Nili%20game/design/requirements.md:134) says:

   > “every new mechanic gets at least two levels before the next one is added”

   [ADR-0022:19](/home/boris/claude_projects/Nili%20game/_meta/decisions/ADR-0022-mechanics-first-ladder-later.md:19) postpones planning each motivating problem until:

   > “every structure exists”

   **Problem:** a builder must guess whether the two-level requirement governs prototypes or only player-facing progression.
   **Example:** after building Repeat, the builder cannot tell whether while is blocked until two Repeat levels exist.
   **Fix:** state that owner-only prototypes are exempt, while the two-level gate remains for introducing mechanics to the player.

5. **Medium — Contradiction: the win fix conflicts with active acceptance requirements.**

   [bootstrap.md:177](/home/boris/claude_projects/Nili%20game/_meta/plans/bootstrap.md:177) says:

   > “its buttons never take focus, so Space does nothing there”

   [requirements.md:84](/home/boris/claude_projects/Nili%20game/design/requirements.md:84) says:

   > “the win screen offers Next and Replay, with Replay focused”

   **Problem:** following the requirements would restore the behavior the new block fixes.
   **Example:** focusing Replay lets the next Space press restart the maze after winning.
   **Fix:** amend the win requirement to name the accepted focus behavior, button names, and R/Enter shortcuts.

6. **Medium — Core-rule 12: the batch is marked closed before review disposition.**

   [bootstrap.md:14](/home/boris/claude_projects/Nili%20game/_meta/plans/bootstrap.md:14) records:

   > “outer-loop `/design` closed 2026-12-07”

   [ADR-0020, the second-opinion decision:24](/home/boris/claude_projects/Nili%20game/_meta/decisions/ADR-0020-second-opinion-points.md:24) requires:

   > “Findings are dispositioned … before the batch closes”

   **Problem:** the snapshot claims closure while this required review remains pending.
   **Example:** a new session could treat the queue semantics as fully reviewed and start building them.
   **Fix:** mark “design written; review and dispositions pending,” then close after dispositioning this report.

7. **Low — Contradiction: Repeat remains explicitly outside the plan.**

   [bootstrap.md:193](/home/boris/claude_projects/Nili%20game/_meta/plans/bootstrap.md:193) includes:

   > “The ‘Repeat ×N’ card”

   Under “What is deliberately not in this plan,” [bootstrap.md:267](/home/boris/claude_projects/Nili%20game/_meta/plans/bootstrap.md:267) still says:

   > “repeat and if, signs. Reopens after the first playtest.”

   **Problem:** the plan both schedules Repeat before the first playtest and excludes it until afterward.
   **Example:** a builder following the exclusions could park the newly approved Repeat block.
   **Fix:** narrow the exclusion to the remaining deferred features and point to the newly included structure blocks.

8. **Low — Incorrect premise: Python `for` loops can consume growing collections.**

   [ADR-0021:32](/home/boris/claude_projects/Nili%20game/_meta/decisions/ADR-0021-go-queue-and-first-repeat-card.md:32) says:

   > “a `for` whose count grows while it runs, which Python’s `for` never does”

   **Problem:** this generalizes a limitation of fixed `range(N)` to every Python `for`.
   **Example:** I ran a loop over `[0]` that appended items during iteration; it visited `[0, 1, 2]`.
   **Fix:** say fixed `range(N)` cannot absorb later Go presses; retain the queue-as-control choice as a design decision.

No separate core-rule 11 breach found: the queue’s teaching effect is explicitly marked untested. External game-research claims remain **unverified**. I read all 22 decision records and all seven design files. No files changed; no web used.