**All three fixes hold. One low-severity test gap remains.** I found no new gameplay bug.

1. **Low — The sight test loses its original visibility check.** `game/tests/integration/test_game_root_scene.gd:371–375` switches sights before checking darkness, clearing the lamp’s current light. If the first step incorrectly lights `(3, 4)` without remembering it, the revised test still passes.
   **Fix:** Check `is_hidden(found_late)` immediately before switching sights and again afterward.

**Verified:** Both snapshots match `e895ce1`. All seven Python tests passed. The revised test caught temporary map corruption in both libraries.

**Unverified:** Godot execution requires writes. I checked both integration tests by reading the code.

No files changed.