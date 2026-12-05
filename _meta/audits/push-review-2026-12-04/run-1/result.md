Seven findings. I recommend fixing edits during playback first; they can discard valid queued Gos.

1. **[P2] Editing during playback invalidates queue cancellation.** [game_root.gd:247](/home/boris/claude_projects/Nili%20game/game/src/views/game_root.gd:247) drops queued Gos based on the old program, although rule controls remain active.
   **Example:** On the demo level, move Up then Left to `(0,0)`. Enable only rule 1, press Go twice, then enable rule 2 during playback. The queued Go is dropped, although rule 2 would move down.
   **Fix:** Lock rule edits during playback. Deferring edits until the pass ends would also preserve their intent.

2. **[P2] Code view loses the execution pointer and automatic scrolling.** [rule_panel.gd:231](/home/boris/claude_projects/Nili%20game/game/src/views/ui/rule_panel.gd:231) removes every row, while pointer drawing and scrolling require those rows.
   **Example:** With 20 enabled rules, later checks update text below the visible area without bringing the current rule into view.
   **Fix:** Render identifiable code rows and scroll the current row into view.

3. **[P2] Resizing leaves the route drawn at its old scale.** [world_view.gd:117](/home/boris/claude_projects/Nili%20game/game/src/views/world/world_view.gd:117) caches pixel coordinates, but resizing changes `tile_size` without rebuilding them.
   **Example:** After tiles shrink from 32 to 16 pixels, tile `(1,1)` moves to `(24,24)`; its route point remains `(48,48)`.
   **Fix:** Keep route tiles and calculate their pixel positions using the current tile size.

4. **[P2] The bear’s highlight trails its current action.** [game_root.gd:357](/home/boris/claude_projects/Nili%20game/game/src/views/game_root.gd:357) highlights an action when `BearView.acted` fires, which happens after that action finishes.
   **Example:** The first move has no highlight; during the second move, the first cell is highlighted.
   **Fix:** Signal and highlight each action before its animation starts.

5. **[P2] Flipped cards show different Python from Code view.** [rule_card.gd:279](/home/boris/claude_projects/Nili%20game/game/src/views/ui/rule_card.gd:279) omits `hero.` from both calls.
   **Example:** Rule 2’s back shows `if only_one_way_on():` and `take_that_way()`; Code view calls methods on `hero`.
   **Fix:** Derive both representations from `Rule.to_python()`.

6. **[P2] The route-cleaning integration test never runs the cleaned route.** [test_game_root_scene.gd:71](/home/boris/claude_projects/Nili%20game/game/tests/integration/test_game_root_scene.gd:71) checks stored routes, then frees the scene before handoff.
   **Example:** Changing `_give_map_to_bear()` to animate `_walked_route` would leave this test passing, while restoring the removed bump.
   **Fix:** Complete handoff and assert the bear’s emitted action count and resulting score.

7. **[P3] Route path results expose mutable internal positions.** [route.gd:105](/home/boris/claude_projects/Nili%20game/game/src/entities/route.gd:105) returns each action’s original `GridPos`, contrary to the engineering standard’s copy requirement.
   **Example:** `route.get_path_tiles()[1].x = 99` changes the stored route and the bear’s destination.
   **Fix:** Return new `GridPos` values for every path tile.

The core-boundary check passed. Formatting passed: 47 files unchanged. Full-suite, visual and deliberate-break checks remain **unverified** because they write files.

No core nondeterminism was found. A targeted privacy scan of 75 changed tracked audit files found no prohibited player data. No files were changed.