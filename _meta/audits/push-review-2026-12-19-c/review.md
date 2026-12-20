# Push review, 2026-12-19 (c): the commits after the first push review

**Status:** dispositioned; all findings fixed and checked; push approved by the owner
("run the short review, then push"). Commits reviewed: `0852354..dd3dad0` (blocks 4.28 and
4.29, the program store, records).

## Model

Codex `gpt-6.3-astra`, effort `high`, from `~/.claude/tools/agent_interop/config.json`; the
run verified the model; applied effort is not independently reported.

## Run 1

Session `01a2912f-0f48-7380-a2b7-8e659716ba63`; brief `brief.txt`; evidence `run-1/`.
Thirteen findings; recommendation: hold the push until 1 to 3 are fixed. All accepted.

| # | Finding | Disposition |
|---|---|---|
| 1 | A failed program save could leave a broken file | The write is checked and flushed before the rename; on failure the old file stays |
| 2 | A damaged program could load (count 99, two loops at once) | Every field is checked: names, types, count 0 or 2 to 20, one loop at most, no unknown fields. Tests |
| 3 | A newer program file was lost at the first edit | A file this build cannot read is set aside as `current.unreadable.json` before a save. Test |
| 4 | Two 8-character ids could share a file | An id whose file exists is skipped, five tries. Test |
| 5 | The lab showed an id with no log behind it | `start` returns "" on failure; the lab shows "no log" and greys Copy |
| 6 | Run logs grew without end | The newest 200 files stay; a file stops at 20,000 lines with a "cut" line (`config/program.tres`). Tests |
| 7 | Two open games shared one temporary file | Each save has its own temporary file |
| 8 | The run header had no maze version | `maze_version` from the spec, as telemetry keeps it |
| 9 | The run-log test passed with no events written | It compares every event in order, the header fields and both program lines |
| 10 | Reverting the limit to 30 passed | A ring test runs the shipped config and asserts exactly 500 rounds and the stop |
| 11 | The program store test compared the writer with itself | A fixed version-1 file, the saved field names pinned, five malformed files |
| 12 | Loose types | The id source is typed (`UuidSource`), typed arrays, `Variant` at the JSON boundary |
| 13 | The push range left out a commit | The resume pointer names `origin/main..HEAD` |

Planted breaks: dropping the two-loops check fails two program-store tests; dropping the
pruning fails two run-log tests. Suite green, 335 tests.
