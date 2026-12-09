---
title: Playtest standard, how one playtest runs and is recorded
type: note
status: active
date_added: 2026-12-02
---

# Playtest standard

A playtest is how a design or teaching claim gets settled (core-rule 11). It takes the
place of the frozen experiment in the `build-experiment` module: here the test is a child
playing, and the evidence is what she did.

## The lifecycle

1. **Question, frozen first.** One claim per session, written before she plays, with what
   would count as yes and as no. Example: "She understands that Go runs the queue. Yes: she
   queues three or more moves before pressing Go, without being told. No: she presses Go
   after every move."
2. **Build.** The exact build: its git commit or tag, and where it runs (web link or desktop).
   Telemetry on.
3. **Watch list.** Two to five things to watch, from the question.
4. **Session.** She plays. The owner watches and does not help unless she is stuck for a set
   time, agreed in step 3 (for example, two minutes). Any help given is noted.
5. **Record.** Right after, in `playtests/YYYY-MM-DD-<slug>.md`:
   - the question, build and watch list, unchanged
   - what she did, in order, with short quotes of what she said
   - where she got stuck, and for how long
   - help given
   - a telemetry summary for the session
6. **Verdict.** Yes, no, or unclear, against the frozen criteria. The criteria are never
   rewritten after the session; a better question goes to the next playtest.
7. **Decision.** What changes, as a block in the plan or a decision record. "Nothing" is
   a valid decision and is written down.

## Rules

- Records may name the player (core-rule 5). No photos, video or voice in the repository.
- Session length follows her, not the plan. A session she ends early is still recorded.
- Other children: only with their parent's agreement (core-rule 8), and recorded as
  "player 2", "player 3".
- `/playtest` creates `playtests/` with the first record. Until the repo is private, that
  folder stays out of git (`.gitignore`).

## Owner play

Between her playtests the owner plays each new prototype and sends notes. Example: does
pressing Space give visible feedback when no rule applies?

- **What it settles:** whether a control works and reads clearly to an adult, and what
  gets built next. It never settles what she learns or enjoys; that stays a hypothesis
  until her playtest (core-rule 11).
- **Record:** each point becomes a plan block or a decision record that cites "the
  owner's play, YYYY-MM-DD". A play that raises several points gets a dated section in
  `design/concept.md` first (example: "E3 and the rule cards, the owner's play,
  2026-12-04").
- **No frozen question and no verdict.** It needs no `/playtest` run.
