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

- **The library is a class from the start** (amended 2026-12-04, the owner's choice). The
  hero is an object; her program calls it: `if hero.only_one_way_on(): hero.take_that_way()`.
  The maze and the chalk are objects the hero asks, so a reader sees where each answer
  comes from. Inheritance, a later topic (`design/concept.md`), then has a base.

Example, at the grown-up level:

```python
class Hero:
    DIRECTIONS = (UP, DOWN, LEFT, RIGHT)

    def __init__(self, maze, chalk):
        self.maze = maze
        self.chalk = chalk

    def ways_on(self):
        return [d for d in self.DIRECTIONS
                if d != self.back()
                and self.maze.is_open(self.position + d)
                and not self.chalk.is_marked(self.position + d)]

    def only_one_way_on(self):
        return len(self.ways_on()) == 1
```

Plain functions were weighed for the library: the shortest program text, but every card's
code would change at a later switch to classes.

- **The library has levels** (amended 2026-12-04, the owner's choice). Each level is its
  own real-Python file; the first two are Child and Full. A simpler level zooms out (lower
  methods count as given, shown without a body) and uses plainer syntax (no `__init__`
  on show, a loop instead of a comprehension). The CI test runs every level and checks
  that each gives the same runs as the game, so simplifying stays deterministic.

Example, at the Child level:

```python
class Hero:
    def only_one_way_on(self):
        return self.count_open_ways() == 1

    def turn_back(self):
        self.move(self.back())
```

Weighed for the levels: our own simplified language compiled to Python (a compiler to
keep, and she would learn something that is not Python), and a tool that simplifies the
full library automatically (fragile, and may read worse than hand-written code).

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
