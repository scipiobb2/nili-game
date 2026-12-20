---
title: ADR-0032 Workshop layout, first version, and the Code view's pointer
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

> **Superseded in part 2026-12-20 (`ADR-0045`):** the Workshop layout and the layout switch go;
> the column is the one layout. The Code view's pointer stays.

# ADR-0032: Workshop layout, first version, and the Code view's pointer

**Decision.** For block 4.1n:

- **The Code view's pointer** (`ADR-0015`, push review 2026-12-04). During a Go, the `if`
  line of the rule being read ends with `# <- now`, after its "yes" or "no", and the
  program scrolls so that line shows. It is a comment, so the text stays Python.
- **Workshop, first version** (`ADR-0016`). A row "Layout: Column | Workshop" sits above
  the view tabs. Workshop widens the program to about half the screen (never narrower
  than the column) and the maze shrinks to fit the rest; the log strip and the controls
  hint follow. While editing in Workshop, the tray of pieces sits beside the rules
  instead of above them, so three rules and a note fit (the editor play check of
  2026-12-08 found the third rule pushed out of view in Column).
- **Mini waits** as block 4.5. `ADR-0016` builds it last, and nothing needs it yet: it
  also needs a compact speed row and a summary of the cards, which the teaching ladder
  (4.1x) may change.
- Switching layout never changes the program or a Go in progress; it only renders.

**Why.** The pointer was asked for in the push review of 2026-12-04 and keeps the Code
view in step with the cards. Workshop answers a real shortage of room seen while editing;
the rest of the Workshop idea (each card with its code beside it, grown-up challenges)
waits for programs that need it. Whether she follows a Go better in either layout is a
playtest question (`ADR-0016`).

**Alternatives weighed.**
- All three layouts now: complete, but Mini and a full Workshop would be guesses before the
  teaching ladder says how long programs get.
- Only the pointer, and a smaller tray in Column: less code, but the column stays full and
  the next card or note overflows again.

**Forecloses.** Nothing.

**Reversible?** Yes; it is view code.

**Source.** Block 4.1n. Taken in backlog mode (`_meta/vector-protocol.md`).
