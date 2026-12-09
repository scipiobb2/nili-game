## Verdict

`_meta/core-rules.md` — clean  
`_meta/vector-protocol.md` — clean  
`_meta/playtest-standard.md` — 1 finding  
`_meta/review-briefs.md` — clean  
`.claude/skills/design/SKILL.md` — clean  
`INDEX.md` — 2 findings

## Findings

1. `_meta/playtest-standard.md:47–49` — “do nothing, which became block 4.1y and `ADR-0026`.”
   - Problem: too tactical: The example follows one Space-key observation through its date, plan block and decision record.
   - Recommendation: shorten to: “Between her playtests the owner plays each new prototype and sends notes. For example, does pressing Space give visible feedback when no rule applies?”
   - Why: The control question shows what to test. The block and decision record already preserve what happened.

2. `INDEX.md:44` — “GUT 9.7.1, unchanged from the release”
   - Problem: too tactical: The index claims a specific installed version and an unmodified copy, either of which can change.
   - Recommendation: shorten to: “GUT test framework (`ADR-0007`)”
   - Why: The path identifies the dependency, and the decision pointer preserves its provenance.

3. `INDEX.md:32–33` — “Created later by the verb that first needs them”
   - Problem: too tactical: “Later” describes both folders as future work and goes stale as soon as either folder exists.
   - Recommendation: replace with: “`/playtest` creates `playtests/` with the first record. `/design` creates `design/levels/` with the first hand-made level.”
   - Why: The creation rule works before and after each folder exists.

## Looked specific but kept

- `_meta/core-rules.md:35–36` — “Phase 1 settles visibility and hosting” points to the phase that owns the decision. It makes no claim about which phase is active.
- `_meta/vector-protocol.md:44–50` — The date gives the backlog-mode rule’s provenance. The rule tells future sessions which decisions still require a stop.
- `_meta/playtest-standard.md:54–57` — The dated section title shows how to file several observations from one owner play session.
- `_meta/review-briefs.md:45–50` — The byte limit tells the caller when to split a patch. The text presents it as a procedure across reviews.
- `.claude/skills/design/SKILL.md:13–15` — The missing-vision condition gives the designer a fallback and tells them when to mark work provisional.