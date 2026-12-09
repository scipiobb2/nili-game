# Push review, 2026-12-08 (second)

**Status:** closed. Finding 1: the owner chose "just rephrase it" and to move on
(2026-12-08); the line now names "the owner's household KB project", and history is left
as it is. Pushed with the owner's yes. Covers the commits after
`26a9ed9`: `587be3c`, `6914023`, `c275deb`, `57945dc`. Documents only, no code.

## Run 1: the four commits

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high`. Kind
  `acceptance`. Codex session `01a2583c-3fc9-7c62-839c-ca91d2a01c63`. Evidence in
  `run-1/`; brief `brief.txt`; attached `log.txt` and `diff-docs.patch`.
- Codex recommended holding the push until finding 1 is resolved.

| # | Finding | Disposition |
|---|---|---|
| 1 | A project-folder name that holds a street name sits in `vector-protocol.md`'s `source:` line and in a new review snapshot; it may locate the player | With the owner. Already public since 2026-12-02 in `vector-protocol.md` and four earlier snapshots, so this push adds a copy, not a first exposure. The label is replaced with a generic one; old snapshots and history are unchanged |
| 2 | Backlog mode against "present it and stop" and the router's "decisions are interviewed" | Fixed: both now name backlog mode as the exception for reversible forks; a fork with no confident pick still stops |
| 3 | The resume pointer sends the next session back to Phase 6 and queues 4.1z before 4.1x | Fixed |
| 4 | Counting the bear's replay as the Recorder would break requirement R2 | Overtaken: the owner parked the Recorder (`ADR-0029`); R2 is marked parked |
| 5 | `ADR-0027` drops the view switch and R6's newest cells | Fixed in `ADR-0027` and R6: three cases (playing, scrolled back, bear walking) |
| 6 | The detail card promises a cause for cells that have none | Fixed: Go, goal and bear cells show no cause badge |
| 7 | `ADR-0027` states her behaviour as observed | Fixed: a playtest question instead |
| 8 | The backlog-file decision has no record | Fixed: `ADR-0028` |
| 9 | Review brief attachment instructions conflict | Fixed in `review-briefs.md` |
| 10 | The index says every audit is a folder | Fixed: names the founding-review file |

## Run 2: focused follow-up on the fixes

- Target Codex, model `gpt-6.2-astra` (verified), effort `high`. Session
  `01a25840-1477-74f1-91c4-4456de06f6ee`. Evidence in `run-2/`; brief
  `followup-brief.txt`; attached `run-1/result.md` and `followup-diff.patch`.
- Six of findings 2–10 resolved, three partly resolved (3, 4, 5). Standing instructions:
  no tactical lines.

| # | New finding | Disposition |
|---|---|---|
| 1 | The Recorder is still a live requirement and the router's spine | Fixed: `ADR-0029`; R2 and its check marked parked; the router calls the spine the first plan and points at `design/curriculum.md` |
| 2 | The resume pointer's opening still says Phase 6 is next | Fixed |
| 3 | R6, `ADR-0027` and the replay test need three separate cases | Fixed in R6 and `ADR-0027`; the test already pins the bear case |
| 4 | The playtest question asks for a rule on a key-press move | Fixed: "what caused it (her key press or a rule, and which rule)" |
| 5 | The owner's time-and-points reason reads as settled | Fixed: labelled the owner's hypothesis in `ADR-0029` |
| 6 | `ADR-0028` gives an unexplained count of open blocks | Fixed: count removed |

No third run: these are wording fixes to the run-2 findings (no automatic author/judge
loop, `~/.claude/CLAUDE.md` § Independent governance reviews).
