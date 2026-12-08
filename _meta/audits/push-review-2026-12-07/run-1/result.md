Six findings, ranked below. References apply to the reviewed snapshot through `4078e1a`; newer working-tree edits are excluded.

1. **P2 · Esc does not stop held Space** — [game_root.gd:526](</home/boris/claude_projects/Nili game/game/src/views/game_root.gd:526>).  
   Esc clears waiting Gos but leaves `_go_hold` active. Hold Space, press Esc, then advance 0.09 seconds: Gos return.  
   **Fix:** stop `_go_hold` before the empty-queue check; test Esc while Space remains held.

2. **P2 · The lock test hides forbidden edits** — [test_rules.gd:474](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:474>).  
   All starter rules are disabled, so `to_python()` hides their fields and order. Removing the edit guards still satisfies this assertion.  
   **Fix:** compare every rule’s condition, action, enabled state and position before and after each attempted edit.

3. **P2 · The next-maze test accepts replaying the same maze** — [test_game_root_scene.gd:294](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:294>).  
   The fixture fixes `level_data`, making Next reset that level. Replacing Enter’s handler with `_reset_run()` still passes.  
   **Fix:** test campaign mode and assert the next level’s identity.

4. **P2 · The arrow-key test bypasses keyboard handling** — [test_game_root_scene.gd:308](</home/boris/claude_projects/Nili game/game/tests/integration/test_game_root_scene.gd:308>).  
   Every selection uses `step_selection()` directly. Disconnecting `gui_input`, or removing `_on_list_input()`, leaves this test passing while arrows stop working.  
   **Fix:** send keyboard events through a focused list inside the scene tree.

5. **P3 · The reorder test accepts swapping rules** — [test_rules.gd:402](</home/boris/claude_projects/Nili game/game/tests/unit/test_rules.gd:402>).  
   Only the dragged rule’s destination is checked. Swapping `[A,B,C]` into `[C,B,A]` passes, although moving A requires `[B,C,A]`.  
   **Fix:** assert the complete order after moves in both directions.

6. **P3 · Visual checks omit the new editor controls** — [rule_panel.gd:412](</home/boris/claude_projects/Nili game/game/src/views/ui/rule_panel.gd:412>).  
   The screen map still describes condition/action menus; the visual procedure has no tray, tap or drag checks. This breaks the engineering standard’s repeatable visual-check requirement.  
   **Fix:** update the map and add explicit visual checks with a dated result.

No determinism or child-privacy violation found in the reviewed changes or 31 added audit files. Full-suite, GUI and deliberate-break runs remain **unverified** under the read-only constraint. No files changed.