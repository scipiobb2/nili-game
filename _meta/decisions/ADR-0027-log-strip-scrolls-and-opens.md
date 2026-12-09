---
title: ADR-0027 The log strip scrolls; tapping a cell opens a card with its cause
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

# ADR-0027: The log strip scrolls; tapping a cell opens a card with its cause

**Decision.** For block 4.1p (the browsable log):

- The strip under the maze scrolls. The "+N" cell becomes a "◀ N more" button, and the
  mouse wheel or a drag also scrolls it.
- Tapping a cell opens a small card above the strip: what happened, in words and code, and
  its cause. A rule shows as its own picture card, as it was when it fired; a key press
  shows as a key cap.
- A full text list of the log is not built now; it can follow if long runs need it.

**Why.** The log stays pictures, in the place she already looks
(`design/visual-language.md`), and the detail card reuses the rule cards she knows, which
ties each move to the rule that made it. Untested until a playtest (core-rule 11).

**Alternatives weighed.**
- "+N" opens a full list in the right column: everything at once, but a text list, and it
  covers the rules while open.
- Both: two ways to show one thing.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** Recommended on 2026-12-08 (option 1 of 3). Taken under the owner's working
rule of the same day: work through the backlog on recommendations and record the
decisions for review (`_meta/plans/bootstrap.md`, Working mode).
