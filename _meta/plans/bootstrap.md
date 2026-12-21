---
title: Bootstrap plan, from scaffold to the first playtest
type: plan
status: active
date_added: 2026-12-02
---

# Bootstrap plan

## You are here

| | |
|---|---|
| Phase | 0–3 done (3.4 parked, `ADR-0009`). Phase 4: experiments E1–E3 and rule cards built on 2026-12-03; execution model designed 2026-12-04 (`ADR-0013` to `ADR-0018`); 4.1k and 4.1l built 2026-12-04; outer-loop `/design` closed 2026-12-07 (`ADR-0021`, `ADR-0022`, review dispositioned); 4.1r, 4.1s, 4.1t, 4.1h and 4.1u built 2026-12-07; pushed up to `26a9ed9` 2026-12-08; 4.1v and 4.1w built 2026-12-07; Phase 6 done 2026-12-08; 4.1m, 4.1n, 4.1o, 4.1p, 4.1q, 4.6 and 4.7 built 2026-12-08; pushed up to `1b208d7` 2026-12-09; 4.8, 4.9 and 4.10 (the maze's difficulty, looks and lamp), 4.13 and 4.14 (the maze lab's buttons, new maze and sizes) built 2026-12-19; 4.15 (a look-back "missed" mark) put on the backlog; 4.18 and 4.19 (view angles, 3D peek) built and 4.16 (the capabilities catalogue) done 2026-12-19; the owner chose the capabilities roadmap (`ADR-0040`); 4.21 to 4.25 (the editor at scale and four capabilities) built 2026-12-19 (`ADR-0041`, `ADR-0042`). The owner played the editor and asked for its own screen with repeat blocks (`ADR-0043`). 4.21d (the editor screen's design) and 4.21e (its build) done 2026-12-19 (`ADR-0044`). 4.21f (the Test tab) and 4.21g (one layout, the program on the panel) done 2026-12-20 (`ADR-0045`), with the owner's additions (top-bar name and Save, speed, Step, Stop, the test run's log); pushed 2026-12-20 after three Codex push reviews. On 2026-12-20 the owner checked the editor screen ("it seems okay") and made the remembered lamp the normal mode (`ADR-0046`), which unblocks 4.20 and 4.26. Same day: 4.31 (the lamp as the default) and 4.29b (the previous run's id) built, the editor play check's new steps run, and 4.20 designed (`ADR-0047` to `ADR-0049`). Then 4.32 (the hero's map in the core) built. Then 4.33 ("the exit is known", "head for the exit") built. Pushed 2026-12-20 up to `0e321c6`. Then 4.36 (the easy goal at a dead end) built. Next: 4.26 (looking ahead, reading the map; the first card with a value). Still waiting: the owner's play of 4.1u to 4.1w, the "too late" mark and the maze lab (4.12) |
| Working mode | Plan-wide `auto-start` since 2026-12-02 and backlog mode since 2026-12-08, both the owner's; what each allows and where each still stops is `vector-protocol.md`, Two shortcuts. Decisions taken on recommendation are listed below |
| Where to work | `~/claude_projects/Nili game/`. Open sessions here and run `/start` |
| Old folder | `~/PycharmProjects/nili-game` is the pre-scaffold clone. Not used any more; the owner may delete it once this folder is confirmed |
| Pushed | The repo stays public (`ADR-0005`), so each push needs the owner's yes (core-rule 7) |
| Godot | 4.7.2 installed (4.5.1 kept in `~/.local/opt/godot/`); suite: `./game/run_tests.sh` |

## The problem

The game had one month of work behind it: manual movement on one fixed level, CI and a
live web build, under a sprint pipeline that produced three lines of docs per line of
code. The teaching mechanics, levels, telemetry and playtests have not started, and the
old documents still mix live and dead decisions.

## The target

A build the player plays on her own: Manual and Recorder modes, five levels designed
for what each teaches, bonk and win effects, an event log feeding replay and telemetry,
and a recorded first playtest.

## Phases and blocks

### Phase 0 — Scaffold (done 2026-12-02)

- [x] 0.1 Founding review and the owner's answers (`_meta/audits/2026-12-02-founding-review.md`)
- [x] 0.2 Godot 4.5.1 installed; old suite green
- [x] 0.3 Fresh clone, old meta to `_meta/archive/`, Drive sources to `Raw/`
- [x] 0.4 Router, `_meta/`, decisions ADR-0001 to ADR-0004, six verbs, dual links
- [x] 0.5 Codex scope review of the governance layer: 13 findings, all applied (`_meta/audits/scaffold-review-2026-12-02/review.md`)
- [x] 0.6 Local commit; registered in `~/claude_projects/PROJECTS.md`

### Phase 1 — Foundation

- [x] 1.1 (done 2026-12-02, `ADR-0005`: stays public, itch.io later) **Decide repo visibility and test-build hosting.** Facts checked 2026-12-02:
  GitHub Free publishes Pages only from public repos; the Team plan ($4 a month) allows
  private ones, and the site stays public either way. itch.io hosts web games free, with
  draft, restricted and password-protected pages. Then push.
- [x] 1.2 `/ingest` the old documents, in the order in `_meta/ingestion-queue.md`.
  Vision and telemetry schema first, since Phase 3 and 4 depend on them. Done 2026-12-02:
  every queued source logged in `_meta/ingestion-log.md`; new `design/` files for vision,
  requirements, telemetry and research notes; ADR-0008; the release standard. Only
  `game/src/README.md` remains, replaced in block 2.2.
