# Push review, 2026-12-04

**Status:** closed. The first push review under core-rule 12 (`ADR-0020`). Seven findings;
six fixed, one deferred, by the owner's answer "all as recommended". A focused follow-up
confirmed the fixes and found two weak tests, since strengthened.

## Run 1: the 21 commits since the last push (`5776371..d947fa8`)

- Target Codex, model `gpt-6.1-sol` (verified), effort `high` (configured). Kind
  `acceptance`. Codex session `01a24429-d2a8-75a1-a0f3-082ac6263378`. Evidence in `run-1/`.
- Attached: `log.txt` and the diff split by area under the 65,536-byte read limit
  (`diff-core`, `diff-views`, `diff-tests`, `diff-governance`, `diff-design`). Review
  evidence under `_meta/audits/` was left out of the diff and scanned for privacy only.
- Brief: `brief.txt`. Codex: no core nondeterminism; no prohibited player data.

| # | Finding | Disposition |
|---|---|---|
| 1 | Rule edits during playback can drop a queued Go by the old program | Fixed: the rule panel is locked while a Go plays back |
| 2 | The Code view has no pointer and does not scroll | Deferred to block 4.1n |
| 3 | The route stays at the old scale after a resize | Fixed: pixels worked out when drawing |
| 4 | The bear's lit cell trails its step | Fixed: new `step_started` signal lights the cell as the step starts |
| 5 | Card backs omit `hero.` | Fixed: built from `Rule.to_python()` |
| 6 | The route-cleaning test never runs the cleaned route | Fixed: the test completes the hand-over and checks 7 steps and the score |
| 7 | `get_path_tiles()` returns internal positions | Fixed: copies |

Fix commit `133d61e`: each fix's test failed with a planted break; 104 tests passed.

## Run 2: focused follow-up on `133d61e`

- Codex session `01a24441-7032-7e82-b11e-3d3fbbc05dc3`. Evidence in `run-2/`. Attached:
  `followup-diff.patch` and run 1's result. Brief: `followup-brief.txt`.
- Verdict: all six fixes correct by inspection; no new regression. Two tests guard too
  little:

| # | Finding | Disposition |
|---|---|---|
| 1 | The bear test covers only the instant walk; reconnecting the strip to `acted`, or moving the animated signal, would pass | Fixed: a timed scene test checks cell 0 is lit while the first step runs; both regressions planted, both caught |
| 2 | The card test covers `back_code()`, not what `_draw_back()` draws | Fixed: `_draw_back` draws exactly `back_layout()`, which the test checks; old strings planted in it, caught |

These test changes were not sent for a third review: they answer run 2's findings, and
each was seen to fail on the exact regression the reviewer described. 105 tests pass.
