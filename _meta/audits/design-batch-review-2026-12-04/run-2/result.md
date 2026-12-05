**Eight findings, ranked below.** Details exceed 15 lines because each needs evidence, an example, and a fix.

1. **High — stopping a pass:** a rule could reach the goal, then another could turn back. Preserve explicit terminal stops; alternatively revise earlier acceptance rules.
2. **Medium — cancelling queued Gos:** “nothing fired” differs from “nothing changed.” Define cancellation by actual effects; alternatively cancel only when every condition fails.
3. **Medium — identifying past rules:** reordering can make an old “rule 2” badge misleading. Keep an immutable rule reference; alternatively freeze editing during an attempt.
4. **Medium — executable Child library:** `count_open_ways()` has no defined provider. Specify its support interface; alternatively show complete definitions.
5. **Medium — telemetry exclusions:** “None of these is sent” appears to exclude required automatic moves. Name excluded events and fields explicitly; alternatively revise the event list.
6. **Medium — log acceptance rules:** the new strip conflicts with existing text and trace requirements. Update those requirements; alternatively retain a separate text trace.
7. **Medium — unchecked player preferences:** the layout decision states that children want a large maze as fact. Mark this as a hypothesis; alternatively cite a recorded playtest.
8. **Low — Python call names:** the program uses `hero.chalk_here()`, but the log shows `chalk_here()`. Use consistent calls; alternatively define the log as abbreviated notation.

1. **High: pass termination is unresolved.**  
   [Plain-if execution decision, lines 12–14](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0014-rules-as-plain-ifs.md:12>) says: “Every rule whose condition holds acts. No rule ends the pass early.”  
   [Stop-on-failure requirement, line 47](</home/boris/claude_projects/Nili game/design/requirements.md:47>) says: “On a bump, the run stops within one step and points at that step.”  
   **Problem:** the batch does not distinguish normal rule completion from terminal failure or success.  
   **Example:** one rule reaches a dead-end goal; the following `dead_end → turn_back` rule would otherwise move away.  
   **Fix:** state that bumps and reaching the goal terminate the pass, define queue cancellation, and require matching Python behaviour.

2. **Medium: queue cancellation uses two different conditions.**  
   [Execution-model notes, lines 175–178](</home/boris/claude_projects/Nili game/design/concept.md:175>) record the request as “cancelled once a pass fires nothing,” then describe the build as “cancelling when a pass changes nothing.”  
   **Problem:** a matching rule can fire without producing a new effect.  
   **Example:** `leads_nowhere → chalk_here` matches an already chalked tile; a rule fired, but no new chalk was added.  
   **Fix:** define “changes nothing” as no new movement, facing change, chalk mark, bump, or goal event, and record its difference from the original request.

3. **Medium: rule numbers do not define durable causes.**  
   [Cause-and-effect log decision, line 14](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0017-log-of-causes-and-effects.md:14>) identifies a cause as “a rule that fired (by its number).”  
   [Rule-editing notes, lines 136–138](</home/boris/claude_projects/Nili game/design/concept.md:136>) allow “Up, Down and Delete” and adding rules.  
   **Problem:** the records do not say how past causes retain their meaning after editing.  
   **Example:** rule 2 chalks a tile, then becomes rule 3 after reordering; its old badge still says 2.  
   **Fix:** retain the rule’s number at execution plus an immutable rule definition or program-version reference.

4. **Medium: the Child library’s executable boundary is missing.**  
   [Python-library decision, line 15](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0018-hero-library-in-real-python.md:15>) says: “The game displays that file as it is.”  
   [Its amendment, lines 50–54](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0018-hero-library-in-real-python.md:50>) says lower methods are “shown without a body,” while CI runs every level.  
   **Problem:** a builder must invent how omitted methods become executable without changing the displayed file.  
   **Example:** the Child example calls `self.count_open_ways()` but provides neither that method nor its binding.  
   **Fix:** specify the executable support interface, its supplied methods, and how the displayed Child file connects to it.

5. **Medium: the telemetry paragraph can exclude required moves.**  
   [Automatic-move event, line 91](</home/boris/claude_projects/Nili game/design/telemetry.md:91>) requires “Every move a rule makes during a Go.”  
   [The new paragraph, lines 93–96](</home/boris/claude_projects/Nili game/design/telemetry.md:93>) names rule `move` events, then says: “None of these is sent.”  
   **Problem:** the exclusion does not distinguish whole events from their new `rule` field.  
   **Example:** a rule moves up; one reading requires `auto_move`, while another suppresses it.  
   **Fix:** explicitly retain `auto_move` and list only the omitted events and fields.

6. **Medium: active log requirements contradict the new design.**  
   [Icon-strip decision, lines 16–18](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0019-log-strip-follows-the-view.md:16>) says Pictures and Symbols “draw icons.”  
   [Log requirement, line 46](</home/boris/claude_projects/Nili game/design/requirements.md:46>) requires logging “in words and as a command name.”  
   Separately, [the two-layer log decision, lines 21–23](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0017-log-of-causes-and-effects.md:21>) puts unsuccessful checks internally, while [the vision, lines 84–85](</home/boris/claude_projects/Nili game/design/vision.md:84>) requires “true or false in the log.”  
   **Problem:** builders and acceptance tests still have incompatible instructions.  
   **Example:** a false rule appears on the pointer but leaves no player-log cell, violating the unchanged vision requirement.  
   **Fix:** mark the replaced requirements explicitly and write acceptance checks for the strip and separate internal trace.

7. **Medium: layout preferences are stated as settled without playtest evidence.**  
   [Three-layout decision, lines 26–27](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0016-three-program-layouts.md:26>) says: “A child solving by hand wants the maze big. One fixed layout cannot serve all.”  
   [Core-rule 11, lines 46–47](</home/boris/claude_projects/Nili game/_meta/core-rules.md:46>) says a design claim is settled “only by a recorded playtest.”  
   **Problem:** the owner’s layout choice is recorded alongside unqualified claims about player needs.  
   **Example:** whether Mini helps the child follow a run remains untested; the smaller program display could hinder her.  
   **Fix:** keep the implementation decision, label its usability rationale as a hypothesis, and name the playtest question.

8. **Low: Code-view calls disagree between the program and log.**  
   [Python-library decision, line 23](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0018-hero-library-in-real-python.md:23>) shows `hero.take_that_way()`.  
   [Plain-if example, line 17](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0014-rules-as-plain-ifs.md:17>) shows `hero.chalk_here()`, but [the strip decision, line 18](</home/boris/claude_projects/Nili game/_meta/decisions/ADR-0019-log-strip-follows-the-view.md:18>) specifies `chalk_here()`.  
   **Problem:** the Code view teaches two call forms without explaining their relationship.  
   **Example:** the same chalk action appears with `hero.` on its card and without it in the log.  
   **Fix:** use library-valid `hero.` calls consistently and define the corresponding movement notation.

Read all 29 supplied project snapshots. No other core-rule breach found. Runtime tests and recorded playtest evidence remain **unverified**. No files changed or web pages fetched.

I can walk through the findings by number.