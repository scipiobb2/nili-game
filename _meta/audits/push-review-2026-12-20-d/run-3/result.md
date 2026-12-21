**Hold the push.** Commit `05701d5` introduces one gameplay bug and leaves two test gaps.

1. **Medium — Changing sight reveals future tiles.** `game/src/views/game_root.gd:1167–1169` copies the core’s completed map during playback. In the two-step demo, select “Lamp, remembered” after the first step. Tile `(3, 4)` appears before the second step. Restore the early return after applying an unchanged-radius sight.

2. **Medium — Temporary map corruption still passes.** `game/tests/regression/test_hero_library.py:117` trusts snapshots taken inside the library. I changed wall `(0, 1)` to floor after the last reach snapshot and restored it on the next move. All seven tests passed. Capture `hero.knows()` independently after each map-changing call returns.

3. **Low — The lamp rollback test misses the visible selection.** `game/tests/integration/test_game_root_scene.gd:269–274` changes the internal index without refreshing the buttons. Removing `_refresh()` from `maze_lab.gd:289` still passes, although the rejected size could remain marked. Refresh the simulated selection first, then assert that only size 2 is marked after refusal.

**Verified:** Both snapshots match the commit. All seven Python tests passed. Planted faults confirmed the longer-detour and negative-reach checks work.

**Unverified:** Godot execution and visual checks require writes. I reviewed their code only.

No files changed.