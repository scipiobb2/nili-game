## Verdict
_meta/architecture.md: 1 finding
_meta/engineering-standard.md: 1 finding
_meta/planning-method.md: clean
_meta/release-standard.md: 1 finding
_meta/decisions/ADR-0007-test-framework.md: clean
_meta/decisions/ADR-0008-grid-coordinates.md: clean

## Findings
1. `_meta/architecture.md:39–40` — "The world is drawn with simple rectangles"
   - Problem: too tactical: The passage records an interim renderer and its planned replacement.
   - Recommendation: move to `_meta/plans/bootstrap.md`.
   - Why: The implementation plan owns the transition from rectangles to tile art.

2. `_meta/engineering-standard.md:25` — "this machine does not yet."
   - Problem: too tactical: The machine's missing export templates are setup status that expires after installation.
   - Recommendation: shorten to: "Exporting locally needs matching export templates (Editor, Manage Export Templates). CI's image includes them."
   - Why: Future sessions need the prerequisite, regardless of whether installation is complete.

3. `_meta/release-standard.md:65–66` — "No desktop export exists yet."
   - Problem: too tactical: The absence of a desktop export is current implementation status.
   - Recommendation: replace with: "Desktop releases require the Steam gate (`ADR-0002`); add their tag pattern and release steps here when it opens."
   - Why: Keep the release condition without a claim that becomes false after implementation.

## Looked specific but kept
- `_meta/engineering-standard.md:59,81`: Phase references assign ownership of decisions and example selection; these are allowed work pointers.
- `_meta/decisions/ADR-0007-test-framework.md:15–22`: Dated popularity and migration figures document the framework decision, rather than prescribe rules.
- `_meta/decisions/ADR-0008-grid-coordinates.md:19–21`: The brief incident explains why direction validation belongs in the core.
- `_meta/architecture.md:22`: Repository privacy is a tracking condition, rather than a claim about current visibility.
- `_meta/release-standard.md:60–61`: Seven days defines artifact availability for rollback, rather than reporting a run's count.