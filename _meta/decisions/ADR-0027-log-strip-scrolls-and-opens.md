---
title: ADR-0027 The log strip scrolls; tapping a cell opens a card with its cause
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

# ADR-0027: The log strip scrolls; tapping a cell opens a card with its cause

**Decision.** For block 4.1p (the browsable log):

- The strip under the maze scrolls. The "+N" cell becomes a "◀ N more" button, and the
  mouse wheel or a drag also scrolls it. Three cases (requirement R6): while she plays,
  the strip follows and the newest cells show; after she scrolls back, it stays where she
  put it until she returns to the end or a new cell arrives; while the bear walks, its lit
  step stays in view.
- The view switch still decides how cells read (`ADR-0019`): icons in Pictures and
  Symbols, words in Words, code in Code. Scrolling changes none of that.
- Tapping a cell opens a small card above the strip: what happened, in words and code, and
  its cause. A rule shows as its own picture card, as it was when it fired; a key press
  shows as a key cap. A cell with no cause (a Go cell, the goal, a step of the bear's
  walk) shows what happened and no cause badge.
- A full text list of the log is not built now; it can follow if long runs need it.

**Why.** The log stays where it already sits, under the maze (`design/visual-language.md`),
and the detail card reuses the rule cards, which ties each move to the rule that made it.
Both are hypotheses (core-rule 11). The playtest question: does she tap a move and say
what caused it (her key press or a rule, and which rule) without being prompted?

*Amended 2026-12-08 after the push review (`_meta/audits/push-review-2026-12-08-b/`):
kept the view switch and R6's newest cells, said what a cell without a cause shows, and
turned two claims about her into a playtest question.*

**Alternatives weighed.**
- "+N" opens a full list in the right column: everything at once, but a text list, and it
  covers the rules while open.
- Both: two ways to show one thing.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** Recommended on 2026-12-08 (option 1 of 3). Taken under the owner's working
rule of the same day: work through the backlog on recommendations and record the
decisions for review (`_meta/plans/bootstrap.md`, Working mode).
