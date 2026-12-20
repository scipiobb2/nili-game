# Design batch review, 2026-12-20 (b): exploring in the dark

**Status:** closed. Two runs; 15 findings, then a focused follow-up with 5 partly fixed and
4 new; all 24 dispositioned as fixed in the records. The fixes after run 2 were not
reviewed again (no author/judge loop); the next push review sees them.

## The batch

Block 4.20's design and the owner's lamp decision with how block 4.31 built it:
`design/exploring-in-the-dark.md`, `ADR-0046` to `ADR-0049`, the curriculum entry
"Exploring in the dark", plan blocks 4.20, 4.26, 4.29b, 4.31 to 4.35; also the banners on
`ADR-0011` and `ADR-0038` and catalogue entry L7 and open decisions in
`design/capabilities.md`. Written by Claude; reviewed by Codex (core-rule 12).

## Runs

- A first launch failed before starting Codex: the output folder already existed
  (`STOP: [Errno 17] File exists`). It counted as one launch in the session ledger. Rerun
  into `run-1/`.
- **Run 1:** target Codex, model `gpt-6.3-astra` (verified by `review.py`), effort `high`
  (configured; applied effort is not independently reported). Session
  `01a29563-8bdd-7d80-b30b-c365b129fc02`
  (`codex://threads/01a29563-8bdd-7d80-b30b-c365b129fc02`). Brief `brief.txt`, evidence
  `run-1/`. Seven files attached. Codex noted `ADR-0011`, `ADR-0038` and the catalogue were
  not attached and read them from disk; run 2 attached them.
- **Run 2 (focused follow-up):** same model and effort. Session
  `01a29568-b6d4-7532-bfd8-84c871a1cd00`
  (`codex://threads/01a29568-b6d4-7532-bfd8-84c871a1cd00`). Brief `brief-2.txt`, evidence
  `run-2/`. Nine files attached.

## Dispositions, run 1

| # | Finding | Disposition |
|---|---|---|
| 1 | A lamp-size change has no deterministic point | Fixed: reach changes only between Gos; the lab's sizes and `L` wait during a Go (design §1, `ADR-0047`, block 4.32) |
| 2 | `ADR-0011` and `ADR-0038` still said sight is drawing only | Fixed: banners say they hold until block 4.32 lands, then `ADR-0047` supersedes |
| 3 | No map update and playback order | Fixed: five ordered map events, each naming its tiles; playback follows them (design §1) |
| 4 | Python check cannot prove map equality | Fixed in run 2's form (see run 2, item 3) |
| 5 | Passage cards cannot express Trémaux | Fixed in run 2's form (see run 2, items 1 and 6) |
| 6 | Pet progress counted in one place only | Fixed: loop, Go queue, log strip and Python check, one `pet_returned` event (`ADR-0048`) |
| 7 | Looking ahead both adds and reads | Fixed: only the lamp and the pet add; cards read; remembered tiles stay known |
| 8 | Exit route lacks rules | Fixed: chalk a wall, may go back, ties by `RuleRunner.WAY_ORDER`, no route no move |
| 9 | "One step a pass" conflicts with `ADR-0014` | Fixed: one step each time the action runs; curriculum fixed in run 2 |
| 10 | Pet direction, reach and result unclear | Fixed: `send_pet()` the way the hero faces, follows bends, stops, lights one beyond; a side effect, not a return value; L7 fixed in run 2 |
| 11 | Looking back is not 4.15's missed mark | Fixed: kept separate |
| 12 | First numeric card lacks build requirements | Fixed: block 4.26 lists picker, values 2, 3, 5, default 3, save, undo, Python, events, numeric telemetry |
| 13 | Lamp wording overstated the build | Fixed in run 2's form (see run 2, item 9) |
| 14 | Catalogue still showed answered questions | Fixed: 1, 2 and 4 marked answered (`ADR-0040`); 3 split into the owner's part and the recommended part |
| 15 | Teaching claims stated as fact | Fixed: marked as hypotheses in `ADR-0046`, `ADR-0048`, `ADR-0049` |

## Dispositions, run 2

| # | Finding | Disposition |
|---|---|---|
| 1 | The Trémaux program needs an `else` that does not exist | Fixed: block 4.34 builds "last otherwise" (S16); `ADR-0049` and design §4 show the program with it |
| 2 | Exact replay promised through telemetry without its inputs | Fixed: the local run log replays the map exactly; telemetry unchanged unless a learning question needs it |
| 3 | Map check compares coordinates, not contents | Fixed: compare every known tile and what it is; a second planted break (a wall stored as floor) |
| 4 | Two pet calls (`scout(5)`, `send_pet()`) | Fixed: L7 now `send_pet()`, five steps walked, one tile beyond lit |
| 5 | `pet` cell missing from telemetry's kinds | Fixed: `pet` joins both kind lists in block 4.35; the count stays local |
| 6 | The guarantee assumes fresh marks | Fixed: stated (from the run's start, no marks, nothing else moving the hero); the hand-walked case tested apart |
| 7 | "Reveals in every sight mode" mixed knowledge and drawing | Fixed: knowledge grows in every mode; each mode's own rule decides what is drawn |
| 8 | Curriculum kept "one step a pass" | Fixed |
| 9 | "Every level opens in the lamp" contradicts the kept sight | Fixed in `ADR-0046` and the plan: the game launches in the lamp; changing levels keeps the chosen sight |
