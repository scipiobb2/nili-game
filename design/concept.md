---
title: Concept, the game loop the programming grows out of
type: design
status: draft
date_added: 2026-12-03
---

# Concept

Working notes from the owner's brainstorm of 2026-12-03 and the proposals that answered
it. Nothing here is decided; each idea is a hypothesis until an experiment or playtest
settles it (core-rule 11). Decisions move to `design/vision.md` or a decision record.

## The owner's brief, 2026-12-03

- **Fun first.** Not a pure educational game: fun, challenging and interesting on its own.
  Programming must come out of the game's needs.
- **Reference: Soda Dungeon** (an idle dungeon crawler): combat runs by itself, you can take
  control, and you can set a few rules. It has no maze and allows few rules; a reference
  only.
- **Early levels are real, hard mazes,** like those in maze books, solved by hand. Each
  one a little harder.
- **Scoring** by steps, or by time, or both; undecided.
- **Hand the map over.** At the exit you give the route you walked to a character (for
  example a bear going home to its honey), who walks it back. The fewer steps it needs, the
  happier it is. This ties the log to the game: every move is an action the bear repeats.
- **Manual and automatic moves cost differently.** A key press is a full action; an
  automatic move is a lighter one. Rules that save key presses earn points. First example:
  at a corner with one way on, the hero turns by itself ("if right and ahead are blocked,
  go left").
- **The hard part:** a branch whose dead end is far down the line. Automating that needs
  memory: knowing a tile was visited, and marking it as a dead branch.
- **Later:** traps, doors, buttons, enemies; loops, control flow, memory and data
  structures; inheritance (a barbarian that extends a warrior and overrides a behaviour).
- **Two presentations:** visual for younger players (blocks like Lego, memory as visible
  cubes in an array), a console for older ones.
- **A world that scales,** interesting for adult players too, where better programs, not
  more `if`s, are what the game rewards.
- **Step by step, with experiments.**

## Proposals in answer (untested)

1. **The player sees the whole maze; the hero sees only its neighbours.** Decided
   2026-12-03 (`ADR-0011`). Solving by eye
   is the maze-book fun. Programming is teaching a short-sighted hero what you can see
   from above. This is also why rules need memory: the hero cannot see that a branch dead-
   ends five tiles on.
2. **Two scores, two skills.** *Effort:* how many keys you pressed (rules lower it).
   *Route:* how many steps the bear walks (a clean route raises it). No timer at first: a
   clock rewards rushing, the opposite of planning.
3. **The bear's walk is the first program.** Your log is the route. Detours into dead ends
   show in the log as moves there and back. Removing them before handing over the map is
   the first editing and debugging, with no new concepts.
4. **Rules are reflexes.** When you press nothing, the hero follows its rules; when no rule
   fits, it stops and waits for you. First reflex: keep walking down a corridor. Second:
   turn round at a dead end. Each rule means fewer stops and fewer presses.
5. **Memory as chalk, then thread.** The hero marks tiles with chalk; rules can read marks
   ("never enter a tile with two marks"). This is Trémaux's maze-solving method, and it
   solves the far dead end with something she can see. Later, Ariadne's thread: laid while
   walking forward and wound up when going back, which is a stack. Later still, a notebook
   map (a dictionary).
6. **The rules run in a loop.** Every step the hero checks its rules in order: that is the
   body of a `while` loop, made explicit when loops arrive.
7. **One program, two views.** Blocks for younger players and Simulated Python text for
   older ones edit the same stored program (`ADR-0001`). Blocks first.
8. **It fits the existing spine:** manual (pressing keys), recorder (the bear repeats the
   log), editor (cleaning the route), automation (reflexes, then memory).

## Open

- Score by presses and route, or include time? Answered for this build 2026-12-08
  (`ADR-0033`): the route is scored, no timer, presses shown but not scored. A reward
  for automation (the brief above) waits for the teaching ladder.
- Who receives the map, and the story around it (story stays open in the plan).
- How big the first maze is, and whether it fits on one screen.

## Experiments

- **E1, the hand-over** (approved and built 2026-12-03; playtest is plan block 4.1b): a hard, fully visible maze solved by hand; at the exit the bear
  replays the logged route; two scores shown. Question: is a hard manual maze fun for her,
  and does she connect the log with the bear's walk?
- **E2, the corridor reflex** (built 2026-12-03; see below): the same mazes with one built-in reflex she can switch on.
  Question: does saving key presses make her want more rules?

## E1, the owner's first play, 2026-12-03

The owner played maze 1 (52 key presses; the bear's 48 steps equalled the best route) and
asked for:

1. **The bear repeats exactly what you did,** bumps included. It skipped bumps, so it looked
   as if it took the best route rather than yours.
2. **A much bigger maze and window** on a large screen.
3. **Holding a key keeps moving,** one move after another.
4. **A much bigger action log.**
5. **Speed control for the bear's replay.**
6. **The bear's bump is much bigger** than the hero's: a real crash.

All six were built the same day. Point 3 reverses the old rule "holding a key does not
repeat" (`design/requirements.md`, R1).

**Follow-up, 2026-12-03.** A bump costs the bear two moves (`config/scoring.tres`,
`bump_cost`). The owner reviewed E1 and approved it; the playtest with the player waits
until the game is more mature. Next: E2.

## Random mazes, 2026-12-03

Mazes are random (the owner's request): each new maze draws a fresh seed, kept with it.
"Play again" and restart replay the same maze, so a score can be beaten; "Next maze" draws
a new one. The seed goes into telemetry (`level_start`), so any maze can be rebuilt. The
generator is our own recursive backtracker (`game/src/logic/maze_generator.gd`): Godot has
no maintained maze library, and the algorithm is about 40 lines.

## E2, built 2026-12-03

The corridor walker: a switch (button or C) that keeps the hero walking while there is
exactly one way on, not counting the way back, so corridors and single corners take no key
presses. The rule shows in the side panel as Simulated Python. Reflex moves are logged as
`auto:`, animated, free of key presses, and repeated by the bear. Off by default, so E1
plays as before. Question for its playtest: does saving key presses make her want more
rules?

## E3, the owner chose all three, 2026-12-03

Built in order A, B, C, one experiment per step. A is built: a small rules engine where
each rule is "if condition: action", run top to bottom each step, a move ending the step.
The starter rules are "leads nowhere: chalk it", "one way on: take it", "dead end: turn
back". Together they seal a dead branch: the hero chalks the dead end, turns back, chalks
each branch tile on the way out, and stops at the junction. Order matters (turning back
first leaves no chalk), which C lets her discover. All rules start off, so a new game
plays by hand.

B is built: at the exit, a map editor lists the route with each line's end tile and
draws it on the maze. A stretch can be cut only when the hero ends it on the tile where it
started, so a cut never breaks the route: a detour into a dead end and back, or a single
bump (which costs the bear two). Undo, then "Give the map to the bear". The score keeps
the real key presses.

C is built: "Edit rules" turns the rule panel into a builder filling the right-hand column.
Each rule has a condition menu and an action menu (any pairing allowed, so odd rules can
be tried), with Up, Down and Delete; "+ Add rule" adds one. The Simulated Python updates
as she edits. Play mode keeps the compact switches, so the log stays big while playing.

## E3 and the rule cards, the owner's play, 2026-12-04

The owner played the build with rule cards and raised six points. The code facts beside
each were checked in `game/src/` the same day.

1. **The X marks confuse.** With rule 1 ("leads nowhere: chalk it") off, Up onto a chalked
   tile bounced back down. Cause: the rules run after every hand move
   (`logic/manual_play.gd`, `try_move`), and rule 3 ("dead end: turn back") treats chalk as
   a wall. Switching rule 1 off stops new marks; old marks stay and other rules read them.
2. **The Code view is not real Python.** `if only_one_way_on(): take_that_way()` hides two
   things: Go repeats the rules until none moves the hero (up to 500 steps), and a move
   ends the pass. The owner wants it to be actual Python, with proper definitions.
3. **The C key** switches rule 2, the same as key 2. A leftover from E2's single walker.
4. **Go and loops.** The owner's view: one Go is one step in the control flow, "if this,
   then this". Repeating automatically is a separate thing, a loop, to be introduced on
   purpose with its own picture or symbol. Rule 2 should become a loop rather than an if.
5. **Scoring.** Editing the route before the hand-over is free, which is unfair. Ideas:
   pay points to edit; earn points when the bear walks; lose them for bumps and for steps
   over the best route. Games need winning and rewards, perhaps accumulated.
6. **Rule order is invisible.** A fourth rule "one way on: turn back" never fires, because
   rule 2 has the same condition and its move ends the pass. The game should show which
   rule fires on each Go. The action log lists moves, not rules; whether rules belong in it
   is open (they do not matter to the bear today, maybe later).

Points 1, 2, 4 and 6 are one question, the execution model: when rules run, how often, and
what the screen shows. `/design` takes it first; point 5 is a later `/design`; point 3 is a
small build.

Decided the same day: Go runs the rules once and hand moves run none (`ADR-0013`); by
default every rule runs in order as a plain `if` (`ADR-0014`). The owner on the second:
all three ways of combining rules (plain `if`s, end turn, first match) are valid code, to
be earned stage by stage, and capabilities arrive step by step; the default is the most
natural one for a layman.

Later the same day the owner asked that Space presses queue ("press space 10 times, it
performs 10 steps"), that the queue be visible, and that it be cancelled once a pass
fires nothing, "so you're back to manual". Built in block 4.1l, cancelling when a pass
changes nothing. The owner then named the queue a global `for` loop, with a global
`while` to come, special because it controls the switch between automatic and manual.
Recorded as an open design question (`_meta/plans/bootstrap.md`, Open decisions).

## Scoring and rewards, 2026-12-08

Block 4.1o, from the owner's point 5 above; decided in `ADR-0033` (taken on recommendation,
owner to review). The bear's cost is its moves, bumps at `bump_cost`, and now each detour
she cut at `cut_cost`. Stars stay the grade, so only a clean walk earns 3. Each maze's stars
become honey jars added to a total on the device; the win screen shows the cost line by line
and the jars. Nothing spends them yet. Playtest questions: does she try for 3 stars, and
does the total matter to her?
