---
title: ADR-0007 Tests run on GUT
type: decision
status: accepted
date_added: 2026-12-02
---

# ADR-0007: Tests run on GUT

**Decision.** The test suite runs on GUT (Godot Unit Test) 9.7.1, the release built for
Godot 4.7. Its folder is committed as `game/addons/gut`, unchanged from the release
archive. `game/run_tests.sh` calls GUT's command-line runner over `game/tests/` and its
subfolders. The editor plugin is not enabled; the command line is enough.

**Why.** The global rule prefers an established library over a hand-written runner. GUT
is the most used Godot test framework (about 2,800 GitHub stars on 2026-12-02), MIT
licensed, plain GDScript with no compiled files, and its asserts (`assert_eq`,
`assert_true`) matched ours, so the 21 tests moved almost line for line.

**Alternative weighed.** gdUnit4 6.2.3, MIT, more active, with a scene runner and fluent
asserts (`assert_that(x).is_equal(y)`). Not needed yet; worth another look if scene tests
grow.

**What GUT does not do.** It reports orphan nodes but still passes. `run_tests.sh` keeps
its own check that fails the run when Godot reports leaks at exit.

**Upgrading.** Replace `game/addons/gut` with the GUT release whose table row matches the
pinned Godot version (GUT README, "Supported Godot Versions").

**Reversible?** Yes. The tests are small; moving them again is a few hours.

**Source.** Bootstrap block 1.4; the owner chose GUT on 2026-12-02.
