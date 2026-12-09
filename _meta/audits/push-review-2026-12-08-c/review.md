# Push review, 2026-12-08 (third)

**Status:** closed; pushed with the owner's yes ("run the push review and push"). Covers
the nine commits after `e3e3130` (`3d21aef` to `1675529`). All fourteen findings fixed in
one commit before the push; each fix's test was seen to fail on a planted break (ten breaks,
plus the earlier Python ones). Suite: 209 Godot tests and 5 Python tests, all passing.

## Run 1

- Target Codex, model `gpt-6.2-astra` (verified by `review.py`), effort `high`. Kind
  `acceptance`. Session `01a258d3-313d-7ca1-a6b3-720ac9b23c5a`. Evidence in `run-1/`;
  brief `brief.txt`; attached `log.txt` and five diff parts.
- Codex found no privacy breach and no determinism fault, and recommended holding the push.

| # | Finding | Disposition |
|---|---|---|
| 1 | An interrupted save can erase the honey total | Fixed: write a temporary file, then rename it over the save; test |
| 2 | Two open games overwrite each other's jars | Fixed: adding reads the file again first; test. No lock between processes |
| 3 | The reader ignores the version and accepts part jars | Fixed: a missing or other version, or a part or negative jar, counts 0; test |
| 4 | Switching layout during playback jumps the hero ahead | Fixed: during playback the refit keeps the shown tile; test switching mid-Go |
| 5 | The log shows calls the Python hero cannot run | Fixed: `full.py` defines `move_up()` and the others; the goal reads `# goal reached`; a Python test runs each log line in both levels |
| 6 | No case reaches the `take_that_way` guard | Fixed: case "take that way at a dead end does nothing". The earlier claim that no condition reaches the guard was wrong: "dead end" does, with no way on |
| 7 | Regenerating can fail before the stored runs exist | Fixed: the Python check waits while `NILI_REGENERATE_GOLDEN=1` and says so |
| 8 | Without python3 the suite still reports success | Fixed: it fails, unless `NILI_SKIP_PYTHON_CHECK=1`, which only CI's Godot job sets (its format job runs the check) |
| 9 | The restart and Undo test proves neither | Fixed: two tests; the restart one runs in the tree and waits past the walk; the Undo one checks "0 cuts x 1 = 9" |
| 10 | An open log card can describe the wrong cell | Fixed: it follows its cell, closes when the cell leaves the view, and updates when a Go turns into "nothing happened"; tests |
| 11 | The pointer test accepts the wrong rule | Fixed: it checks line 59 (rule 30) and that the line is inside the visible area |
| 12 | The missed-mark tests miss two promises | Fixed: a once-per-pass test (missed in the dead end and again on T); the scene test reads the card itself |
| 13 | Both maze readers accept ambiguous rows | Fixed: both refuse uneven rows, unknown symbols, and anything but one S and one G; tests |
| 14 | Two play-check criteria describe the wrong screen | Fixed: shot 02 names T (3, 1) and J (3, 2); shot 06 expects `# no, then yes: too late` on rule 1 |

No follow-up run: the fixes are each pinned by a test seen to fail, and the owner's yes
covers the push.
