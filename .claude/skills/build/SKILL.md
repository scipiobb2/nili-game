---
name: build
description: Change the Nili game or its machinery (code, scenes, levels, tests, CI, deploy) through an approved block, with tests and a play check. Manual only, in Claude Code as /build and in Codex as $build.
disable-model-invocation: true
---

# /build

The product and machinery lane. One block at a time.

## Load

1. `~/.claude/CLAUDE.md` § Code and § Refactoring, and `_meta/engineering-standard.md`
2. `_meta/architecture.md`: the core and views boundary, and the target layout
3. The open blocks in `_meta/plans/bootstrap.md`, or the active plan it names

## Present

Follow `_meta/vector-protocol.md`: list the open blocks, recommend one, stop. A named
block skips the list. Before a non-trivial change, present the design and stop again.

If the work spans sessions or restructures the game, it needs a plan first
(`_meta/planning-method.md`). Write the plan and stop.

## Work

1. Run the suite first: `./game/run_tests.sh`. Note the baseline.
2. Write or extend the tests before the change where the behaviour is known. Plant a break
   to see each new test fail, in a copy, never with `git checkout`.
3. Make the change inside the block's scope. Keep the core deterministic (core-rule 9).
4. Run the whole suite. Green means `All tests passed` and no new warnings.
5. For anything the player sees, run the scripted play check yourself
   (`game/tests/visual/`): extend its driver and procedure to cover the block, run it, look
   at every shot, and add a dated record. Hand the check to the owner only for what you
   cannot see or do, never because they would be quicker.

## Close

- Tick the block in its plan with one or two lines on what changed.
- A decided fork becomes a decision record.
- Then `/handoff`, or continue with the next block if the owner says so.
