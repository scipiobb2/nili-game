# Design-batch reviews, 2026-12-08

Core-rule 12 reviews of the design sessions run in backlog mode on 2026-12-08. One run per
batch.

## Run 1: block 4.1q, the way back (`ADR-0030`)

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high`. Kind
  `acceptance`. Session `01a25882-0ed5-72c0-8137-f3b924d94d25`. Evidence in `run-1/`;
  brief `brief-4.1q.txt`; attached `ADR-0030`, `ADR-0010`, `design/visual-language.md`,
  `design/curriculum.md`.
- Seven findings, all accepted.

| # | Finding | Disposition |
|---|---|---|
| 1 | The visual record calls the dashed tile built before the code exists | Accepted: the block was built right after the review, and the entry was true when committed. The owner's bump case is now a unit test, a scene test and play-check shot 07a |
| 2 | The vocabulary draws "one way on" with three walls, which under `ADR-0030` is a dead end | Fixed in `design/visual-language.md`: two side walls, the way back dashed, one onward arrow |
| 3 | No playback timing for the dashed tile | Fixed in `ADR-0030`: each shown move outlines its starting tile; built that way and tested |
| 4 | "Turn back" with no way back has no stated result | Fixed in `ADR-0030`: "yes", no move, nothing in the log, and `back()` follows it; tested |
| 5 | The log summary gives every cell a cause | Fixed: "when it has one" |
| 6 | `ADR-0010`'s open line and `ADR-0011` still name facing as a rule input | Fixed in both |
| 7 | "Still surprising" claims how she would react | Fixed: "a bump would still change which exits count" |
