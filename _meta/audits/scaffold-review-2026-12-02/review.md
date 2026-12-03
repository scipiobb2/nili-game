# Scaffold review, 2026-12-02

**Status:** closed. Run 1 and the focused run 2 are done; every finding was accepted and applied.

## Run 1

- Target Codex, model `gpt-6.1-sol` (verified by `review.py`), effort `high` (configured;
  applied effort is not independently reported). Kind `scope`, level `PROJECT`.
- Codex session `01a2399e-5c88-7eb3-9bfb-daf4ec54b40f`. Evidence in `run-1/`: request,
  file snapshots with hashes, reads, result.
- 22 whole files: `CLAUDE.md`, `INDEX.md`, ten `_meta/*.md`, ADR-0001 to ADR-0004, six `SKILL.md`.
- An earlier attempt stopped before launch, "Project is outside the approved roots"
  (`console.log`). The owner approved this root on 2026-12-02; the approval is
  `Agent compatibility/_meta/evidence/codex-judge-nili-game-2026-12-02/approval.json`.

Verdict: 16 files clean; 10 findings, all "too tactical": current state written inside
standing rules.

| # | Finding | Disposition |
|---|---|---|
| 1 | `CLAUDE.md`: "repo is public today" in a lasting rule | Accepted. Rule now reads "while the repo is public"; state lives in `session-state.md` |
| 2 | `ingestion-standard.md` holds the pending-source queue | Accepted. Moved to new `_meta/ingestion-queue.md`; skills, protocol, plan, router, manifest repointed |
| 3 | Migration baseline and pending removal in `INDEX.md` and `architecture.md` | Accepted. Moved to bootstrap Phase 2 |
| 4 | One test run's count and warning in `engineering-standard.md` | Accepted. Recorded below; leak warning stays in block 1.5 |
| 5 | "target" status labels in `architecture.md` | Accepted. One line now says the plan tracks implementation |
| 6 | Missing desktop preset and open hosting in `architecture.md` | Accepted. Moved to the plan (not-in-plan Steam item; block 1.1) |
| 7 | Godot installation record in `engineering-standard.md` | Accepted. Recorded below |
| 8 | Dated 4.7.2 comparison in `engineering-standard.md` | Accepted. Moved to block 1.3 |
| 9 | "None yet" for the example module | Accepted. Now points at Phase 2 |
| 10 | Counts in `INDEX.md` ("the one level", "the six verbs") | Accepted. Reworded |

Kept as the reviewer noted: the visibility pointer in core-rules, the version-locations check,
the never-ingested exclusion, the brief's status column, and the ADRs' dated reasoning.

## Checks that ran, 2026-12-02

- Godot 4.5.1 installed at `~/.local/opt/godot/4.5.1/`, linked as `~/.local/bin/godot`, from the
  official GitHub release, SHA-512 checked against the release's `SHA512-SUMS.txt`.
- Test suite in the new clone: `All tests passed (8 files)`, 20 tests, with an ObjectDB leak
  warning at exit.
- `survey.py exemplar`: PASS on router slots and conventions of record.
- Dual links: `AGENTS.md -> CLAUDE.md`, `.agents/skills -> ../.claude/skills`, and
  `agents/openai.yaml` with `allow_implicit_invocation: false` in all six skills.

## Run 2, focused follow-up

- Same pins; Codex session `01a239a2-1fda-7102-ba46-6f16b66d7ba7`; evidence in `run-2/`.
- The nine files changed after run 1. Six clean; three more "too tactical" findings.

| # | Finding | Disposition |
|---|---|---|
| 1 | `architecture.md`: "once ingested", "today", "later" qualifiers | Accepted. Removed; timing stays in the plan |
| 2 | `engineering-standard.md`: "once the event log exists" | Accepted. Shortened to "golden runs" |
| 3 | `doc-audit.md`: "No mechanical checker exists yet" | Accepted. Replaced with the reviewer's wording |

All three only remove status words, so no third run was made (`~/.claude/CLAUDE.md`
§ Independent governance reviews: a focused follow-up, not an automatic loop).

**Status: closed.** Block 0.5 is done.
