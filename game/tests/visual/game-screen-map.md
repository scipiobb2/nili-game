# Game screen map

What a play-check driver can touch on the game screen (`game/src/views/game_root.tscn`),
and what each control changes. Written from the code on 2026-12-04, before the first
driver (`~/.claude/CLAUDE.md` § Working a task, map a page before automating it). Update
it when a control is added or removed.

## Structure: controls and indicators, by state

| State | Controls | Indicators |
|---|---|---|
| **Play** (default) | Keys: arrows or WASD (move, held keys repeat), Space (Go), 1-9 (switch rule N), R (restart). Buttons: "Go (Space)", "Edit rules", view tabs "Pictures", "Symbols", "Words", "Code", one checkbox per rule (labelled 1, 2, 3...). A click on a card flips it | Maze with hero (yellow circle), goal (flag), chalk (X on tiles). Action log (top right). Rule cards (bottom right), "off" on switched-off cards. Controls hint under the maze |
| **Pass playing** (after Go, `ADR-0015`) | None: moves and Go are ignored until it ends. R still restarts | ">" pointer and heavy frame on the rule being read; badge "yes" (tick) or "no" (cross) per checked card; "no" cards dim. Log adds `rule N: move_x()` or `rule N: chalk_here() at x, y` |
| **After a pass** | As Play | Badges stay; the pointer is gone. A key press or a rule edit clears the badges |
| **Code view** | As Play, without cards or checkboxes | The program as Python; each checked rule's `if` line ends `# yes` or `# no` |
| **Edit mode** ("Edit rules") | Per rule: checkbox "N. if", condition menu, action menu, Up, Down, Delete. "+ Add rule", "Done". The action log is hidden | Python text under the rules |
| **Map editor** (hero on the goal) | Route lines (select a stretch), "Cut", "Undo", "Give the map to the bear" | Route drawn on the maze, status line |
| **Bear walking** | "Slower -", "+ Faster", keys - and + | Bear on the maze, log `bear: move_x()`, "Bear Nx" |
| **Win overlay** | "Play again", "Next maze" | Stars, presses, bear's walk |

## Duplicated labels (findings)

- "Go" appears twice in Play: the button "Go (Space)" and the hint "Space: Go". Same
  action; not a fault.
- The rule number appears on the checkbox and in the pointer column; both mean the same
  rule.

## Behaviour: what else changes when a control is touched

- **Arrow key:** the hero moves one tile or bonks; one log line; badges cleared. On the
  goal: the map editor replaces the rule panel and the log.
- **Space:** one pass runs in the core at once; the screen then plays it back one step per
  `rule_seconds_per_step` (`config/controls.tres`, 0.35 s).
- **1-9:** switches that rule; badges cleared; Python updated; telemetry `rules_changed`.
- **R:** hero to start, chalk wiped, log cleared, badges cleared, a playback stops.
- **View tab:** cards redraw in that view; Code hides the cards.
- **Edit rules:** the panel grows to the whole right column; the log hides.
