# Governance revisit and doc-audit baseline, 2026-12-08

Phase 6 of `_meta/plans/bootstrap.md`, run at the start of session 5. It answers the
phase's four questions and is the first `/audit-docs` run, so later runs compare with it.
Author: Claude (Opus 5.5). Review: Codex, recorded under Review below.

## Verdict

The governance layer mostly matches the work. Three practices that had been repeated
were written down nowhere, or only in the plan and the resume pointer: the owner's play,
the working modes, and the review time limit. The other findings were stale lines (paths,
lists, a skill's close) and copied values. One finding changes what the player meets, so
it went to the owner, not into a fix: the Recorder rung (O-9).

## Scope and mechanical pre-pass

- Manifest: `_meta/doc-audit.md`.
- Audited: `CLAUDE.md`, `INDEX.md`, the 17 files in `_meta/*.md`, the six `SKILL.md`
  files, in full. `_meta/decisions/` and `design/` were checked by targeted searches
  against the state signals, not read line by line. Plans are outside the manifest's
  scope; the Phase 6 questions reached them anyway (marked "plan").
- Mechanical checker: none configured. The light structural check found frontmatter on
  every `_meta/*.md`.

## The four Phase 6 questions

1. **Verbs.** Evidence from `git log` (191 commits): `/start`, `/build` and `/handoff`
   run every session; `/design` ran on 2026-12-04 and 2026-12-07; `/ingest` cleared its
   queue on 2026-12-02; `/playtest` has never run, because the owner postponed her
   first playtest (block 4.1b). All six are kept. `/playtest` is Phase 5 and an exit
   criterion; `/ingest` costs nothing while idle. `/design`'s close is fixed (O-7). No
   verb is added: push reviews repeated three times, but `review-briefs.md` and
   `/handoff` step 7 already hold the procedure.
2. **Unwritten rules.** G-1, G-2, G-3 below. All three are written down now.
3. **Tier-3 files** (files the archetype says appear only once the work needs them).
   `session-state.md` and `ingestion-log.md` exist. `decisions.md` is not needed: the
   ADR folder does that job. `system-history.md` is not needed: `git log` and the closed
   blocks do that job. `system-backlog.md` is close to earning its place: the owner calls
   the open Phase 4 blocks "the backlog", and block ids ran out of letters at 4.1z.
   Taken on recommendation: no new file yet. New Phase 4 blocks are numbered 4.5 onward,
   and open blocks move to `system-backlog.md` when the bootstrap plan closes.
   Weighed: creating it now means rewiring `/build`, `vector-protocol.md` and `/start`
   in the middle of Phase 4, for six open blocks.
4. **Archetype duplication.** `vector-protocol.md` is the archetype's Tier-1 copy (a
   file copied from the template on purpose); its project-specific parts are only the
   verbs and queues. The router follows the skeleton, including the second-opinion line.
   Nothing to change.

## Findings

### Gaps

- [G-1] High·High `_meta/core-rules.md` rule 11, `_meta/playtest-standard.md`. The
  owner's play of prototypes (2026-12-03, 2026-12-04, 2026-12-08) drives decisions
  (`ADR-0013` and `ADR-0026` cite it), but the rules said only a recorded playtest settles
  anything. Fixed: an "Owner play" section says what it settles (controls, build order),
  what it never settles (teaching claims), and how its notes are recorded. Rule 11 points
  there. Taken on recommendation.
- [G-2] Medium·High `_meta/plans/bootstrap.md` You are here, `_meta/session-state.md`.
  The working modes (plan-wide auto-start, 2026-12-02; backlog mode, 2026-12-08) lived
  only in a plan and the resume pointer, but "a plan is not a rule". Fixed: defined in
  `vector-protocol.md` under auto-start; the plan row and the resume pointer point there.
- [G-3] Medium·High `_meta/session-state.md`. "A review is capped at 900 s: attach the
  files" lived only in the resume pointer, which `/handoff` rewrites. Fixed: in
  `review-briefs.md`, pointing at `timeout_seconds` in the review tool's config rather
  than copying 900.

### ROT, outdated

- [O-1] Medium·High `INDEX.md` Game table: `src/adapters/scenes/game_root.tscn` and
  `src/adapters/resources/demo_level.tres` do not exist. Now `src/views/game_root.tscn`
  and `src/data/levels/`. Fixed.
