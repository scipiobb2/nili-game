# Game screen map

What a play-check driver can touch on the game screen (`game/src/views/game_root.tscn`),
and what each control changes. Written from the code on 2026-12-04, before the first
driver (`~/.claude/CLAUDE.md` § Working a task, map a page before automating it). Update
it when a control is added or removed. Updated 2026-12-07 for blocks 4.1h, 4.1r, 4.1s, 4.1t
and 4.1u, and 2026-12-19 for the maze lab (blocks 4.8 to 4.10).

## Structure: controls and indicators, by state

| State | Controls | Indicators |
|---|---|---|
| **Play** (default) | Under the header: "Program: <name>" ("· changed" apart; "not saved") and "Switch" (a list of saved programs; greyed as "Switch (none saved)", and while a Go plays; a choice loads through the editor's undo, `ADR-0045`). Keys: arrows or WASD (move, held keys repeat), Space (Go; held, it adds Gos), Esc (drop waiting Gos, end a Repeat after this pass), 1-9 (switch rule N), - and + (speed), R (restart). Buttons: "Slower -", "+ Faster" (top of the right column), "Go (Space)", "Edit rules", view tabs "Pictures", "Symbols", "Words", "Code", one switch per rule, a pill that reads "1 on" (filled) or "1 off" (an outline), `ADR-0043`. A click on a card flips it. On the strip: the wheel or a drag scrolls, a "more" button pages, a tap on a cell opens its details card above the strip, a tap on the card or the same cell closes it | Maze with hero (yellow circle with a dark nose pointing the way it faces, block 4.25), goal (flag), chalk (X on tiles), the way back (dashed outline on the tile the hero came from, `ADR-0030`). Breadcrumbs: a small dot low on the left of every tile the hero has stood on since the last restart (block 4.23). "Speed Nx". Rule cards filling the right column (scroll when many), "off" on switched-off cards. Blocks (`ADR-0044`): a block that repeats, or every block when there are two or more, sits in a bracket under a head ("Repeat ×4", "Block 2: Repeat until stuck"), which counts its passes while it runs. Log strip under the maze (`ADR-0019`); when full, "◀ N more" and "N more ▶" buttons at its ends (`ADR-0027`). Controls hint under the strip |
| **Pass playing** (after Go, `ADR-0015`) | Moves are ignored until it ends; Space queues another Go. R still restarts | ">" pointer and heavy frame on the rule being read; badge "yes" (tick), "no" (cross) or "skipped" (dash) per card the pointer reaches, and "too late" (hollow tick, `ADR-0035`) on a card that said no but would say yes after a later move; "no" and "skipped" cards dim; in the Code view the line being read ends with `# <- now` and scrolls into view. A card in an "otherwise" chain carries an "otherwise" tag. "Go (Space) +N" and a large line "N more Gos waiting (Esc stops)" while N wait. With a loop card, "Repeat ×N   left: L" or "Repeat until stuck   round R" above the framed rules; a run stopped at the round limit leaves a note. When "pick a way" rolls (block 4.22), a coin (two ways: one arrow) or a spinner (three or more: a slice per way, the picked one with a heavy rim and the pointer) shows above the hero for that step. The strip adds cells badged with the rule's number. A pass that changes nothing drops the queue and shows a note under the header |
| **After a pass** | As Play | Badges stay; the pointer is gone. A key press or a rule edit clears the badges |
| **Code view** | As Play, without cards or checkboxes | The program as Python; each checked rule's `if` line ends `# yes` or `# no` |
| **Editor screen** ("Edit rules", `ADR-0043`, `ADR-0044`; over everything, no maze) | Top bar: "Done", the program's name as a button ("not saved", or its name with "· changed"; a tap opens a field to type it, Enter keeps it), "Save" ("Saved", greyed, when nothing has changed), the undo icon (also Ctrl+Z), "Programs", "Test" (opens the Test tab), "Pictures", "Symbols", "Words". Left: each block a frame with its head (tap: how it runs), its rules (tap the number: the rule's settings; tap the on/off pill; tap the When or Do half: its cards; drop a card on a rule; drag a rule onto another), its dashed "+ new rule" slot (tap: When cards; drop a card), then "+ new block". A tap on empty space lets go. Right, by selection: nothing, the tabs "Code" (the help line and the code) and "Test" (`ADR-0045`: the maze she came from on a play of its own, "Go", "Step" (one round, then "Paused after this round..."), "Stop", "Restart", "New maze", greyed on a hand-made or fixed-seed level; "Test run: <id>" and "Copy"; "Slower -", "Speed Nx", "+ Faster", the game's one speed, and the - and + keys; it sends no telemetry and keeps a local run log of its own in `runs/editor_test/`, started by its first Go or Step; this "New maze" makes a maze for the test only, unlike the maze lab's; while it plays, editing, undo, "Done", "Programs", "Test" and the tabs are greyed and Esc stops it), the tab last chosen; a half or the slot, its cards by section, a first tap on a card opens the explanation box with "Put it in", a second puts it in; a rule, on/off, "joined to the rule above" or "not joined", up, down, "Move to block", bin; a block, "Once", "Repeat N times", "Repeat until stuck", a 2 to 20 grid, up, down, bin; Programs, "Back", "Save as new" (a name field, "Save", "Cancel"), "Save", and per program "Load", "Rename", bin. Esc: name field, box, Programs, selection, one per press; never leaves | The one selection has a 4-pixel frame with a filled corner tab; a card being looked at has a dashed outline; a chosen way to run or count is filled and reads "(chosen)"; a switched-on rule with an empty half shows a dashed "?" and "not finished"; section headings with a sentence each; the owner's "new" badge on a card the first time its half is offered; notes under the top bar (a removed block, a load) |
| **Map editor** (hero on the goal) | Route lines (select a stretch by click and shift-click, or Down, Up and Shift with them; the list has the keys when it opens), "Cut", "Undo", "Give the map to the bear" | Route drawn on the maze, status line; rule panel and strip hidden |
| **Bear walking** | Speed buttons and keys | Bear on the maze; the strip shows its route and lights the current step |
| **Maze lab** (the owner's tool, any state; the hint does not name it) | Button "Maze lab ▲" (bottom-left above the strip; "▼" while open) opens the panel above it. Rows of buttons: Run (the run's short id and "Copy", block 4.29); Last run (the run before it, its id and "Copy"; "none yet" before a second run, block 4.29b); Maze "New maze" (a fresh seed; greyed when the level fixes its seed); Size "Smaller", "Bigger" (through the preset sizes), "Level's own"; Difficulty "Easier", "Harder" (10 a step), "Level's own"; Look "Blocks", "Lines", "Hedge", "Sketch"; Sight "Full map", "Lamp, remembered", "Lamp only"; Lamp size "1", "2", "3", "5"; View "Top", "Tilted", "Diamond", "3D peek". None takes keyboard focus. Shortcut keys for the same: I (panel), `[` `]` (difficulty; opens the panel), M (next look), V (next sight), L (next lamp size) | The chosen button in each row starts with "▶"; the seed reads "seed N" or "seed N, fixed", the size "21 x 12, level" or "35 x 20, lab", the difficulty "80, lab" or "20, level"; Smaller and Bigger grey out at the smallest and largest preset; every maze button greys out on a hand-made level; New maze, the size and difficulty buttons grey out on the win screen and in the map editor, Level's own also while the level's own is in use, the lamp sizes while the full map is on. Then the maze's six measures and a shortcuts line. The game opens on "▶ Lamp, remembered" (`ADR-0046`, `config/maze.tres` `start_sight`). With a lamp, unlit tiles are black and remembered ones dimmed. In the Diamond view a compass beside the button names where each arrow key goes on screen |
| **Win overlay** | "Play again (R)", "Next maze (Enter)"; neither takes focus, so Space does nothing | Stars, presses, the bear's cost line by line (moves, bumps, Cuts) against the best, and honey jars: this walk and the saved total (`ADR-0033`) |

