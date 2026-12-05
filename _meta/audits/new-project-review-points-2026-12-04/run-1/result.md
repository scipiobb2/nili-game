## Verdict
`/home/boris/.claude/skills/new-project/SKILL.md` — 3 findings
`/home/boris/.claude/skills/new-project/references/router-skeleton.md` — 3 findings

## Findings
1. `/home/boris/.claude/skills/new-project/references/router-skeleton.md:17` — "Movies opens"
   - Problem: leaks a project: Lines 17–18, 21–23, 26–27, 31–32, 41–44, 48, 60–62, 70, 73–74 and 78–79 catalogue existing projects’ headings, layouts and exceptions.
   - Recommendation: replace with: “Name the system. State its goal and completion test. Identify its concrete subject and boundaries when relevant. List priority rules, verbs, session entry points, a map and conventions. The exemplar check requires `## Map`.”
   - Why: The general slots remain useful without another project’s layout or provenance.

2. `/home/boris/.claude/skills/new-project/references/router-skeleton.md:5` — "Observed range across the mature routers is **748–1,360 words**."
   - Problem: leaks a project: Lines 5–6 turn measurements from existing routers into a general size limit.
   - Recommendation: cut.
   - Why: Another project’s required instructions cannot be sized from this sample.

3. `/home/boris/.claude/skills/new-project/SKILL.md:101` — "the Tier 3 list"
   - Problem: misplaced: Step 3 requires a plan grouped by tier before Step 4 introduces the reference defining those tiers.
   - Recommendation: move the instruction to read `references/scaffold-contents.md` before Step 3’s plan requirements.
   - Why: The reader needs the tier definitions before preparing the approval request.

4. `/home/boris/.claude/skills/new-project/SKILL.md:109` — "at Step 0"
   - Problem: unclear: Lines 108–109 assume the registry was read at Step 0, but its first explicit read is at line 73, in Step 2.
   - Recommendation: replace with: “Re-read `references/archetypes.md` immediately before scaffolding; drift may have been fixed since Step 2.”
   - Why: The instruction should name the earlier read that actually exists.

5. `/home/boris/.claude/skills/new-project/references/router-skeleton.md:85` — "**Lean router, read on demand.**"
   - Problem: repeated: Lines 85–93 repeat lines 3–4, 8–10, 30–35 and 38–39; lines 3–4 and 85–86 also repeat `~/.claude/CLAUDE.md:81,83`.
   - Recommendation: cut lines 85–93; replace lines 3–4 with: “Follow `~/.claude/CLAUDE.md` § Project governance.”
   - Why: The earlier slots retain the specific instructions, while the global file owns the general rules.

6. `/home/boris/.claude/skills/new-project/SKILL.md:9` — "point at the authority,"
   - Problem: repeated: Lines 9–10 quote the rule already stated in `~/.claude/CLAUDE.md:81`.
   - Recommendation: shorten to: “Archetypes point at live exemplars; they do not carry copies. See `~/.claude/CLAUDE.md` § Project governance.”
   - Why: This retains the skill’s specific application without repeating the global rule.

## Looked specific but kept
- `SKILL.md:25–26,141` — These are this skill’s own executable commands, usable from any project.
- `SKILL.md:119–120` — `Raw/** -text` is a proposed scaffold setting with its purpose explained.
- `router-skeleton.md:51–55` — The example command table teaches its three columns without requiring another project.
- `router-skeleton.md:64–66` — This specifies where the interview’s review choices belong in the router.