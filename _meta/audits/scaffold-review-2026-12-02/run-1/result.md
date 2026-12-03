## Verdict
- `CLAUDE.md`: 1 finding
- `INDEX.md`: 2 findings
- `_meta/core-rules.md`: clean
- `_meta/vector-protocol.md`: clean
- `_meta/architecture.md`: 3 findings
- `_meta/engineering-standard.md`: 4 findings
- `_meta/playtest-standard.md`: clean
- `_meta/planning-method.md`: clean
- `_meta/ingestion-standard.md`: 1 finding
- `_meta/secrets-index.md`: clean
- `_meta/doc-audit.md`: clean
- `_meta/brief.md`: clean
- `_meta/decisions/ADR-0001-engine.md`: clean
- `_meta/decisions/ADR-0002-goal.md`: clean
- `_meta/decisions/ADR-0003-telemetry.md`: clean
- `_meta/decisions/ADR-0004-governance.md`: clean
- `.claude/skills/start/SKILL.md`: clean
- `.claude/skills/handoff/SKILL.md`: clean
- `.claude/skills/build/SKILL.md`: clean
- `.claude/skills/design/SKILL.md`: clean
- `.claude/skills/playtest/SKILL.md`: clean
- `.claude/skills/ingest/SKILL.md`: clean

## Findings

1. `CLAUDE.md:37` — "GitHub repo is public today"
   - Problem: too tactical: Repository visibility is current state embedded in a lasting publication rule.
   - Recommendation: move to `_meta/session-state.md`; retain the conditional no-push rule.
   - Why: A visibility change should update the state record, not the router.

2. `_meta/ingestion-standard.md:37–53` — "## Not yet ingested (on 2026-12-02)"
   - Problem: too tactical: The standard contains a source queue, pending dispositions and counts from the founding review.
   - Recommendation: move to a source register at `_meta/ingestion-queue.md`, and point queue readers there.
   - Why: The ingestion procedure lasts; its pending sources change after each ingestion.

3. `INDEX.md:34` — "Today's code layers, to be reshaped in Phase 2"; `_meta/architecture.md:55–56` — "around 550 lines."; `_meta/architecture.md:69` — "The use-case and DTO layer goes."
   - Problem: too tactical: These passages describe the migration baseline, its measured size and a pending removal.
   - Recommendation: move to `_meta/plans/bootstrap.md`, Phase 2; retain the package contract and refactoring reference.
   - Why: Migration history belongs with the work, while the architecture should govern the resulting code.

4. `_meta/engineering-standard.md:28` — "20 tests pass, with an ObjectDB leak warning at exit"
   - Problem: too tactical: One test run’s count and warning sit beside the lasting test command.
   - Recommendation: move to `_meta/audits/`, with the warning’s work pointer in `_meta/plans/bootstrap.md`.
   - Why: Future sessions must measure their own baseline rather than inherit this result.

5. `_meta/architecture.md:12` — "Parts marked **target** are decided but not built yet"; `_meta/architecture.md:41` — "## The event log (target)"; `_meta/architecture.md:53` — "## Code layout under `game/src/` (target)"
   - Problem: too tactical: The definition and labels make the architecture carry implementation status.
   - Recommendation: shorten to: "This file defines the intended architecture; `plans/bootstrap.md` tracks implementation." Remove the status labels.
   - Why: Building a component should change its plan status without changing its architectural contract.

6. `_meta/architecture.md:82–83` — "No desktop export preset exists yet"; `_meta/architecture.md:84` — "Hosting for test builds is open"
   - Problem: too tactical: Missing exports and an unresolved hosting choice are current delivery state.
   - Recommendation: move to `_meta/plans/bootstrap.md`; retain the desktop release target and Steam gate.
   - Why: Resolving either item should close work rather than alter a standing architecture rule.

7. `_meta/engineering-standard.md:17–18` — "installed 2026-12-02 from the official release with its SHA-512 checked."
   - Problem: too tactical: This records one installation and its verification rather than a continuing requirement.
   - Recommendation: move to `_meta/audits/`; retain the local executable path.
   - Why: Installation evidence belongs in a dated record.

8. `_meta/engineering-standard.md:21` — "The newest release on 2026-12-02 was 4.7.2."
   - Problem: too tactical: A dated release comparison supports one upgrade decision, not ongoing engineering practice.
   - Recommendation: move to `_meta/plans/bootstrap.md`, Phase 1; retain the pointer assigning the upgrade decision.
   - Why: The plan owns the comparison, while the standard owns the selected version.

9. `_meta/engineering-standard.md:67` — "None yet."
   - Problem: too tactical: The missing compliant example is current setup status.
   - Recommendation: shorten to: "Bootstrap Phase 2 owns selecting the compliant example module."
   - Why: This preserves the allowed ownership pointer without carrying a temporary absence claim.

10. `INDEX.md:35` — "The one level"; `INDEX.md:45` — "The six verbs"
    - Problem: too tactical: These descriptions embed current inventory counts in the standing map.
    - Recommendation: replace with: "Demo level" and "Work verbs, shared by Claude Code and Codex".
    - Why: The map remains useful when another level or verb is added.

## Looked specific but kept

- `_meta/core-rules.md:34–35`: Bootstrap Phase 1 identifies the owner of visibility and hosting work.
- `_meta/engineering-standard.md:19–20`: The version locations define an actionable consistency check.
- `_meta/ingestion-standard.md:55–56`: The named source has a lasting exclusion rule, rather than a pending status.
- `_meta/brief.md:33–47`: Completion states belong in this explicitly named coverage record.
- `_meta/decisions/ADR-0001-engine.md` through `ADR-0004-governance.md`: Dates, alternatives and historical measurements explain the recorded decisions.