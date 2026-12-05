---
title: ADR-0018 The hero's library is real Python, proven equal to the game by a test
type: decision
status: accepted
date_added: 2026-12-04
---

# ADR-0018: The hero's library is real Python, proven equal to the game by a test

**Decision.**

- The Code view has a second page, the hero's library. It defines every condition and
  action in plain Python, down to the hero's primitives: `is_open`, `is_chalked`, `back`,
  `move`, `chalk`. The primitives are the hero's body and are not defined further.
- The library is one `.py` file in the repository. The game displays that file as it is.
- A CI test runs the program and the library in real Python against a small mock maze,
  and compares each run with the game's run on the same mazes, event by event. Drift
  fails the build.
- The game still interprets the rules itself; no Python runs inside the game
  (`ADR-0001` holds).

Example of the library's level:

```python
def ways_on():
    return [d for d in DIRECTIONS if d != back() and is_open(d) and not is_chalked(d)]

def only_one_way_on():
    return len(ways_on()) == 1

def turn_back():
    move(back())
```

**Why.** The owner, 2026-12-04: the Code view should be actual Python with proper
definitions, and deterministic. Only code that runs can prove the shown code behaves like
the game. CI already has a Python 3.12 job (`.github/workflows/ci.yml`), so nothing new is
installed.

**Alternatives weighed.**
- A hand-written library with no executable check: cheaper, but the shown code can drift
  from the game silently, the fault this `/design` set out to fix.
- Names with one-line descriptions: cheapest, but not proper definitions.

**Forecloses.** Nothing. It keeps a later desktop "expert mode" with real Python
(`ADR-0001`, Forecloses) within reach.

**Reversible?** Yes.

**Source.** The owner's answer to decision F of the execution-model `/design`,
2026-12-04.
