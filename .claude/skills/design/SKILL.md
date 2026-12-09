---
name: design
description: Design what a level, mechanic or programming concept in the Nili game teaches and how the player meets it. Writes to design/. Manual only, in Claude Code as /design and in Codex as $design.
disable-model-invocation: true
---

# /design

**The one question:** what does this teach, and how will the player meet it?

## Load

1. `design/vision.md` and `design/curriculum.md`, if they exist yet. If the vision is not
   ingested, say so: `/ingest` it first, or work from `_meta/brief.md` and mark the result
   provisional.
2. The playtest records in `playtests/` that touch the topic.
3. The design blocks and open decisions in `_meta/plans/bootstrap.md`.

## Present

Follow `_meta/vector-protocol.md`: list open design questions and design blocks, recommend
one, stop. A named topic skips the list.

## Work

For a level or mechanic, settle and write down:

- **The concept** it teaches, and the one it assumes the player already has.
- **How she meets it**: what the level shows, what makes the old way tedious or impossible,
  and what success looks like on screen.
- **Blocks allowed** in the level, and the step limit.
- **Failure**: what a wrong program does, and how the game shows it (bonk, not an error).
- **What to watch** in a playtest to know it worked.

Real forks (two ways to teach the same idea) are interviewed, not decided silently.

## Close

- Write the curriculum entry in `design/curriculum.md`, and a decision record for each
  decided fork. A hand-made level also gets `design/levels/<nn>-<slug>.md`, created by its
  first `/design`; generated mazes need none (`design/concept.md`, Random mazes).
- Everything here is a hypothesis until a playtest settles it (core-rule 11). Mark it so.
- Add any build or playtest block it implies to the plan.
- Have the other model review the session's batch of records (core-rule 12), and
  disposition its findings before closing.