- [O-2] Medium·High `INDEX.md`: `audits/` said "the founding review and the scaffold
  review"; there are 13 folders plus the founding review. Fixed: described, not listed.
- [O-3] Low·High `INDEX.md`: "created later" named `session-state.md`, `ingestion-log.md`
  and `design/` files, all existing. Fixed: only `playtests/` and `design/levels/` are
  still to come; the two existing files got rows.
- [O-4] Medium·High plan, deliberately not: "the drag-and-drop Editor ... reopens after
  the first playtest", but block 4.1h built drag-and-drop (`ADR-0023`). Correction
  added below the list (the plan is not rewritten).
- [O-5] Medium·High plan, deliberately not: "Procedural mazes. Reopens once the hand-made
  campaign teaches well", but mazes have been random since 2026-12-03
  (`game/src/logic/maze_generator.gd`). Correction added.
- [O-6] Low·High plan, open decisions: the visual-language item listed "drag or tap" and
  "the log as icons" as open; `ADR-0023` and block 4.1l answered them. Annotated.
- [O-7] Medium·High `.claude/skills/design/SKILL.md` close: "write
  `design/levels/<nn>-<slug>.md` ... the first `/design` creates these files". Two
  design sessions ran and none was written, because mazes are generated; the real output
  was curriculum entries and decision records. Fixed.
- [O-8] Low·High `.agent-setup.json`, `_meta/brief.md` B3: two native Claude checks were
  listed pending. Session 5 opened with `/start` in Claude Code, which loaded the router
  and read real state (date, git, the resume pointer, the plan, `Input/`). Moved to
  validated, with this report as evidence; the earlier three still rest on
  `_meta/audits/scaffold-review-2026-12-02/review.md`. The Codex `$start` check stays
  pending.
- [O-9] High·Medium `CLAUDE.md` "The teaching spine" and plan block 4.2. The router
  glosses Recorder as "queue moves and press Go", and 4.2 plans that. But
  `design/concept.md` point 8 maps Recorder to the bear repeating the logged route,
  built in E1. Not fixed: which one holds changes what she meets. Added to the plan's
  open decisions for the owner.

### ROT, redundant

- [R-1] Medium·High `_meta/brief.md` B2 ("`ADR-0001` to `ADR-0027`") and `INDEX.md`
  (a roster of all 27 ADR titles). Both are copies of what the folder already says, and
  each new ADR made them stale. Fixed: both point at `_meta/decisions/`. Durability: the
  index row now says `ls _meta/decisions` lists them, so there is no list left to update.
- [R-2] Low·High `_meta/session-state.md`: the Codex model name was copied from the
  review tool's config. Fixed: points at the config.

### Passes with no findings

Purpose fitness, cross-reference integrity, structure and location, consistency: no
findings beyond the ones above. One self-check: the first draft of the new
`vector-protocol.md` text said backlog mode still stops for choices about what the
player meets. That contradicts the owner's wording of 2026-12-08 and `ADR-0027`. Fixed
before review.

## Trajectory review

> Trajectory: the game is moving from mechanics prototypes the owner plays toward the
> teaching ladder (4.1x) and her first playtest (Phase 5). Work arrives as the owner's
> play notes, handled in backlog mode.

- [TR-1] "Web is the playtest channel" (`_meta/architecture.md`, Platforms) and the
  release smoke test (`_meta/release-standard.md`). The last tag is `v0.0.7`, made
  2026-01-10, before the scaffold. The owner plays the desktop build from the dock
  shortcut, and the smoke test has not grown with the rule cards, loops or Go. Which
  device she plays on is still open. Disposition: revisit on trigger, when block 5.1
  tags the build for her playtest.
- [TR-2] The bootstrap plan as the backlog's home. Its target text ("Manual and Recorder
  modes, five levels") came before the rule model, and Phase 4 holds 26 lettered
  blocks. Disposition: revisit on trigger, when the plan closes (Tier-3 answer above).
- [TR-3] Each push needs the owner's yes and a Codex review (core-rules 7 and 12): three
  push reviews in five days. Disposition: keep. The standing push permission is already
  an open decision for the owner.
- [TR-4] `/ingest` idle since 2026-12-02. Disposition: keep; `Input/` stays the way in
  for references.

## Next actions

1. The owner answers O-9, the Recorder rung (plan, Open decisions).
2. The owner reviews the decisions in the plan's Taken on recommendation list.
3. No waivers recorded: every finding was fixed or sent to the owner.

## Review

See `review.md` in this folder.
