---
title: ADR-0031 How the hero's library is laid out, shown and checked
type: decision
status: accepted, taken on recommendation (owner to review)
date_added: 2026-12-08
---

# ADR-0031: How the hero's library is laid out, shown and checked

**Decision.** For block 4.1m, building `ADR-0018`:

- **Files.** `game/hero_library/` holds real Python:
  - `hero_body.py`: the hero's body and a small maze, never shown. The primitives are
    `is_open(way)`, `is_chalked(way)`, `back()`, `move(way)`, `chalk()`, `at_goal()` and
    `stuck()`. `stuck()` also stops a loop at the game's round limit (`ADR-0024`), which the
    shown program does not say.
  - `full.py`: the Full level, `class Hero(HeroBody)`, every condition and action defined
    from the primitives.
  - `child.py`: the Child level. Its `Hero` inherits from `Givens` in `child_givens.py`,
    which defines the lower methods (`count_ways_on()`, `count_open()`, `one_way_on()`) on
    top of the Full level. `child.py` lists them in a comment as given and never shows
    their insides, so it runs as it is shown.
- **Shown.** The Code view gets a second and third page beside the program: "Hero
  (simple)" shows `child.py`, "Hero (full)" shows `full.py`, each the file as it is, read
  at run time. The web export includes `hero_library/*.py`.
- **Checked.** A Godot test plays fixed cases (`game/tests/regression/hero_library/cases.json`:
  a maze, hand moves, a rule book, a number of Gos) in the core and stores, per case, the
  program text exactly as the Code view prints it and each effect: moves, bumps and chalk
  marks. A Python test executes that stored program text with each level's `Hero` on the
  same maze and asserts the same effects. Drift in either side fails. The Python test runs
  in CI's Python job and in `run_tests.sh` when Python 3 is installed.
- **Standards.** The shown files are teaching text: no type hints and short lines, so
  they read on screen at her level. They still run and are tested. `hero_body.py` and the
  test follow `~/.claude/CLAUDE.md` § Code.

**Why.** `ADR-0018` asked for real Python proven equal to the game, with levels that zoom
out. Running the program text the game prints, not a copy of its rules, proves the Code
view itself. Inheriting the Child level's lower methods is the block's own suggestion
(design-batch review, 2026-12-04), and it lets the Child file be shown whole. Whether she
reads either level is untested (core-rule 11).

**Alternatives weighed.**
- Child methods with `...` bodies in the shown file: shorter, but `...` would override the
  inherited method and the file would not run as shown.
- Comparing rule checks too, not only effects: closer to the game, but the library would
  have to log every check, which is noise in a file she reads.
- Embedding the files into a GDScript constant by a generator: no export filter, but a
  second copy to keep in step.

**Forecloses.** Nothing.

**Reversible?** Yes.

**Source.** Block 4.1m. Taken in backlog mode (`_meta/vector-protocol.md`).
