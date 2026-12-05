---
name: handoff
description: Close a Nili game session so a cold one can resume from the files alone. Confirms everything learned landed in a file, updates the resume pointer and the brief, and commits named paths. Pushes only when the repo is private or the owner says so. Manual only, in Claude Code as /handoff and in Codex as $handoff.
disable-model-invocation: true
---

# /handoff

**The one question:** if the next session starts with nothing but `CLAUDE.md` and
`_meta/session-state.md`, does it know where to pick up and what not to redo?

## Steps

1. Run `date +%Y-%m-%d`.
2. Sweep the session. Each decision, finding and open question goes where it will be found:
   a decision record, the plan's blocks or open decisions, a standard, or a playtest
   record. Update the Status column of `_meta/brief.md`.
3. Update `_meta/session-state.md`: today's date, the session number, what is live, what
   waits on the owner, and the recommended next block. A pointer, under 40 lines.
4. Check the plan's governance revisit trigger (session count or date). If it has passed,
   say so in the report.
5. Check that no tracked file names or describes the player (core-rule 5):
   `git diff --cached` and the session's new files.
6. Commit by name: `git add <paths>`, then `git commit -F <message file> -- <paths>`.
   Never `git add -A` or a bare `git commit`. End the message with the attribution the
   session's instructions give.
7. Push with `git push origin HEAD` only if the repo is private or the owner said so for
   this push (core-rule 7), and only after the other model has reviewed the commits since
   the last push and its findings went to the owner (core-rule 12). Otherwise say the
   commits are local.
8. Confirm with `git status -sb` that nothing tracked is left behind, and that
   `git ls-files Raw Input playtests` prints nothing while the repo is public.
9. Report what landed, what is next, and any question for the owner, in plain words.
