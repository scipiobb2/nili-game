---
title: ADR-0026 Every Go leaves a cell in the log strip; a Go that changes nothing says so
type: decision
status: accepted
date_added: 2026-12-08
---

# ADR-0026: Every Go leaves a cell in the log strip; a Go that changes nothing says so

**Decision.**

- Every Go that runs adds a "Go" cell to the log strip before its effects: a play
  triangle in the picture views, "Go" in Words, `# Go` in Code. One cell per Go, also for
  a Repeat or "until stuck" run.
- When the whole Go changed nothing (no move, no chalk mark), its cell turns into
  "nothing happened": an outlined triangle with a dash, "nothing" in Words,
  `# Go: nothing happened` in Code.
- A Go with no rule switched on also leaves a note: "No rule is switched on. Press 1-9 or
  Edit rules to switch one on."
- The bear's walk rebuilds the strip from the route, so Go cells never reach it.

**Why.** The owner's play, 2026-12-08: pressing Space with rules that said no showed only
a small badge, and with no rule on showed nothing at all, so a Go looked like nothing had
happened. The strip is where she already looks for what happened. Whether this is enough
is untested until a playtest (core-rule 11).

**Alternatives weighed.**
- A thought bubble over the hero: keeps her eyes on the maze, but leaves no history.
- A flash of the rule panel: visible, but says nothing about the result.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer "those recommended", 2026-12-08 (block 4.1y).
