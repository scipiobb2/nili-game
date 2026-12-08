---
title: ADR-0023 Rules are built from picture cards by dragging, or by tapping
type: decision
status: accepted
date_added: 2026-12-07
---

# ADR-0023: Rules are built from picture cards by dragging, or by tapping

**Decision.**

- In edit mode the rules are picture cards, as in play mode. A tray above them holds the
  pieces: the "when" pictures (conditions) and the "do" arrows (actions).
- **Drag:** she drags a piece onto a rule to put it in that rule; a "when" piece replaces
  the condition, a "do" piece the action, wherever on the card it lands. She drags a rule
  onto another rule to move it to that place.
- **Tap, the second way:** she taps a piece, which stays marked as chosen, then taps a
  rule to put it there. Up, Down and Delete buttons stay beside each rule, so every edit
  can be made without dragging.
- Both ways call the same edits on the rule panel, so they cannot drift apart.

**Why.** The owner leans to dragging (2026-12-04): rules are placed in a structure, like
building with bricks. Dragging means holding a button while moving, which is hard for a
young child on a laptop trackpad, and which device she plays on is still open
(`design/requirements.md`). Tapping covers that until the device is known. Whether she
prefers either way is untested until a playtest (core-rule 11).

**Alternatives weighed.**
- Drag only: the building feel, but hard on a trackpad.
- Tap only: works on every device, but feels less like assembling.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** The owner's answer "3, as you recommended", 2026-12-07 (block 4.1h).
