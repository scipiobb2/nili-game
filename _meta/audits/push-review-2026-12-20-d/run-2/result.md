**Hold the push.** Commit `d730846` fixes the original Esc failure, but one safeguard and five test gaps remain. I found no new gameplay bug.

1. **Medium — Refused lamp changes still reach the board.** `game/src/views/game_root.gd:1150–1165` applies the new sight before checking acceptance. Force a reach change from 2 to 5 during a running repeat. The core refuses it, but the board keeps 5. Apply the sight only after acceptance and restore the lab selection on refusal.

2. **Medium — Python checks only the final map.** `game/tests/regression/test_hero_library.py:94–98` missed a planted fault that stored wall `(0, 1)` as floor after a reach change, then restored it on the next move. All seven tests passed. Compare retained knowledge after each map-changing event.

3. **Medium — The chalk detour has two equally short routes.** `game/tests/regression/hero_library/cases.json:371–378` passed with a planted fault that refuses longer detours. Both routes take four steps. Add a `#.#.#` row below the start row, making the lower route six steps. I verified this catches the fault.

4. **Medium — Generated maze and restart headers remain partly unchecked.** `game/tests/integration/test_editor_screen.gd:696–732` still derives expected fields from production code. Removing `maze_version`, or dropping `reach` only on Restart, escapes these assertions. Check independently specified keys and reach 5 for all three runs.

5. **Low — The playback test checks memory alone.** `game/tests/integration/test_game_root_scene.gd:342–352` reads `_seen`. Calling `reveal_all()` early would expose `(3, 4)` without changing `_seen`. Assert `is_hidden()` during playback and after discovery too.

6. **Low — Negative reach can still corrupt state unnoticed.** `game/tests/regression/test_hero_library.py:135–138` passed when I planted an assignment of `-1` before raising `ValueError`. Assert that reach remains 1 and the map and effects remain unchanged.

**Verified:** Both supplied snapshots read. The patch matches the commit. All seven Python tests passed. The shell check rejected crashes and script errors. Findings 2, 3 and 6 above were reproduced in memory.

**Unverified:** Godot execution and visual checks require writes. I reviewed their code only. Governance finding 6 from the original review was excluded as requested.

No files changed.