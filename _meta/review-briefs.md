---
title: Review briefs, the questions a second-opinion review asks
type: note
status: active
date_added: 2026-12-04
---

# Review briefs

The briefs for the second-opinion reviews of core-rule 12 (`ADR-0020`). Copy a brief,
fill its `<placeholders>`, save it as the run's prompt file, and run `review.py` with
`--kind acceptance --prompt-file <file>`, targeting the model that did not write the work.
The reviewer reads anything in the project with its own tools. Attach the files under
review with `--file` as well: they arrive as snapshots taken at launch, and the run proves
the reviewer read each of them whole, the safeguard against a review that read nothing.
A run stops at `timeout_seconds` in `~/.claude/tools/agent_interop/config.json`, so attach
what the brief names as under review, keep that set small (for a push: the log and the
diff parts), and point the reviewer at the few records it must check. The configured model is
in the same file; `review.py` checks it and the record names it.
Keep the evidence in `_meta/audits/<name>-<date>/`, with a `review.md` that records the
run and the disposition of each finding.

## Design batch (close of a `/design` session)

```text
You are the second reviewer for the Nili game, a small deterministic Godot maze game that
teaches a child to program. Read CLAUDE.md and _meta/core-rules.md first.

The batch under review, written in one design session: <FILES>.
Check it against every file in _meta/decisions/ and design/. The batch is attached as
snapshots; read everything else with your own tools.

Report:
1. Contradictions, inside the batch or with earlier records. Quote both lines.
2. Gaps: what a builder would have to guess.
3. Claims written as settled that only a playtest can settle (core-rule 11).
4. Anything that breaks a core rule.

For each finding: file and line, the problem in one sentence, one concrete example, and a
one-line fix. Rank by severity. If there are none, say so. Read only; change nothing. You
should not need the web; if you fetch a page, never fetch a URL ending in /robots.txt.
```

## Push (before the commits leave the machine)

The reviewed commit is the commit pushed. A fix made after the review, even to the review's
own findings, gets a focused follow-up review before the push, and the push request names
the reviewed commit; a mismatch stops the push. Example: on 2026-12-20 `ace0a22` (fixes to
a push review) was pushed unreviewed, and push review `-d` found a bug in it. Check: `git
rev-parse HEAD` equals the last reviewed commit named in the review's `review.md`.

Save the log and the diff in the review's audit folder first (`review.py` creates the run
folder itself and refuses one that exists): `git log --stat <last pushed>..HEAD` into
`log.txt`, and `git diff <last pushed>..HEAD -- <area>` into one `diff-<area>.patch` per
area, each under 65,536 bytes so the reviewer reads it whole. Leave `_meta/audits/` out of
the diff: it is machine-written evidence. Attach the log and the diff parts only; the
reviewer reads changed files with its own tools.

```text
You are the second reviewer for the Nili game, a small deterministic Godot maze game that
teaches a child to program. Read CLAUDE.md, _meta/core-rules.md and
_meta/engineering-standard.md first.

The commits under review are in <AUDIT FOLDER>/log.txt, and their diff is split by area
into <AUDIT FOLDER>/diff-<area>.patch: <LIST OF PARTS>. These are attached. Read the
changed files in full where the diff is not enough, and anything else you need, with your
own tools. Review evidence under _meta/audits/ is left out of the diff; check it only for
the privacy rule.

Report:
1. Correctness bugs: inputs or states that give a wrong result or a crash.
2. Tests that assert too little: they would still pass with the code broken.
3. Drift from _meta/engineering-standard.md and the code rules it cites.
4. Anything that breaks a core rule, above all determinism (9) and the player's privacy (5).

For each finding: file and line, the problem in one sentence, a concrete failing example,
and a one-line fix. Rank by severity. If there are none, say so. Read only; change nothing.
You should not need the web; if you fetch a page, never fetch a URL ending in /robots.txt.
```