- [x] 1.3 Decide the Godot upgrade while the code is small. Done 2026-12-02: upgraded
  4.5.1 to 4.7.2 (owner's choice); suite green with no code changes. CI runs on the next push.
- [x] 1.4 Decide the test framework (GUT or gdUnit4) and a formatter; replace the
  hand-written runner if chosen. Test half done 2026-12-02: GUT 9.7.1 (`ADR-0007`), old
  runner removed, the leak check fixed for Godot 4.7's wording. Formatter done 2026-12-03:
  gdtoolkit 4.5.0's `gdformat`, owner-approved; all our code formatted, CI checks it.
- [x] 1.5 Remove the committed git-plugin binaries from `game/addons/`; fix the leak
  warning at test exit. Done 2026-12-02: plugin, its settings and the two CI workarounds
  removed; the input-adapter tests now free their nodes, and `run_tests.sh` fails on any
  leak at exit. The web export change is unchecked until the next deploy.

### Phase 2 — Reshape the code

Baseline on 2026-12-02: about 550 lines in `game/src/domain/`, `app/` and `adapters/`,
with a use-case class and a DTO (a plain copy of state passed between layers).

- [x] 2.1 Pin current behaviour with characterization tests on a fixed level. Done
  2026-12-02: `tests/regression/test_manual_play_golden.gd` plays 14 steps on a fixed 4x3
  level through the entry scene and compares core position, view position, win screen and
  log text with `golden/manual_play.txt`.
- [x] 2.2 Move to the game-named packages in `_meta/architecture.md`, one package per
  commit, suite green each time. Drop the use-case and DTO layer, and replace
  `game/src/README.md`. Done 2026-12-02: `entities/`, `logic/` (`ManualPlay` replaces the use
  case and DTO), `data/`, `views/`, four commits, golden test green at each. `config/` and
  `utils/` wait until something needs them.
- [x] 2.3 Name the example module in `_meta/engineering-standard.md`. Done 2026-12-02:
  `game/src/logic/manual_play.gd`.
- [x] 2.4 A CI check that core packages never use `Node`, `SceneTree`, `Input` or a clock
  (`_meta/architecture.md`), seen failing on a planted use. From the old sprint plans. Done
  2026-12-02: `tools/check_core_boundary.sh`, run first by `run_tests.sh`, so CI runs it;
  each of its six patterns seen failing.

### Phase 3 — The event log

- [x] 3.1 Core produces one event stream per run (`ADR-0003`). Done 2026-12-02: `RunEvent`
  (`run_started`, `move`, `goal_reached`), recorded by `ManualPlay`; a restart opens a new run.
- [x] 3.2 Local sink: save each run's events to a file. Done 2026-12-02: `TelemetrySink` maps
  core events to `design/telemetry.md`, one JSON line each in
  `user://telemetry/session-<id>.jsonl`; checked against a real run.
- [x] 3.3 Golden regression test on a stored run. Done 2026-12-02:
  `golden/manual_play_events.jsonl`, the event stream of the 14-step golden script.
- [ ] 3.4 Web sink, after 1.1 settles hosting. Parked 2026-12-03 (`ADR-0009`): telemetry stays
  on the device until after the first playtest.

### Phase 4 — Recorder, levels, juice

- [ ] 4.1 `/design` the first five levels: what each teaches, and how she meets it. Reopened
  2026-12-03 by the owner's concept brainstorm (`design/concept.md`): the loop comes first,
  then the levels. A first five-level sketch (manual, recorder, fix-it) was set aside.
- [x] 4.1a Build experiment E1, the hand-over (`design/concept.md`): a hard visible maze solved
  by hand, the bear replays the route, two scores (key presses, bear's steps). Done
  2026-12-03: three generated mazes (best routes 48 and 152 steps, then larger), the bear
  walks the route while the log replays its commands, then presses, steps and 1-3 stars.
  Play it from the dock shortcut.
- [ ] 4.1b `/playtest` E1 with her: is the hard manual maze fun, and does she link the log
  to the bear's walk? Postponed 2026-12-03: the owner played and approved E1, and wants the
  game more mature before she plays.
- [x] 4.1c Build experiment E2, the corridor reflex (`design/concept.md`): a reflex she can
  switch on that keeps the hero walking down corridors and round single corners; automatic
  moves cost no key press. Done 2026-12-03, with random mazes (a new seed per maze).
- [x] 4.1d E3 A: chalk and the dead-end rule (`design/concept.md`). Done 2026-12-03: a rules
  engine (`Rule`, `RuleBook`, `RuleRunner`) runs "if condition: action" rules top to bottom;
  three starter rules (leads nowhere: chalk it; one way on: take it; dead end: turn back)
  seal dead branches with chalk; switches 1-3 and C.
- [x] 4.1e E3 B: cut detours from the route before the bear walks. Done 2026-12-03: at the
  exit a map editor lists the route; a stretch can be cut only if the hero ends it where it
  started (a detour, a bump); undo; the bear walks the cleaned route; presses stay real.
- [x] 4.1f E3 C: the rule builder (choose condition, action and order). Done 2026-12-03:
  "Edit rules" opens a builder in the right column: condition and action menus per rule,
  Up, Down, Delete, Add; Simulated Python updates live; telemetry records `rules_changed`.
- [x] 4.1g Rule cards (`ADR-0012`). Done 2026-12-03: `RuleCard` draws each rule with a
  WHEN half (3x3 situation picture plus symbol) and an arrow-shaped DO half; Pictures,
  Symbols, Words and Code views; click flips a card to words and Python.
- [x] 4.1k The execution model (`ADR-0013`, `ADR-0014`, `ADR-0015`, `ADR-0017`). Done
  2026-12-04: Go runs the switched-on rules once as plain `if`s; key presses run none; the
  core records `rule_checked` events and names the rule on each move and chalk mark;
  `Happening` builds the cause-and-effect log and `Route` reads moves from it; Go plays
  back step by step (pointer, yes/no badges, `rule 2: move_down()` in the log); the Code
  view reads `if hero.only_one_way_on():`; the C key is gone. ADR-0014's hand trace held;
  the starter rules stay as they are, since finding the sealing order is the puzzle.
- [x] 4.1l The Column layout (`ADR-0016`, `ADR-0019`). Done 2026-12-04: the program fills
  the right column under one speed row (Go playback and the bear); rules scroll and the
  pointer's rule stays in view; the old action log is replaced by `LogStrip` under the maze
  (icons, words or code by the view switch, key cap or rule-number badges, the bear's
  step lit). Go presses during a playback queue and show on the Go button ("Go (Space)
  +3"); a pass that changes nothing drops the queue with a note (the owner's request).
  Play check: `game/tests/visual/play-check-rules.md`.
- [x] 4.1m The hero's library (`ADR-0018`): a `Hero` class in real Python at two levels,
  Child and Full, each one `.py` file shown in the Code view, and a CI test that runs every
  level against a mock maze and compares runs with the game. Settle first how the Child
  file runs although it shows lower methods without bodies (design-batch review,
  2026-12-04): most likely the Child class inherits them from a base class the Child view
  does not show.
  Done 2026-12-08 (`ADR-0031`): `game/hero_library/` holds `child.py` and `full.py`, shown
  as they are on two new Code-view pages; the Child level inherits its given methods. A
  Godot test stores the game's runs with the exact program text; a Python test runs that
  text with both levels and must match (CI and `run_tests.sh`). Every check seen to fail.
- [x] 4.1h Picture cards in edit mode: build rules by choosing cards, not words. After 4.1l.
  Done 2026-12-07 (`ADR-0023`): edit mode keeps the picture cards; a tray holds the "when"
  and "do" pieces; drag a piece onto a rule, or tap it and then the rule (the other
  pieces fade while one is chosen); drag a rule onto another to move it; Up, Down and
  Delete stay. The word menus are gone.
- [x] 4.1i The action log as a strip of icons. Folded into 4.1l and done there, 2026-12-04.
- [x] 4.1n The Workshop and Mini layouts (`ADR-0016`), when programs outgrow the column.
  Also the Code view's pointer (push review, 2026-12-04): mark the line being read, and
  scroll a long program to it, as the card views do (`ADR-0015`).
  Seen 2026-12-08 (editor play check): a two-line note under the header pushes the third
  rule below the scrolling list's edge; the column is already full with the edit tray.
  Done 2026-12-08 (`ADR-0032`): the Code view marks the line being read with `# <- now` and
  scrolls to it; a first Workshop layout widens the program to half the window and puts
  the edit tray beside the rules, which fixes the finding above. Mini moved to block 4.5.
- [x] 4.1o `/design` scoring and rewards: paying to edit the route, earning from the bear's
  walk, losing for bumps and extra steps (`design/concept.md`, the owner's play of
  2026-12-04, point 5).
  Done 2026-12-08 (`ADR-0033`, design-batch review dispositioned): each Cut costs 1; stars
  stay the grade, so only a clean walk earns 3; each scored walk adds its stars as honey
  jars to a total saved on the device; the win screen shows the cost line by line and the
  jars; telemetry `bear_scored`. Built and tested the same day.
- [x] 4.1p The log strip, browsable (the owner's notes, 2026-12-04, asked again 2026-12-08;
  shape decided by `ADR-0027`):
  the "+N" cell opens the earlier cells, and tapping a cell shows its details: what it
  was in words and code, and the rule that caused it, with that rule's condition and
  action as they were when it fired. More details will join as causes and effects grow
  (`ADR-0017`).
  Done 2026-12-08: the strip scrolls by wheel, drag and "more" buttons and follows the
  newest unless scrolled back; a tap opens `LogDetailCard` with the rule card as it
  fired; telemetry `log_cell_opened`. 16 new tests, each seen to fail on a planted break;
  play check `records/2026-12-08-rules.md`.
- [x] 4.1q `/design` how a rule knows which way is "on" (the owner, 2026-12-07; backlog):
  mid-corridor, "one way on: take it" goes the way the last move went. As built, every
  move sets the hero's facing (`ADR-0010`), a bump into a wall included, and "the way
  back" is the opposite of facing (`game/src/logic/rule_runner.gd`, `ways_on`). So after
  Left the rule walks on left; after a bump Up in a left-right corridor both sides count
  and the rule says "no"; at the start, with no facing yet, every side counts. The hero is
  drawn as a plain circle, so facing is invisible. Open: is facing the right input, should
  a bump turn the hero, and how she sees which way the hero faces.
  Done 2026-12-08 (`ADR-0030`, design-batch review dispositioned): the rules read the tile
  the hero came from, not facing; a bump changes nothing for them; the board outlines that
  tile dashed, as the cards do. Facing stays for later. Tests and play-check shot 07a.
- [x] 4.1r Bug: the win screen vanishes and the same maze starts again (the owner,
  2026-12-07; backlog). Cause, checked in the real window the same day: the overlay gives
  "Play again" keyboard focus (`win_overlay.gd`, `show_overlay`), so the next Space, her
  Go key, presses it; the run resets on the same maze and "Next maze" is gone with the
  overlay. R does the same on purpose. Fix the flow, not only the key: what ends a win
  screen, and how she always reaches the next maze.
  Done 2026-12-07: the win screen stays until she chooses; its buttons never take focus,
  so Space does nothing there; R plays again, Enter goes to the next maze, and the
  buttons name their keys.
- [x] 4.1s Bug: the map editor's keys do not select lines (the owner, 2026-12-07;
  backlog). Checked in the real window the same day: in the list (`map_editor_panel.gd`,
  an `ItemList` in multi-select mode) Up and Down move only the outline, Enter does
  nothing, and Space selects the outlined line, a key nobody would guess. A detour needs a
  first and a last line, which today only click and shift-click give. The owner's
  expectation, 2026-12-07: Down steps the selection to the next move and Up back to the
  one before, to go through the moves; cutting stays a separate action. Open: how she
  marks a stretch from the keyboard (Shift with the arrows is the common way).
  Done 2026-12-07: the list takes the keys when it opens; Down and Up step the selection,
  Shift with them stretches it, and clicks keep working.
- [x] 4.1t The Go queue's handling (`ADR-0021`, the owner's notes of 2026-12-04): a
  larger counter beside Go; Esc drops the waiting Gos and lets the current pass finish;
  holding Space adds Gos at the arrow keys' repeat pace.
  Done 2026-12-07: "3 more Gos waiting (Esc stops)" in large type under the header; Esc
  drops them with a note; held Space and held arrows share one timer (`HoldRepeat`); the
  key hint names Esc.
- [x] 4.1u The "Repeat ×N" card (`ADR-0021`, `design/curriculum.md`): wraps the whole rule
  list, N set before Go, the count shown going down; the loop runs in the core and its
  passes are events. After 4.1h, so it is built as a picture card.
  Done 2026-12-07 as an owner prototype: "+ Repeat" in edit mode frames the rules with
  "Repeat ×N" (−, +, Remove; N from 2 to 20); one Go plays every pass, the line counts
  down ("left: 2"), as does a comment on the Code view's `for` line; the core runs pass by pass with a `pass_started` event; Esc ends the
  loop after the current pass; the Code view shows `for _ in range(N):`. Not yet a card
  she earns, and it has no picture of its own yet.
- [x] 4.1v The "repeat until nothing changes" card (`while`, `ADR-0022`): the queue's drop
  rule as code she chose. After 4.1u. Needs a step limit enforced in the core first
  (`design/vision.md`: a step limit stops endless loops; `design/requirements.md`, R7):
  settle what it counts, how the stop shows, and its Python form. Two rules that move
  the hero left and right each pass would otherwise run forever (design-batch review,
  2026-12-07).
  Done 2026-12-07 as an owner prototype (`ADR-0024`): "+ Until stuck" frames the rules
  with "Repeat until stuck", read `while not hero.stuck():`; a round that moves nothing
  and chalks nothing ends it; the line counts rounds; a hidden limit of 30 rounds
  (`config/program.tres`) stops an endless loop with a note and a `loop_limit_reached`
  event; Esc and the goal end it too.
- [x] 4.1w The "otherwise" card (`elif`, first match wins, `ADR-0022`): only one rule acts
  per chain (`ADR-0025`; "per pass" was the first wording, superseded by per-rule chains). After 4.1v. "End turn" waits for the first function (a later phase).
  Done 2026-12-07 as an owner prototype (`ADR-0025`): an "otherwise" switch on every rule
  but the first (edit mode); a chained rule reads `elif` and carries an "otherwise" tag;
  once a rule in a chain holds, the rest show a dash and "skipped", recorded as
  `rule_skipped`. The visual check passed on 2026-12-08 (`game/tests/visual/records/2026-12-07-editor.md`).
- [ ] 4.1x `/design` the teaching ladder (`ADR-0022`): where she meets each structure and
  what problem makes it wanted, after the owner has played 4.1u to 4.1w. "End turn" joins
  when functions are built (`ADR-0022`).
- [x] 4.1y A Go always shows that it ran (the owner's play, 2026-12-08). Today a Go that
  changes nothing shows only a small "no" badge, and with no rule on it shows nothing at
  all, so pressing Space seems to do nothing. Proposed: every Go adds a "Go" cell to the
  log strip, a pass that changes nothing marks it "nothing happened", and a Go with no
  rule on leaves a note naming the way to switch one on.
  Done 2026-12-08 as proposed (`ADR-0026`, the owner's "those recommended").
- [ ] 4.1z Pictures for the loop and "otherwise" cards. The Repeat ×N, Repeat until stuck
  and "otherwise" controls were built as plain text and buttons to try the mechanics
  first (`ADR-0022`); they get a look of their own in the visual language
  (`design/visual-language.md`, the method) after the teaching ladder (4.1x). Corrected
  2026-12-19 (design-batch review): block 4.21a draws their prototype pictures; this block
  revises them after play.
- [ ] 4.1j The five-minute icon test with the player (`design/visual-language.md`, The
  method): show each picture and symbol alone, ask what it means.
- [ ] 4.2 Recorder: queue moves, press Go, watch them run with the current step highlighted.
  Parked 2026-12-08 by the owner (`ADR-0029`).
- [ ] 4.3 Levels as data, with a simple level select. Levels were already `Resource` files;
  4.8 added their difficulty (2026-12-19). The level select is still open.
- [ ] 4.4 Bonk, win and step effects; first sounds. The world is drawn with rectangles
  (`WorldView._draw`); tile art and a `TileMapLayer` replace them here or when levels get
  art.
- [ ] 4.5 The Mini layout (`ADR-0016`, `ADR-0032`): the program as a slim strip so the maze
  is full size, with a compact speed row and a summary of the cards. After the teaching
  ladder (4.1x), which says how long programs get. Also then: whether the Code view needs
  a monospace font (its proportional font broke an aligned comment in `child.py`).
- [x] 4.6 Edit-mode fixes (the owner's play, 2026-12-08): the tray scrolled away with the
  rules, so a piece could not be dragged onto a rule further down; and the Code tab in edit
  mode showed no code. Done 2026-12-08: in Column the tray is pinned above the scrolling
  rules; in the Code view each edit card shows its code side. Two scene tests, each seen to
  fail on a planted break; play-check shot 06d.
- [x] 4.7 Chalk feels broken (the owner's play, 2026-12-08): with the three starter rules on,
  the hero walked into a dead end and turned back, and no chalk appeared. Cause, from the
  log strip: in one Go rule 1 (leads nowhere: chalk it) is checked before rule 2 walks into
  the dead end, and rule 3 turns back in the same Go, so rule 1 never sees the dead end.
  As designed (`ADR-0014`; finding an order that chalks is the curriculum's first puzzle),
  but an adult took it for a bug. The owner also cannot chalk by hand. Waits on the owner:
  hand chalk, a different starter order, or both.
  The owner, 2026-12-08: no hand chalk (`ADR-0034`). The real problem is a rule checked
  before the moment it was meant for. Ideas weighed (the owner's, thinking aloud):
  - Reorder automatically, moves before other actions: hides that order matters, and some
    actions belong before a move (a later "look ahead"). Not as a default.
  - Order hints per action ("chalk works after a move"), turning to a warning when the
    order is wrong: helpful, but each action needs its own rule of thumb, and it hands
    her the answer.
  - Recommended: a "missed" mark. During a Go's playback, when the hero stands where a
    rule already checked this Go would now say yes, that rule shows a hollow tick and
    "yes now, too late". It says what happened, never how to fix it, and works for every
    condition. Deterministic: the core records it as an event.
  Open: build the "missed" mark now as an owner prototype, or leave it to the teaching
  ladder (4.1x), which decides when hints fade.
  Done 2026-12-08 as an owner prototype, the owner's yes (`ADR-0035`): a rule that said no
  and would say yes after a later move in the same Go shows a hollow tick and "too late";
  the Code view says `# no, then yes: too late`. Three tests, each seen to fail on a planted
  break; play-check shot 05. When it fades is for 4.1x.
- [x] 4.8 A difficulty dial for generated mazes (the owner, 2026-12-19: even the big maze
  was "super clear"; research in `design/maze-research.md`). Done 2026-12-19
  (`ADR-0036`): a level's `difficulty` 0 to 100 sets a growing-tree generator, the goal at
  the farthest tile from 30, a decoy near the exit preferred from 60, and keeps the best of
  12 measured candidates. E1 mazes at 20, 50 and 80; old seeds keep their mazes (golden
  test). The maze lab's `[` `]` and `I` readout. 15 unit and golden tests, each new check
  seen to fail on a planted break.
- [x] 4.9 Maze looks as style files (`ADR-0037`). Done 2026-12-19: `MazeStyle` files and two
  painters; Blocks, Lines, Hedge and Sketch, switched by the lab's `M`. Each look reads
  in greyscale (`play-check-maze.md`, shots m05 to m07).
- [x] 4.10 A lamp that limits what the player sees, as an owner prototype (`ADR-0038`). Done
  2026-12-19: the lab's `V` (full map, lamp remembered, lamp only) and `L` (lamp size);
  the full map stays the default. Shots m08 to m10.
- [ ] 4.11 Loops in mazes (braiding): knock out a share of dead ends. Set aside by the owner,
  2026-12-19, until the teaching ladder (4.1x) says where loops come in, since they change
  how the hero's rules behave (`ADR-0036`).
- [x] 4.13 The maze lab as a panel of buttons (the owner, 2026-12-19: too many keys to
  remember). Done 2026-12-19: a "Maze lab" button opens rows of buttons for difficulty,
  look, sight and lamp size, the chosen one marked "▶"; the keys stay as shortcuts;
  `lab_button_visible` in `config/maze.tres` hides the button before she plays. Unit and
  scene tests, each seen to fail on a planted break; play-check shots m01 to m03 and m09.
- [x] 4.14 New maze and maze size in the maze lab (the owner, 2026-12-19: "rerun the maze
  easily" and "investigate different sizes"). Done 2026-12-19: "New maze" draws a fresh seed
  at the lab's settings (greyed on a level that fixes its seed); "Smaller" and "Bigger" step
  the same seed through six preset sizes from 6 x 4 to 35 x 20 (`lab_sizes` in
  `config/maze.tres`). A `MazeSpec` value carries size, seed and difficulty to the builder
  and to telemetry, which now records `maze_cols` and `maze_rows`. A 35 x 20 maze takes
  about 330 ms on the desktop. Unit and scene tests, each seen to fail on a planted break;
  play-check shots m11 and m12.
- [ ] 4.15 A "missed" mark that looks back (the owner's play, 2026-12-19; put on the backlog
  by the owner the same day). With the order take it, chalk it, turn back, only a dead
  branch's last tile gets chalked: "take it" moves the hero off each corridor tile before
  "chalk it" looks, so the branch stays open and the hero walks back into it. Replayed on a
  three-tile branch over 6 Gos: only the tip chalked, and 0 "too late" marks, because
  `ADR-0035` marks only a yes that comes after a rule's turn, not one that came before it.
  Works as designed (`ADR-0014`: finding the order is the first puzzle); the gap is the
  feedback. Options weighed: (1, recommended) mark a rule that says no but would have said
  yes on a tile the hero left earlier in the same Go, such as "missed: yes one step back";
  (2) chalk rules check every tile passed, which hides that order matters; (3) ship the
  working order (chalk it, take it, chalk it, turn back) as the starter, which gives the
  answer away; (4) leave it to the teaching ladder (4.1x).
- [x] 4.16 `/design` the catalogue of programming capabilities (the owner, 2026-12-19: "the
  next thing"). Go through every condition, action, kind of memory and structure the hero
  could have, as things to play with, and lay out the options: what each lets her do, what
  it teaches, and what it costs to build. Today's set is in `game/src/entities/rule.gd`
  (three conditions, three actions), the loop cards (`ADR-0021`, `ADR-0022`, `ADR-0025`)
  and the ideas in `design/concept.md` and `design/vision.md` (thread, notebook map, end
  turn, functions). Feeds the teaching ladder (4.1x) and 4.15.
  Done 2026-12-19: `design/capabilities.md`, from four research passes and two Codex
  reviews (`_meta/audits/design-batch-review-2026-12-19-b/`). The owner accepted its five
  recommendations and asked for the whole catalogue, step by step (`ADR-0040`): blocks
  4.21 onward.

**The capabilities roadmap (`ADR-0040`).** Built in this order, one block at a time, each an
owner prototype. Every block ends with a UX review of its screens (the play check against
4.21's checklist, and the owner's play when available), not only the tests. Catalogue ids
in brackets.

- [x] 4.21 `/design` the rule editor at scale (first, before any capability). How cards are
  found and grouped as the set grows from 6 to about 70 (by family: when, do, memory,
  structures); how loops and other structures are added (today's loop line in edit mode
  is uncomfortable, the owner, 2026-12-19; a separate window with pictures was talked
  about); how a card takes a value (a number, a direction, a colour and shape); how a new
  card appears when it is unlocked; and what every view (Pictures, Symbols, Words, Code)
  shows for it. Ends in a UX checklist the later blocks use. Its design-batch review
  (core-rule 12) also covers `ADR-0040`, written at the end of session 6 and not yet
  reviewed. Inputs: `ADR-0016`,
  `ADR-0023`, `ADR-0032`, `design/visual-language.md`, the edit-mode screens
  (`game/tests/visual/play-check-editor.md`).
  Done 2026-12-19 (`ADR-0041`, taken on recommendation): `design/rule-editor.md`, three
  drawers by where a card goes, loops and "otherwise" as cards, values as chips, new cards
  marked, undo, and the UX checklist (`design/rule-editor.md`, UX checklist).
- [x] 4.21a `/build` the card box (`design/rule-editor.md`, sections 1, 2, 3 and 6): which
  rules run; the When, Do and Repeat & join drawers; a rule one card high, selected to
  show its icon buttons; the bin while dragging; the "+ new rule" slot and the "?" half;
  the loop as a bracket (count still "−" and "+") and "otherwise" as a card, with
  prototype pictures and vocabulary rows; Esc's order of jobs; undo; one card list in the
  code. Closes with the editor play check updated and the UX checklist.
  Done 2026-12-19: `CardCatalogue`, `CardBox`, `EditHistory` and the new pieces; every edit
  goes through one undoable path; two stored Python cases with unfinished rules; 287 tests
  green; both play checks rerun and recorded (`game/tests/visual/records/2026-12-19-editor.md`),
  four screen faults found and fixed there. Not reached: U9 and U12 (block 4.21b); the
  owner's play.
- [x] 4.21b `/build` values and new cards (sections 4 and 5): the chip and its picker, the
  Repeat count first; values kept in rules, undo, run events and telemetry; the maze's
  list of cards in `LevelData`; locked cards in a kept program; the two "new" lists and
  the progress save's new version; the lab's "Cards: all | this maze's" switch.
  Split 2026-12-19 (taken on recommendation, owner to review): built now, the chip and
  its picker with the Repeat count (2 to 20), the owner's "new" list and badges, and the
  progress save's version 2 (honey kept, every existing card counted as seen). Moved to
  4.21c: the rest. Values in rules, run events and telemetry come with the first card
  that takes a value, since nothing would use them before. Done 2026-12-19, 289 tests.
- [x] 4.21d `/design` the editor screen (`ADR-0043`, the owner's play of 4.21a and 4.21b,
  2026-12-19): next, before any other block. One screen without the maze, program left
  and choices right; tap a rule's half to see only what fits there; one selection at a
  time and how to let it go; an explanation for each card (what "Memory" means); on/off
  in words; repeat blocks one after another, each once, ×N or until stuck, and how a
  block is added, removed, given its count and filled; how rules move between blocks.
  Reopens `ADR-0021` and `ADR-0024`: the core runs blocks in order, the Code view and both
  hero libraries show them, and the stored cases move to blocks. Ends in an updated
  `design/rule-editor.md` and its UX checklist, reviewed by Codex (core-rule 12). Also
  (the owner, 2026-12-19, "I keep redoing the rules"): where named programs are saved and
  loaded on the editor screen. The current program is already kept between launches
  (`ProgramStore`, `user://programs/current.json`, version 1); repeat blocks need its
  version 2, reading version 1.
  Done 2026-12-19 (`ADR-0044`): `design/rule-editor.md`, The editor screen, with checks
  U18 to U23; `design/curriculum.md`, Blocks one after another; `design/telemetry.md`
  gains `blocks` and `block_started`. The owner chose "tap shows, tap again puts" and
  typed names with a default; the rest taken on recommendation. Codex design review
  (`_meta/audits/design-batch-review-2026-12-19-d/`): 12 findings, 11 fixed, 1 in part.
- [x] 4.21e `/build` the editor screen and repeat blocks, from 4.21d
  (`design/rule-editor.md`, The editor screen; `ADR-0044`). In order: blocks in the core,
  the code and both hero libraries, with the stored cases the design names; the program
  file's version 2 with `saved_id`, and saved programs; telemetry's `blocks`; then the
  screen (selection, explanations, on/off in words, block heads, Programs), its vocabulary
  rows in `design/visual-language.md`, and checks U1 to U23 with the editor play check.
  Done 2026-12-19: `RuleBlock` and blocks in `RuleBook` and `ManualPlay`; `stuck()` per
  `while` in both libraries; five stored cases; `ProgramFile` version 2 with `saved_id`,
  `SafeFile`, `ProgramLibrary`; telemetry's `blocks`; `ProgramEditor` (the screen's logic)
  and `EditorScreen`; the column play-only, blocks in brackets, switches in words; the old
  in-column editor and its six unused classes removed, its UI tests retired. 348 tests;
  editor, random and rules play checks rerun, five screen faults found and fixed
  (`game/tests/visual/records/2026-12-19-editor-screen.md`). Not reached: the owner's play
  of the screen (U17); a bin to drag rules onto (a tap path exists).
- [x] 4.21f `/build` the Test tab on the editor screen (`ADR-0045` point 2, replacing the
  small test maze of `ADR-0043` point 6): the maze she came from on a play of its own, Go,
  "Restart", "New maze"; U24.
  Done 2026-12-20 with 4.21g (`TestMaze`; the maze's keys wait while editing; keys 1-9 and
  switches through the editor's undo; Codex design review, 11 of 12 fixed, 1 in part). 350
  tests. The editor play check's new Test and panel steps are written but not yet run: the
  window was not in front (the owner checks at the end).
  Then, the owner's additions (`ADR-0045`): name and "Save" in the editor's top bar; speed
  in the Test tab, the game's one speed. 359 tests; both seen to fail on planted breaks.
  Then Step (one round, pause), Stop, and the test run's own log and id with Copy. 361
  tests.
- [x] 4.21g `/build` one layout and the program on the panel (`ADR-0045` points 1 and 3):
  the Workshop layout and its switch go; "Program: <name>" under the panel's header and a
  "Switch" list of saved programs; U25.
  The owner checked the editor screen on 2026-12-20: "I checked what we have. It seems
  okay." (U17, controls and build order only, core-rule 11.)
- [ ] 4.21c `/build` her mode and locked cards (`design/rule-editor.md`, section 5): the
  maze's list of cards in `LevelData`; the lab's "Cards: all | this maze's" switch, kept on
  the device; locked cards in a kept program ("locked", a locked loop's code as a
  comment, the note naming the rule); her own "new" list, cleared when she places a card.
  Waits for the teaching ladder (4.1x): no level limits its cards before then.
- [x] 4.22 Random choice at a crossroads (W4, D13, R3): "a crossroads" condition and "pick
  a way at random", a coin for two ways and an equal spinner for three or more. First, one
  way order shared by the game and both Python libraries, and seeded draws both reproduce,
  restarted on "Play again", each roll kept in the run's events; a test runs one program
  in both and compares the moves. To settle in the block (design-batch review,
  2026-12-19): the random state starts from the maze's seed alone, the same on every
  attempt, so "Play again" gives the same rolls (core-rule 9); a roll is drawn only when
  "pick a way" acts with two or more ways, so one way or none uses no roll.
  Done 2026-12-19: `Dice` (xorshift32, the same lines in `hero_body.py`), `at_crossroads()`
  and `pick_a_way()` in the game and both library levels, the shared way order up, right,
  down, left (`RuleRunner.WAY_ORDER`; Python changed to it), a `way_picked` event per roll,
  the coin and spinner above the hero (`ChanceView`). 297 tests; three new stored Python
  cases; play check `play-check-random.md`, record `records/2026-12-19-random.md`.
  Telemetry records the rolls nowhere yet: the run events keep them; whether a playtest
  needs them is for `design/telemetry.md` later.
- [x] 4.23 Breadcrumbs (K1, W8): every tile walked gets a crumb, kept in the core and drawn
  on the board; "I was here before" reads visits before this arrival.
  Done 2026-12-19: `Crumbs` (arrivals per tile, the start counted, a bump none, cleared on
  restart); "been here" in the game and both library levels (`times_here()` in the body);
  a dot per walked tile on the board, following the hero view; a "Memory" section in the
  When drawer. Taken on recommendation: crumbs are always on and always shown, with no
  card to switch them off; "been here" is false on the goal like every condition. Two
  stored Python cases.
- [x] 4.24 The exit next to me (W10, D14): sense it, step onto it.
  Done 2026-12-19: "exit next to me" and "step to the exit" in the game and both library
  levels (`is_exit(way)` in the body); a flag in the card pictures. Taken on
  recommendation: chalk and the way back do not matter to these cards, since the exit is
  never chalked and reaching it ends the pass. 305 tests; two stored Python cases.
- [x] 4.25 Facing and turns (B1, W5, W6, D4, D5, X1): a visible facing, "wall ahead / left /
  right", "step", "turn left / right", with "ways on" cards kept. Reopens `ADR-0010`:
  decide the start facing, a blocked step, and whether the arrow keys stay absolute. X1
  first: turns must count as progress in "repeat until stuck" and the Go queue.
  Done 2026-12-19 (`ADR-0042`, taken on recommendation): keys stay absolute; the start
  faces its first open way; a blocked step is a bump; a turn is progress and a bump is
  not, in the game and the Python check alike; senses treat chalk as a wall; a nose on
  the hero. The rule checks now take one `Surroundings` value instead of six parameters.
  310 tests; two stored Python cases; the log strip gained turn cells and telemetry's
  log-cell list the two names (`design/telemetry.md`).
- [ ] 4.26 Looking ahead (L2, then L1), re-scoped by 4.20 (`ADR-0047`): the cards read the
  hero's map, not the maze, and answer "no" where it does not know ("a dead end ahead, that
  I know of"). L1 is the first card with a value, so this block also builds the value's
  picker (2, 3, 5; default 3), save and load, undo, the generated Python, the value in the
  run's events, and a numeric telemetry field checked as a number (`ADR-0003`;
  `design/exploring-in-the-dark.md`, section 3, item 4). After 4.33.
  Also carry push review `-d` run 4's deferred test fix: in
  `test_a_tile_stays_dark_until_the_step_that_finds_it_plays`, check `is_hidden(found_late)`
  just before switching sight too. And push review 2026-12-21 run 2's: type `RUN_A855CFAF`
  and `_drawn()` in `test_maze_difficulty.gd` as `Array[String]`.
- [ ] 4.27 The rest of the catalogue, family by family, each family its own block when it
  starts: the remaining senses and actions (W, D), the compass (B2), the rest of looking
  ahead (L3 to L9, with 4.20), memory (K, with 4.20), structures (S), the dice unlock
  (R3), execution (X2, X3), then world elements (E). Order to be set at the
  end of 4.26.
- [x] 4.28 The round limit (the owner's play, 2026-12-19: "I'm not sure it's relevant
  anymore"). "Repeat until stuck" stops after 30 rounds (`config/program.tres`,
  `ADR-0024`), which random walks and memory programs outgrow. Recommendation: keep a
  limit only as a safety net against a program that never ends, raise it far (for
  example 500), and keep Esc to stop; the stored Python case "until stuck on a ring stops
  at the round limit" moves with it. To settle with the owner at the start of the block.
  Done 2026-12-19, the owner: "raise it significantly ... You can keep it." 500 in
  `config/program.tres` (`ADR-0024` amended). The stored Python cases keep a fixed limit
  of 30 of their own, so the setting never rewrites them.
- [x] 4.29 A reference for one run (the owner, 2026-12-19: "how do I reference ... my
  specific run?"). Today the device keeps telemetry in
  `~/.local/share/godot/app_userdata/Nili game/telemetry/session-<id>.jsonl`: each
  attempt's id, the maze's seed, size and difficulty, the rules, and every move, but not
  the rule checks, and nothing on screen names the file. Recommendation: the maze lab
  shows the run's short id and a "copy" button, and the game writes each attempt's full
  core events (checks, picks, turns) to `user://runs/<attempt id>.jsonl`, so a run can be
  quoted and replayed. Telemetry stays as it is (`ADR-0003`).
  Done 2026-12-19, the owner: "not literally the file name on screen, but kind of the
  session ID". `RunLog` writes `user://runs/run-<id>.jsonl` (on Linux
  `~/.local/share/godot/app_userdata/Nili game/runs/`): a header with the level, seed,
  size and difficulty, the program each time it changes, and every core event. Each run,
  a restart included, gets a new 8-character id, shown in the maze lab's "Run" row with a
  "Copy" button. Tests and play checks write no run logs. After the push review: the
  newest 200 logs stay, a log stops at 20,000 lines, a run that cannot be logged shows
  "no log".
  Follow-up for session 8 (the owner, 2026-12-19): show the previous run's id beside the
  current one, since winning and going on to the next maze hides the run just finished.
  Not built yet (checked 2026-12-20): now block 4.29b.
- [x] 4.29b `/build` the previous run's id beside the current one in the maze lab's "Run"
  row, with its own "Copy" (the follow-up above).
  Done 2026-12-20: a "Last run" row under "Run": the run before's id and "Copy", "none yet"
  before a second run, "no log" when that run had none. The Run row's Copy now starts
  greyed (found by the play check). Tests seen to fail on a planted break.
- [ ] 4.30 `/design` programs at scale (the owner, 2026-12-19: "you might have your own
  rule structure that can have like hundreds of rules ... something you can save and load
  and maybe even analyze"). A program as a thing she keeps: a library of saved programs,
  names, versions, sharing between players, and ways to look at a big program (which
  rules fire, which never do, from the run logs of 4.29). "Proper design and
  investigation" first: research how programming games store and show large programs.
  After 4.21d; not urgent.
- [ ] 4.17 Mazes of other shapes: hex cells, rings, floors joined by ladders (the owner,
  2026-12-19: "it's still a grid"). On the backlog. The rules already work on any shape;
  the work is a cells-and-links world model (generator, movement, path finding, analyzer,
  lamp), controls for more than four directions, and direction-free log, code and card
  pictures (`ADR-0037`, corrected). Several blocks; plan it before building.
- [x] 4.18 View angles in the maze lab (the owner, 2026-12-19). Done 2026-12-19
  (`ADR-0039`): Top, Tilted and Diamond, walls standing up in the Blocks look, a key
  compass in the Diamond view; tunables in `config/maze.tres`. Tests seen to fail on
  planted breaks; play-check shots m13 to m15.
- [x] 4.19 A 3D sneak peek (the owner, 2026-12-19). Done 2026-12-19 (`ADR-0039`): the lab's
  "3D peek" builds the maze from blocks with a circling camera and a hero ball that follows
  play. A look only; a full 3D game would rebuild every board view in 3D (several blocks).
  Shots m16 and m17.
- [x] 4.20 `/design` memory and data structures, and exploring in the dark (the owner,
  2026-12-19: "once you start dealing with memory, that quickly becomes an interesting
  part"). On the backlog: run after 4.25 (facing and turns) and before 4.26 (looking ahead), which waits for it. The owner leans towards the lamp
  as the game's normal mode, since hiding the maze is what a paper maze cannot do; that
  revisits `ADR-0011` and is not yet decided. Questions to settle:
  - How each structure looks and which everyday thing it is: a list (the step log, a
    shopping list), a set (chalk, a sticker album), a counter (tally marks), a stack (a
    pile of plates, Ariadne's thread), a queue (a line at the ice-cream van, pets waiting
    their turn), a dictionary (a notebook map, labelled jars), a graph (a map of rooms).
  - The triggers that exploring in the dark creates: a new tile seen, a crossroads not yet
    explored, a side way passed by ("missed turn", with 4.15's look-back), the last
    unexplored crossroads (a stack), a dead end found far away.
  - Helpers ("little pets") sent down side ways to explore and report back: what they
    see, what they bring back, and how many run at once (catalogue L7, S14).
  - Forward and back: going back to a known place, retracing, and what the hero must keep
    to do it.
  Inputs: `design/capabilities.md` (K and L families, the research ladder of memory),
  `design/maze-research.md` (visibility dial), `ADR-0038`.
  A question for this design (the owner, 2026-12-19, after a run that walked back through
  explored ground although the flag was in sight): which building blocks let a player
  write "if I stand on a tile I have been on, go back and try something else", without
  breaking the walks that must backtrack? The owner's idea: a rule that fires once and is
  re-armed on an unmarked tile. Weigh it against the known methods it resembles (passage
  marks K3 with Tarry and Trémaux, the thread K5, `design/capabilities.md`), and keep it
  a solid principle, neither too easy nor too hard for the player. Looking ahead (4.26)
  is the other half.
  Waited, 2026-12-19, on the open decision "Is the lamp the game's normal mode?".
  Unblocked 2026-12-20: the remembered lamp is the normal mode (`ADR-0046`).
  The owner's vision for this design, 2026-12-20: "how far you can look, how far you can
  send ... spells, pets, whatever they can look for you, investigate". Questions it adds:
  - Range: how far the lamp lights, how far the hero can look ahead (4.26), and how far a
    helper can be sent. Is range a fixed rule of the level, or something she earns?
  - The wrapper: a pet that walks the side way, or a spell that reveals it. The same
    capability either way; the choice is the story's (open decision, story and characters).
  - Forward and back as one family: looking ahead, looking back (4.15's "missed" mark),
    sending ahead.
  "We don't have to fully develop it now": the design names the family and its first
  rung; the rest goes to 4.27.
  Done 2026-12-20, taken on recommendation (owner to review):
  `design/exploring-in-the-dark.md`, curriculum entry "Exploring in the dark". One map:
  what the lamp has shown is what the hero knows, and the lamp's reach is its range
  (`ADR-0047`). The helper is a pet that walks one way and comes back; "spell" stays the
  vision's word for a function (`ADR-0048`). The owner's fire-once rule weighed against
  Trémaux's passage marks; marks chosen, the thread after (`ADR-0049`). Build order:
  4.32, 4.33, 4.26, 4.34, 4.35. Codex design review (`_meta/audits/design-batch-review-2026-12-20-b/`): 15 findings; a focused follow-up found 5 partly fixed and 4 new; all fixed in the records (dispositions in its `review.md`).
- [x] 4.31 `/build` the remembered lamp as the default view (`ADR-0046`): the maze lab
  opens on "Lamp, remembered", `V` still switches to the full map. Which rungs keep the
  full map comes with the teaching ladder (4.1x). Tests and play-check shots move with it.
  Done 2026-12-20: `start_sight` in `config/maze.tres` (1, the remembered lamp) is what the
  game launches in; changing levels keeps the selected sight until 4.1x marks its first rungs; the Test
  tab keeps the full map (`ADR-0046`, how it was built). 366 tests, both new ones seen to
  fail on planted breaks. Maze and editor play checks run, the editor's Test, Step and
  Switch steps for the first time
  (`game/tests/visual/records/2026-12-20-lamp-default-and-editor.md`).
- [x] 4.32 `/build` the hero's map in the core (`ADR-0047`;
  `design/exploring-in-the-dark.md`, section 1): the tiles the lamp has lit, kept per run
  beside the breadcrumbs, changed only by ordered core events that name the tiles they made
  known (the run's start, each move that lands, a reach change, restart). The reach in the
  run log's header; reach changes accepted only between Gos (the lab's lamp sizes and `L`
  wait during a Go). The hero's knowledge grows event by event in every sight mode; each
  mode's own rule decides what is drawn. Both hero libraries keep the same map, with stored
  cases comparing every known tile and what it is (floor, wall, exit) after
  each event. No new card. Before 4.33, 4.26, 4.34 and 4.35.
  Done 2026-12-20: `HeroMap`; `map_grew` and `reach_changed` events; `ManualPlay` takes the
  reach and refuses a change during a Go; `Sight` draws the core's map (`learn`,
  `set_known`) and no longer remembers on its own; the playback learns tiles with their
  move; the lab's sizes and `L` wait during a Go; the reach in the run log's header; the
  Test tab uses the maze's reach. Python: the same lamp and map in `hero_body.py`, "know"
  and "reach" effects, two new stored cases (35). 377 tests; planted breaks seen to fail
  (a wall stored as floor, a forgotten corner wall, no light on a move, a reach change
  during a Go, the playback not learning, the lab not waiting). Goldens regenerated (map
  events only). Play checks: `game/tests/visual/records/2026-12-20-hero-map.md`. Details
  taken on recommendation are in `ADR-0047`.
- [x] 4.33 `/build` "the exit is known" and "head for the exit": one step each time the
  action runs, along the shortest way over known floor; chalk is a wall; may go back the way
  it came; ties up, right, down, left; no route, no move
  (`design/exploring-in-the-dark.md`, section 3, item 1). After 4.32.
  Done 2026-12-20: `exit_known()` and `head_for_exit()` (`RuleRunner.way_to_exit`, the map
  in `Surroundings`); cards "exit known" under Memory (its sentence now "Where I have been,
  and what my lamp has shown me.") and "head for the exit" under Move, with pictures and
  vocabulary rows; Python: `steps_to_exit` written out in the full level, `exit_on_my_map`
  and `way_to_the_exit` given at the child level; three stored cases (38). 385 tests; five
  planted breaks seen to fail (tie order, chalk ignored, the condition always true, the
  full level's tie, the child level's condition; the last needed a third case first).
  Editor play check gained shot 01d (`records/2026-12-20-exit-known.md`). Taken on
  recommendation: the words, the Memory drawer, the pictures and the given names.
- [ ] 4.34 `/build` passage marks and Trémaux's cards (`ADR-0049`;
  `design/exploring-in-the-dark.md`, section 4): the game marks each passage end it goes
  through, up to 2; "I came into a known place by a new way" with "turn back", and "take the
  least-used way" (never one marked twice; ties up, right, down, left); W9 optional. Marks
  drawn at passage entrances. Also "last otherwise" (S16, `else`), which the program needs.
  A stored case reaches the goal on a fixed looped maze in both
  hero libraries; a hand-walked start that defeats the method is tested apart. After 4.32.
- [ ] 4.35 `/build` the helper pet (`ADR-0048`): `hero.send_pet()` sends it the way the hero
  faces; it follows bends, stops on a dead end, crossroads, the exit or after 5 steps, chalk
  a wall; lights a reach of 1 round each tile; comes back; one `pet_returned` event with the
  tiles it added. A send that adds tiles is progress in the loop, the Go queue, the log
  strip (a pet cell; `pet` joins the strip's and telemetry's log-cell kinds) and the Python
  check; one that adds nothing is progress in none. After
  4.26. Which animal it is waits for the story.
- [x] 4.36 `/build` the easy goal at a dead end (the owner, 2026-12-20, run `a855cfaf`: "a
  whole portion of the maze being after the endpoint"). Done 2026-12-20 (`ADR-0050`): below
  difficulty 30 the goal is the dead end nearest the far corner; setting
  `easy_goal_at_dead_end`, maze settings version 2. 389 tests: no floor behind the goal at
  eight difficulties, two sizes and 25 seeds each, and the old corner back with the setting
  off (run `a855cfaf`'s maze, 14 tiles behind the flag); seen to fail with the branch
  switched off. Over 200 seeds per E1 maze: 0 behind the goal, against 173 of 200 at
  difficulty 20 before. Play check: `records/2026-12-20-dead-end-goal.md`.
- [ ] 4.12 Play the maze lab (the owner): harder mazes, the four looks and the lamp. Then
  tune `config/maze.tres`, nominate looks and sights to try further, or reverse any of
  `ADR-0036` to `ADR-0038`. Which level she meets them on is the teaching ladder's (4.1x).
  Also time "Next maze" on the web build at 21 x 12 (`ADR-0036`).

### Phase 5 — First playtest

- [ ] 5.1 `/playtest` with one frozen question, on a tagged web build.
- [ ] 5.2 Decide the next milestone from what she did.

### Phase 6 — Revisit the governance (opens at session 5 or on 2027-01-15, whichever comes first)

The verb set and `_meta/` were chosen at scaffold time, before any work here. Re-open
both once there is evidence:

- [x] Does each verb still describe something actually done? Cut the ones that don't.
  Done 2026-12-08: all six kept; `/design`'s close no longer promises a level file per
  design, since mazes are generated. `/playtest` has not run yet but is Phase 5.
- [x] Did a rule get discovered that isn't written down? Add it where it belongs. Done
  2026-12-08: the owner's play (`playtest-standard.md`, core-rule 11), the working modes
  (`vector-protocol.md`), the review time limit (`review-briefs.md`).
- [x] Has a Tier-3 file earned its existence yet? Create the ones that have. Done
  2026-12-08: none created. A `system-backlog.md` is near: the open Phase 4 blocks act as
  the backlog and the letters ran out at 4.1z. New Phase 4 blocks take 4.5 onward; open
  blocks move to `_meta/system-backlog.md` when this plan closes.
- [x] Does anything here duplicate an archetype convention? Point at it instead. Done
  2026-12-08: nothing beyond `vector-protocol.md`, which the archetype copies on purpose.
- [x] Run `/audit-docs`. The first run is the baseline. Done 2026-12-08:
  `_meta/audits/governance-revisit-2026-12-08/report.md`.

## Open decisions

- Age band beyond the first player, signs in the first campaign, session length, art and
  sound sources: listed in the old "High level goals" and never answered. `/ingest`
  surfaces them; `/design` settles them.
- From the vision (`design/vision.md`), for `/design`:
  - Repeat before `if`, or the other way? The source says both: its roadmap and concept
    order put loops first, its stage list puts `if` first. Answered for the rules track
    on 2026-12-04: `if` first, repeat as its own later card (`ADR-0013`).
  - The ladder of structures: answered 2026-12-07 as a build order only (`ADR-0022`):
    `while`, then "otherwise", then "end turn" with the first function. The teaching
    order is block 4.1x, once all of them can be played.
  - The queue of Gos as the outer loop: answered 2026-12-07 (`ADR-0021`). The queue
    stays a control; her first loop is a "Repeat ×N" card around the rules, then
    `while`. Every pass plays back (settled 2026-12-07). The queue's handling is block
    4.1t.
  - Hand-made levels the player designs, next to the random generated mazes.
  - The game's name. The source calls it "Code Crawler / Maze Coder".
- The hero's name. The first hello-world scene in the setup notes said "Hello Momo!";
  the reports use "Momo" and "doggy" as examples.
- Story and characters: a mascot, who introduces each idea, worlds. None exists yet.
- The visual language's open questions (`design/visual-language.md`): how cards are
  assembled (drag or tap), the log as icons, when code view appears. Corrected
  2026-12-08: drag or tap is answered by `ADR-0023`, the log as icons by block 4.1l; when
  the code view appears is still open.
- Is the Recorder rung now the bear's replay? `CLAUDE.md` glosses Recorder as "queue moves
  and press Go", and block 4.2 still plans that. `design/concept.md` (point 8) maps
  Recorder to the bear repeating the logged route, built in E1 (4.1a). If the concept
  wins, a decision record says the replay replaces requirement R2 (`design/requirements.md`:
  in recorder mode the hero does not move on arrow keys), then 4.2 closes and the router's
  gloss changes. Raised by the governance revisit, 2026-12-08. **Answered by the owner,
  2026-12-08 (`ADR-0029`):** neither yet. Queuing plain moves in advance is a mechanism
  for later, not a core stage. Block 4.2 and requirement R2 are parked.
- **Is the lamp the game's normal mode?** (asked 2026-12-19, blocks 4.20 and 4.26.) Block
  4.20 (memory and exploring in the dark) and 4.26 (looking ahead) both wait on it: in the
  dark, "a new tile seen", "a crossroads not yet explored" and looking ahead become the
  point of the cards; on the full map they mostly repeat what she sees. It reopens
  `ADR-0011` (the player sees the whole maze). Recommendation: play the maze lab's lamp
  first (block 4.12), then decide; if it is fun, make the remembered lamp the normal mode
  for the capability levels and keep the full map for the first rungs, since solving by
  eye is the fun `ADR-0011` was chosen for. Not taken on recommendation: it changes what
  the game is, and the owner tied it to their own play.
  **Answered by the owner, 2026-12-20 (`ADR-0046`):** "let's make the lamp thing the
  normal mode. And we can always switch back." The full map for the first rungs is taken
  on recommendation. Block 4.31 makes it the default; 4.20 and 4.26 are unblocked.
- **Why didn't my chalk rules fire?** Answered by the owner, 2026-12-19: "let's leave it
  as a puzzle" (option c): `ADR-0014`'s plain `if`s stay, and finding the order is part
  of the game. The question as it was asked: (the owner's play, 2026-12-19, rules: leads
  nowhere: chalk; dead end: chalk; one way on: take it; dead end: turn back; crossroads:
  pick a way; until stuck.) The hero reaches a dead end by rule 3; in the same pass rule
  4 turns it back at once; rules 1 and 2 were checked before it got there, so no pass
  ever starts on the dead end and nothing is chalked. That is `ADR-0014`'s plain `if`s:
  the order is the puzzle (`design/curriculum.md`), and the "too late" mark only shows
  while the pass plays. The owner: "if I can't figure it out ... people will not be able
  to figure it out." Options for the next session: (a) keep the model and make the
  reason visible after the pass (a lasting "too late" on the card, a step-through); (b)
  one move per pass: the first rule that moves ends the pass, so the next pass starts on
  the dead end (reopens `ADR-0013`, `ADR-0014`); (c) teach it through the order. To
  present with a recommendation; it changes what every program means.
- A standing push permission after each finished block with green tests: a change to
  core-rule 7, offered to the owner on 2026-12-03, unanswered.
- From the requirements (`design/requirements.md`):
  - Which device she plays on: laptop browser, Chromebook, or a tablet with touch. Touch
    changes how drag-and-drop works. A gamepad matters only at the Steam gate.
  - How many levels the full tutorial has: the old spec says 8–12; block 4.1 designs 5.
  - Whether sign-reading content generation by a local model belongs in the toolchain
    now or later.

## Taken on recommendation (owner to review)

Decisions made under the working rule of 2026-12-08, newest last. Each record says what was
weighed; the owner reviews them together and may reverse any.

- `ADR-0027`: the log strip scrolls; tapping a cell opens a card with its cause (block
  4.1p).
- Governance revisit, 2026-12-08 (Phase 6; what was weighed is in its report): the
  owner's play written down as settling controls and build order, not teaching claims;
  the working modes moved into `vector-protocol.md`; no `system-backlog.md` until this
  plan closes, with new Phase 4 blocks numbered from 4.5 (`ADR-0028`).
- `ADR-0030`: the rules' "way back" is the tile the hero came from, drawn dashed on the
  board; a bump changes nothing for them (block 4.1q).
- `ADR-0031`: the hero's library files, the Child level inheriting its givens, two
  Code-view pages, and a Python check that runs the shown program text (block 4.1m).
- `ADR-0032`: the Code view's `# <- now` pointer; a first Workshop layout with the tray beside
  the rules; Mini postponed to block 4.5 (block 4.1n).
- `ADR-0033`: a Cut costs 1, stars stay the grade, honey jars add up on the device, also on
  retries (block 4.1o).
- `ADR-0036`: the maze difficulty dial; E1 mazes at 20, 50 and 80; loops left for later
  (block 4.8).
- `ADR-0037`: maze looks as style files, four looks, the order of later looks (block 4.9).
- `ADR-0038`: the lamp as an owner prototype; the full map stays the default (block 4.10).
  The default changed by the owner's choice, 2026-12-20 (`ADR-0046`).
- `ADR-0041`: the rule editor at scale: drawers by where a card goes, loops as cards,
  values as chips, new cards marked, undo (block 4.21).
- `ADR-0042`: facing and turns: keys absolute, the start facing, a bump is no progress
  (block 4.25). Also taken in blocks 4.23 and 4.24: crumbs always shown, "been here" and
  the exit cards false on the goal, the exit cards blind to chalk.
- Block 4.21b split, 2026-12-19: the count chip, the owner's "new" badges and the save's
  version 2 built now; her mode, the maze's card list and locked cards moved to 4.21c,
  after the teaching ladder; values in rules come with the first card that takes one.
- `ADR-0045` details: the Test tab's maze is the one she came from; "New maze" keeps the
  size; test runs are no telemetry attempt; a switch asks nothing (block 4.21f, 4.21g).
- `ADR-0044` points 3 to 13: the editor screen's details: rules numbered across blocks,
  one-block code unchanged, `stuck()` per block, the goal and Esc end the whole Go, a
  removed block takes its rules, When then Do, no Repeat & join drawer, no block head
  without loop cards, removed programs kept, telemetry's `blocks`, the test maze's tab
  (block 4.21d).
- `ADR-0046`: the first rungs keep the full map once 4.1x marks them, until then the game launches in the lamp and changing levels keeps the chosen sight; the lamp's size stays the lab's default; one `start_sight` setting; the Test tab keeps the full map (block 4.31).
- `ADR-0047` to `ADR-0049` (block 4.20, 2026-12-20; `ADR-0047`'s build details in block 4.32): the hero's map is what the lamp has
  shown and its reach is the range; the helper is a pet, not a spell; passage marks and
  Trémaux's cards instead of the owner's fire-once rule, the thread after. The build order
  4.32, 4.33, 4.26, 4.34, 4.35.

## Exit criteria

- She played a tagged build and a playtest record exists (check: `playtests/` holds one record).
- The suite is green on the pinned Godot version (check: `./game/run_tests.sh` prints `All tests passed`).
- `_meta/ingestion-queue.md` is empty: every source is ingested or marked dropped (check: `_meta/ingestion-log.md`).
- Phase 6 has run.

## What is deliberately not in this plan

- The drag-and-drop Editor, signs. Reopens after the first playtest. (Rules with `if` and
  the loop cards are in: blocks 4.1d to 4.1g and 4.1u to 4.1w.)
- Procedural mazes. Reopens once the hand-made campaign teaches well.
- Steam: store page, a desktop export preset (none exists yet), Steamworks. Reopens at the
  Steam gate (`ADR-0002`).
- Real Python in the game (`ADR-0001`).
- A separate `/infra` verb. Reopens if machinery work keeps crowding `/build`.
- A developer overlay (frame rate, grid coordinates) behind a flag. Reopens when a bug
  needs it.
- The design ideas in `design/research-notes.md` (story, hints, sandbox, solver and
  more). Each reopens through `/design`.

Corrections, 2026-12-08 (governance revisit): two items above were overtaken by the work.
Drag-and-drop editing of rule cards was built in block 4.1h (`ADR-0023`); signs are still
out. Procedural mazes are in: mazes have been random since 2026-12-03 (`design/concept.md`,
Random mazes). Hand-made levels are the open item now (Open decisions).