## Duplicated labels (findings)

- "Go" appears twice in Play: the button "Go (Space)" and the hint "Space: Go". Same
  action; not a fault.
- The rule number appears on the checkbox and in the pointer column; both mean the same
  rule.

## Behaviour: what else changes when a control is touched

- **Arrow key:** the hero moves one tile or bonks; one strip cell with a key cap; a move puts the dashed way back on the tile it left, a bonk leaves it; badges
  and note cleared. On the goal: the map editor replaces the rule panel and the strip.
- **Space:** one pass runs in the core at once; the screen then plays it back one step per
  `rule_seconds_per_step` (`config/controls.tres`, 0.35 s) divided by the speed. During a
  playback it queues.
- **- or +:** changes the one speed for Go playback and the bear's walk.
- **1-9:** switches that rule; badges cleared; Python updated; telemetry `rules_changed`.
- **R:** hero to start, chalk wiped, strip cleared, badges cleared, a playback and its
  queue stop.
- **View tab:** cards and strip redraw in that view; Code hides the cards and shows the page buttons "Program", "Hero (simple)", "Hero (full)"; a page button swaps the program for that level of the hero's library (`ADR-0031`), and editing always shows the program.
- **Edit rules:** the editor screen opens over everything; "Done" closes it and the column shows the program as edited (block 4.21e)
  in place.
- **Log cell tap:** a card above the strip says what happened in words and code, and its cause: the rule's own card as it fired, a key cap, or nothing; the cell gets a middle frame; telemetry `log_cell_opened`. A new cell, R or the bear's walk closes the scroll-back; R and the bear also close the card.
- **Wheel, drag or "more" button on the strip:** older or newer cells come in; reaching the end follows the newest again, as does any new cell.
- **"New maze" in the Test tab:** a fresh seed for the test only, at the maze's size and difficulty; the maze, its attempt and its telemetry are untouched; no telemetry; the test's next Go or Step starts a new local log in `runs/editor_test/`.
- **"New maze" in the maze lab:** a fresh seed at the lab's size and difficulty: a new maze, the hero on the start, chalk, strip and badges cleared; telemetry `level_start` with the new seed, size and difficulty.
- **"Smaller" or "Bigger":** the same seed at the next preset size, fitted to the screen; otherwise as `[` or `]`. "Level's own" goes back.
- **A lab button does what its key does:** "Easier" and "Harder" are `[` and `]`, "Level's
  own" remakes the same seed at the level's difficulty, a Look, Sight or Lamp size button
  chooses that one directly.
- **`[` or `]`:** the difficulty moves by 10 and the same seed is made again at it: a new
  maze, the hero on the start, chalk, strip, badges and a playback cleared; telemetry
  `level_start` with `maze_difficulty`. "Next maze" forgets the change. On the win screen
  and in the map editor they do nothing, so the win screen waits for her choice.
- **M:** only the drawing changes; the maze, the hero and the run stay.
- **A View button:** the board turns and refits; the hero, chalk, route and fog turn with it; the keys still move along the grid. "3D peek" covers the board with the maze in 3D, its camera circling (drag to turn, the wheel to come closer), the hero ball following play; "Top" brings the board back.
- **V or L:** the lamp changes and lights again from the hero; what was seen stays seen,
  and after the exit the whole maze stays lit. R and "Play again" forget what the lamp
  showed.
- **Esc:** waiting Gos dropped, a held Space ended, a running Repeat ends after the pass
  playing now; a note says which.
