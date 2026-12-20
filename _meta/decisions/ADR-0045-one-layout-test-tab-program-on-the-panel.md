---
title: ADR-0045 One layout, a Test tab on the editor screen, and the program's name and switch on the panel
type: decision
status: accepted (the owner, 2026-12-20: "Go", to the three recommendations); details taken on recommendation (owner to review)
date_added: 2026-12-20
---

# ADR-0045: One layout, a Test tab, the program on the panel

**Decision.** After the owner tried the editor screen (blocks 4.21d and 4.21e):

1. **One layout: Column.** The "Layout: Column | Workshop" row goes. Workshop existed to give
   editing room beside the maze (`ADR-0032`); the editor screen has that job now
   (`ADR-0043`). The Mini layout of `ADR-0016` stays a later block (4.5).
2. **A "Test" tab on the editor screen** (block 4.21f, replacing its first design). It shows
   the maze the owner came from, played as a separate copy: the real attempt, the hero, the
   chalk and the dice are left as they were. Go, "Restart" and "New maze" (a fresh random
   maze of the same size, for the test only). The cards on the left show yes, no and the
   pointer while it runs. A "Test" button in the top bar lets go of the selection and opens
   the tab; after an edit the right side comes back to the tab last shown. Mazes made for one
   card or block come later, with the teaching ladder (4.1x) and programs at scale (4.30), as
   another choice in the same tab.
3. **The program on the panel.** A row under the panel's header: "Program: Fox · changed"
   (or "not saved"), the same words as the editor's top bar, and a "Switch" button that lists
   the saved programs. A switch loads the program through the editor's undo, so it can be
   taken back; nothing is asked when the current program has unsaved changes. Editing stays
   on the editor screen.

Taken on recommendation (owner to review): the Test tab's maze is the one the owner came
from, not a fixed test maze, played as a fresh attempt from its start; "New maze" keeps the
size and difficulty and is greyed where the lab's is; a test run is recorded nowhere (no
telemetry, no run log); one test Go at a time, with no queue; a test win shows "The test hero
reached the exit." and no honey; the switch list shows the programs by name; keys 1 to 9 and
the panel's switches use the editor's undo, which lasts the session.

After the design review of 2026-12-20 (`_meta/audits/design-batch-review-2026-12-20/`): the
maze's keys wait while the editor is open; "Done", "Programs" and the tabs wait while a test
plays; "changed" stands apart from a long name.

The owner's own additions after trying it, 2026-12-20:
- **Name and save from the top bar,** next to "Done": a tap on the name types it (a rename,
  or a save of an unsaved program), and "Save" saves changes at once. "Programs" stays for
  the others. ("I need the ability to save and edit the name ... on the top where next to
  the button done.")
- **Speed in the Test tab:** "Slower -", "Speed Nx", "+ Faster" and the - and + keys, the
  game's one speed. ("It doesn't make sense to test on initial speed all the time.")
- **Stop and Step in the Test tab:** "Stop" beside Go; "Step" runs one round and pauses.
  ("I should also have a stop ... a way to run like only one step of a loop".) Taken on
  recommendation (owner to review): a step is one round, a pass of the running block, not
  one rule check, since the core runs a pass at a time; a paused Go still holds editing.
- **The test run's id:** a run log of its own with "Test run: <id>" and "Copy" ("see the
  name of the log of the maze, so I can refer it to the agent"). This reverses the detail
  above that a test run is recorded nowhere: still no telemetry, but a local log, never
  sent, its header marked `editor_test` with the maze it ran on, as the design review of
  2026-12-20 asked for any test log (finding 9).
- **More complex work stays on the main screen** (the owner's view, agreed): the Test tab is
  for quick checks; long runs, the log strip, the bear and the maze lab are the maze's.

**Why.** The owner, 2026-12-20: "do we need the workshop and column layouts anymore?";
"after I create a program ... I do want to be able to test it"; "where do I see the name of
the program I'm using right now?"; "switch between programs quickly, probably also without
going into edit rules".

**Alternatives weighed.**
- Keep Workshop: a wider Code view during a Go, for one more control and a smaller maze.
- "Try it": back to the real maze with a Go, then "Back to editor". Simplest, full size; the
  rules are out of sight while it runs.
- A maze always visible in a corner of the editor: always there; squeezes the choices.
- A fixed test maze or one per card family now: before the teaching ladder says which.
- Ask "Save changes first?" on a switch: safer, one more step every time.

**Supersedes in part.** `ADR-0032` (the Workshop layout; its Code view pointer stays) and
the test-maze paragraph of `ADR-0044` point 13 and `design/rule-editor.md`.

**Reversible?** Yes; view code and one panel row. An unsaved program replaced by a switch
comes back only through undo, within its 20 edits.
