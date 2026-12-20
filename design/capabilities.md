---
title: Capabilities catalogue, everything the hero could sense, do, remember and use
type: design
status: draft (block 4.16), revised after the design review of 2026-12-19; every teaching claim is a hypothesis until play (core-rule 11)
date_added: 2026-12-19
source: the owner's brief of 2026-12-19; four research passes the same day (maze-solving methods, programming games and concept frameworks, teaching chance, puzzle-world elements); design/concept.md, design/vision.md, design/research-notes.md; Codex review in _meta/audits/design-batch-review-2026-12-19-b/
---

# Capabilities catalogue

The owner, 2026-12-19: an exhaustive and creative search of what the hero could have, in
three groups: the **when** (what it senses), the **do** (what it does), and the special
things (looking ahead, breadcrumbs, random choice). The basics come first; doors, traps,
enemies, tools and magic come later but are listed now. Each capability will get a price
later (the owner's idea); this file gives the cost to build, not the price in the game.

This is a catalogue to choose from, not a plan. What is chosen becomes a decision record
and plan blocks. Where it meets her is the teaching ladder (block 4.1x). Memory and data
structures, and exploring in the dark, get their own `/design` (block 4.20, done 2026-12-20:
`design/exploring-in-the-dark.md`).

## How to read an entry

- **Id** for reference: B body, W when, D do, K keeping (memory), R random, L looking
  ahead, S structures, X execution, E world elements.
- **In her words**: how the card or button would say it. **Code**: the `hero.` call in
  the Code view (`ADR-0018`).
- **Unlocks**: what she can solve with it that she could not before.
- **Teaches**: the programming idea, in Brennan and Resnick's terms (sequences, loops,
  events, parallelism, conditionals, operators, data;
  [paper](https://scratched.gse.harvard.edu/ct/files/AERA2012.pdf)). Whether she learns
  it is for play to show.
- **Needs**: other entries that must exist first.
- **Build**: **S** a new yes/no condition or a no-argument action inside today's rule
  engine; **M** new state, a new view, or a card that takes a value (today's cards take
  none: `Rule.to_python` writes `hero.name()`); **L** a new subsystem (a map, objects in
  the world, a clock, generator changes). Every entry also costs a card picture in each
  view, a method in both hero libraries (`ADR-0031`) and tests that the two agree.

## Today

Three conditions, **W1** one way on, **W2** dead end, **W3** leads nowhere; three actions,
**D1** take it, **D2** turn back, **D3** chalk it; and the structures **S1** plain `if`s in
order, **S2** otherwise (`elif`), **S3** Repeat ×N, **S4** repeat until stuck (`while`,
with a round limit, `ADR-0024`; 500 since block 4.28, per block since `ADR-0044`). The rules sense only the four tiles next to the
hero and the tile it came from (`ADR-0011`, `ADR-0030`) and never name a compass
direction. The hero has a facing in the core (`ManualPlay.get_facing`, `ADR-0010`), which
no rule reads; moves are absolute, with no turn-and-forward (`ADR-0010`).

Two facts the catalogue builds on:

- **Reaching the exit ends the pass** before later rules run (`ADR-0014`), so no rule can
  act on the exit tile itself.
- **"Repeat until stuck" stops when a pass moves nothing and marks nothing**
  (`ManualPlay`: moves plus marks). Any action that changes something else (a turn, a
  wait, an erased mark, an item) needs that rule widened first: entry **X1**. *(Widened
  for turns by block 4.25, `ADR-0042`: a turn is progress, a bump is not.)*

## Solving methods and what they need

Maze-solving methods compared by what they assume, what the hero must do and remember,
and what they promise
([Wikipedia, maze-solving algorithms](https://en.wikipedia.org/wiki/Maze-solving_algorithm)).
Walking methods run inside the maze; planning methods work on a map, either known from the
start or built while exploring, and are shortest only on the map they know. They are
not one ladder of guarantees: each answers a different question. Which order she meets
them in is the teaching ladder's question.

| Method | Kind | Assumes | Must sense and do | Must remember | Promises |
|---|---|---|---|---|---|
| Random walk | walking | — | crossroads (W4), pick a way (D13) | nothing | none within a round limit; it may wander far longer than the limit |
| Wall following | walking | walls all joined to the outside | wall ahead, left (W5, W6), step, turn (D4, D5), facing (B1) | nothing | reaches an exit on the outer wall; fails round islands and on a goal inside a loop |
| Sealing dead ends with chalk | walking | a perfect maze | today's set, in the right order | a mark per tile | seals each dead branch the hero walks into; at a crossroads every current condition is false, so it needs a separate choice (W4 with D6 or D13); loops defeat it |
| Pledge | walking | an exit on the outer wall | as wall following, plus a preferred heading (B2) | a turn count that must return to zero (K4 with a "zero?" test) | escapes islands to an outer exit; not a goal inside |
| Tarry | walking | — | which passage it came in by, which passages are used; take an unused one (D7), and when none is left, leave by the way it first came in | per crossroads: the first way in, and used passages (K3) | with those rules, visits every passage, each at most twice; not the shortest |
| Trémaux | walking | — | marks on each passage entrance, counted (K3); its selection rules: take an unmarked passage, turn back on reaching a marked crossroads by a new passage, never take a passage marked twice | 0, 1 or 2 marks per passage | with those rules, finds the goal in any maze; not the shortest |
| Depth first with a thread | walking | — | "been here" (W8), go back along the thread (D16) | a stack of the way back (K5) and a visited mark | reaches the goal; the visited mark is what stops loops |
| Flood fill | planning, or exploring then planning | a map, known or found while walking | write and read numbers (K6), the map (K7) | a number per tile | the shortest route on the map it knows; an unseen shortcut can change it |
| Breadth first | planning | a known map | — | the map and a queue (K7, K8) | the shortest route |

Real maze robots (micromouse) sense walls ahead, left and right, keep a map of walls found,
explore, then run a route; competitors may explore more than once and pick a route that is
faster rather than shortest
([Wikipedia](https://en.wikipedia.org/wiki/Micromouse);
[a builder's account](https://micromouseonline.com/2015/11/21/all-japan-micromouse-2015-qualifiers/)).

## B: the hero's body

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| B1 | The hero faces a way; an arrow shows it | `hero.facing` | Left and right make sense | State the hero carries | reopens `ADR-0010` (start facing, a blocked step, do arrow keys stay absolute); X1 | M |
| B2 | A compass, and a home direction | `hero.facing_home()` | Pledge's preferred heading; signs that say "go north" | Absolute versus relative | B1 | S |

## W: when, what the hero senses

All W entries answer yes or no. Sensors that return a number or a direction are in L and
need comparison cards (S8) before a rule can use them.

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| W1 | Only one way on | `only_one_way_on()` | Corridors | Conditionals | exists | — |
| W2 | Dead end | `dead_end()` | Turning round | Conditionals | exists | — |
| W3 | Leads nowhere | `leads_nowhere()` | Sealing branches | Conditionals | exists | — |
| W4 | A crossroads: two or more ways on | `at_crossroads()` | Choosing at a fork; random walking | Conditionals | — | S |
| W5 | Wall ahead / open ahead | `wall_ahead()` | Walking straight to a wall | Relative sensing (Karel's `front_is_clear`, [Karel](https://en.wikipedia.org/wiki/Karel_(programming_language))) | B1 | S |
| W6 | Wall on my left / right | `wall_left()` | Wall following | Relative sensing | B1 | S |
| W7 | Is there chalk here? | `is_chalked_here()` (not `chalk_here()`, which writes) | Rules that act on a mark under the hero (rub it out, step off) | Data read back | D3 | S |
| W8 | I was here before (a crumb from an earlier visit) | `been_here()` | Noticing a loop | Memory of the past | K1; reads visits before this arrival | S |
| W9 | An unused passage leads off here | `unused_way()` | Preferring new ground (Tarry, Trémaux) | Data per passage | K3, not K1: a tile can be visited while one of its passages is unused | S |
| W10 | The exit is next to me | `exit_next_to_me()` | Stepping out on purpose, with D14 | Conditionals | — (a rule on the exit tile itself never runs) | S |
| W11 | I just bumped | `bumped()` | Walking by touch | Events | X1 (a bump changes nothing today) | S |
| W12 | Chalk ahead / left / right | `chalk_ahead()` | Rules that read marks, not just avoid them | Data read back | B1, D3 | S |
| W13 | The note says X (the last sign read) | `note_says("left")` | Following signs (`design/requirements.md`, R20) | Comparing stored data | K10 | M |
| W14 | An arrow on the floor points ahead / left / right | `arrow_ahead()` | Following its own arrows home | Data with a direction | D12, B1 | S |

### Looking ahead (the lamp family)

The owner's question: how many ways are there to look forward? Today the rules see one
tile; the lamp (`ADR-0038`) only limits what the player sees. Each entry gives the hero
more sight, which revisits `ADR-0011`. The working rule for all of them until a build
decides otherwise: they look along open tiles only, stop at walls and the maze's edge, and
answer "no" (or "nothing") when what they look for is not in reach. L4 looks along the
hero's row and column only.

| Id | In her words | Code | Returns | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|---|
| L1 | Look ahead: is it a dead end within 3 steps? | `dead_end_within(3)` | yes/no | Spotting a dead end before walking in | Parameters | B1, a number on a card | M |
| L2 | Look down the hallway: does it end in a dead end? | `hallway_dead_ends()` | yes/no | Skipping whole dead corridors | A loop hidden in a sensor | B1 | S |
| L3 | Peek round the corner | `peek_left_dead_ends()` | yes/no | Choosing a turn by what lies past it | Nested looking | B1, L2 | M |
| L4 | Can I see the exit from here (a straight line, no wall between)? | `see_exit()` | yes/no | Running for the exit in sight | Conditionals on far things | — | S |
| L5 | Is this way warmer (closer to the exit as the crow flies)? | `warmer_ahead()` | yes/no | Greedy walking, and its failure in dead ends | Heuristics, and why they fail | B1 | S |
| L6 | How many ways at the next crossroads | `ways_at_next()` | a number | Avoiding busy junctions | Operators | L2, S8 | M |
| L7 | Send the pet ahead: it walks and comes back | `send_pet()` | nothing to read: it walks up to 5 steps, lights the tiles next to each, so it can make known one tile beyond its last step; all of it joins the hero's map (`ADR-0048`); a report she reads needs S8 first | Knowing far without walking | A call with a side effect: it changes the shared map (`ADR-0048`) | L2; the helper is a pet that walks one way and comes back, and what it lights joins the hero's map (`ADR-0048`, `ADR-0047`) | L |
| L8 | Echo: how far to the wall ahead | `echo()` | a number | Measuring corridors | Numbers as data | B1, S8 | M |
| L9 | A bigger lamp, found or bought | — | — | Each L sensor reaches further | Parameters, resources | E9 | M |

Creative variants: a bat that "sees" by echo (L8); a firefly scout (L7) she can watch;
a smell from the exit that grows stronger (L5 as a story); a lantern that runs out (L9
with a cost).

## D: do, what the hero does

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| D1 | Take it (the one way on) | `take_that_way()` | Corridors | Sequences | exists | — |
| D2 | Turn back | `turn_back()` | Dead ends | Sequences | exists | — |
| D3 | Chalk it | `chalk_here()` | Sealing branches | Data written | exists | — |
| D4 | Step forward | `step()` | Straight walking with W5 | Sequences | B1 | S |
| D5 | Turn left / turn right | `turn_left()` | Wall following | Relative moves | B1, X1 | S |
| D6 | Go left / straight / right at a crossroads | `go_left()` | Fixed preferences ("always right") | Conditionals plus action | B1, W4 | S |
| D7 | Take an unused passage | `take_unused_way()` | Tarry and Trémaux without counting by hand | Choosing by data | W9, K3 | S |
| D8 | Take the warmer way | `take_warmer_way()` | Greedy walking | Heuristics | L5 | S |
| D9 | Wait one turn | `wait()` | Timing, once things move | Events and time | X1, X2 | S |
| D10 | Stop here | `stop()` | Ending a loop on purpose | Control | X1 | S |
| D11 | Rub out the chalk here | `erase_chalk()` | Undoing a wrong seal | Data changed | D3, W7, X1 | S |
| D12 | Draw an arrow on the floor | `mark_arrow()` | Signs for the way back, for the bear | Data with a direction | B1 | M |
| D13 | Pick a way at random | `pick_a_way()` | Random walking; escaping a rule that always picks the same | Randomness | W4, R | M |
| D14 | Step to the exit | `step_to_exit()` | Leaving when the exit is next to a crossroads, where "take it" does nothing | Sequences | W10 | S |
| D15 | Read the sign here | `read_sign()` | Keeping what a sign says in the note (K10) | Data read | E17 | M |
| D16 | Go back along the thread | `follow_thread_back()` | Winding the thread: the last stored way, reversed, then removed | A stack, popped | K5 | M |

## K: keeping, how the hero remembers

Memory is where the game's later depth lies (the owner, 2026-12-19). The catalogue lists
the kinds; how each looks and which everyday thing it is belongs to block 4.20.

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| K1 | Breadcrumbs: every tile walked gets a crumb | `hero.crumbs` | Seeing where it has been; W8 | Data, written automatically | — | M: kept in the core, drawn on the board |
| K2 | Coloured chalk, each colour with its own shape | `chalk_here("star")` | Marks that mean different things | Parameters; categories | D3; colour never alone (`design/visual-language.md`) | M |
| K3 | Marks on passages, counted 0, 1, 2 | `marks_on(way)` | Tarry, Trémaux; loops solved for sure | Counters; data per place | D3 | M: marks between tiles, not on them |
| K4 | A turn counter, and "is it zero?" | `turns`, `turns_zero()` | Pledge | A variable that goes up and down | B1, D5, S8 | M |
| K5 | Ariadne's thread: lay it going forward, wind it going back | `thread` | Depth first with a way home | A stack | W8 to stop loops; D16 to wind it (D2 only reverses the last step) | M |
| K6 | Write a number on a tile, read the next one | `write(3)` | Flood fill by hand | Data on a map | S8 | M |
| K7 | A notebook map of what it has seen | `map` | Planning; flood fill; the shortest route | A dictionary | L sensors help | L |
| K8 | A to-do list of places to look | `queue` | Breadth first | A queue | K7 | L |
| K9 | A backpack (one slot, then more) | `bag` | Keys and items | Variables she can hold (`design/vision.md`) | X1 | M |
| K10 | A note the hero carries (the last sign read) | `note` | Signs that steer later | A stored value | D15 writes it | M |
| K11 | A tally she can add to, subtract from and compare | `count += 1`, `count >= 3` | Gems, steps, rounds | Assignment, operators | S8 | M |

A note on chalk (block 4.15): today a mark is one bit per tile, so it cannot count, and a
tile is either chalked or not. Trémaux and Tarry need marks on passages (K3); breadcrumbs
(K1) show visited tiles and are not enough on their own.

## R: random choice

The owner's idea: a coin for two ways, a six-sided die for three (1-2, 3-4, 5-6), a
four-sided die for four, and other dice beyond. What the research found, and how far it
reaches:

- Many people, children included, assume every chance process is even ("equiprobability
  bias") ([Gauvrit and Morsanyi](https://pmc.ncbi.nlm.nih.gov/articles/PMC4310748/)); the
  belief that a die "remembers" is a familiar misconception, not measured there. That study
  also found some probability training made reasoning about short sequences worse, so no
  teaching cure is assumed here. No study found tests which device children read best.
- Device by device, the researcher's judgement: a coin is instant for two; a die for three
  needs a pairing rule she must learn; a four-sided die is hard to read in a flat 2D view;
  an equal spinner gives each way one slice for any count, and unequal slices later; a
  bag or a deck shows "each one once".

| Id | Option | For | Against | Build |
|---|---|---|---|---|
| R1 | Coin for two ways, an equal spinner for three or more, each slice marked with its way's arrow | One rule for any count | Leaves out the owner's dice | M |
| R2 | The owner's dice: coin, d6 in pairs, d4, then others | Familiar objects; the owner's idea | A pairing rule; d4 hard to read; five ways has no die | M, plus one animation per die |
| R3 | R1 first, dice as a later unlock ("a dice charm") | One rule first, dice kept for later | Two systems | M then M |
| R4 | Draw a card from a small deck, one card per way | Any count; "each once" later | Slower; even chances less visible | M |

Whichever option, the core must:

- Number the ways in one fixed order shared by the game and both Python libraries. Today
  they differ: the game orders up, right, down, left (`MazeGenerator.DIRECTIONS`); the
  hero library up, down, left, right (`hero_body.py`). A seeded roll would then pick
  different ways.
- Draw from a seeded generator that both sides reproduce, restart from the same seed on
  "Play again", and keep each roll in the run's events (core-rule 9). A test runs the same
  program in both and checks the same moves.
- Keep the animation as drawing only.

Questions for play, not settled: can she tell a spinner is fair? Does she expect the coin
to "remember"? Later, "the same seed gives the same rolls" can itself be a lesson.

## S: structures, how rules combine

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| S1 | Rules run in order, each a plain `if` | `if` | Everything above | Sequences, conditionals | exists | — |
| S2 | Otherwise | `elif` | One rule per chain | Conditionals | exists | — |
| S3 | Repeat ×N | `for` | Long walks in one Go | Loops | exists | — |
| S4 | Repeat until nothing changes | `while` | Walking until stuck | Loops | exists | — |
| S5 | Always: a rule with no condition, run every pass even after another rule acted | a bare action | A default move | Sequences | — | S |
| S16 | Last otherwise: runs only when nothing earlier in its chain did | `else` (only after an `if` or `elif` chain) | A default move when nothing else fits | Conditionals | S2 | S |
| S6 | Several actions under one condition | an indented body | Turn left, then step, after one check | Sequences inside conditionals | X1 | M |
| S7 | Not / and / or on conditions | `not`, `and` | Precise rules | Operators | — | M |
| S8 | Compare a number: less than, equal, at least | `<`, `==`, `>=` | Using L6, L8, K4, K11 | Operators | a number on a card | M |
| S9 | A trick: a named list of rules she can call (a spellbook) | `def` | Reuse; shorter programs | Abstraction (Robot Turtles' Function Frog rewards fewer cards; Lightbot limits program space) | — | L |
| S10 | A trick with a number ("look 3") | parameters | One trick, many uses | Parameters | S9 | M |
| S11 | End early: a trick (`return`), this pass (`continue`, the "end turn" of `ADR-0022`), or the whole loop (`break`) | `return`, `continue`, `break` | Stopping early | Control flow | S9 for `return`; which ones she gets must be decided (`ADR-0021`: one Go runs the whole program once) | M |
| S12 | When something happens (a bump, a crossroads, a key found) | events | Reactions without checking every step | Events | W11, X1 | M |
| S13 | A card limit for a level | — | A reason to use tricks (whether she wants them is for play) | Abstraction by need | — | S |
| S14 | Two walkers with the same rules (the bear helps) | — | Splitting the search | Parallelism (7 Billion Humans) | X2 | L |
| S15 | Repeat round one action; loops inside loops | — | Fine control | Loops | reopens one loop card at a time (`ADR-0024`) | M |

## X: execution, what changes when the hero can do more

Not cards she uses, but rules of the game that several entries need first.

| Id | What | Needed by | Build |
|---|---|---|---|
| X1 | What counts as progress. Today two checks use moves plus marks: "repeat until stuck" ends after a pass that changed nothing, and the Go queue drops the waiting Gos after a whole Go that changed nothing (`game_root` totals across the Go). Turns, waits, erased marks and items must count in both, or a working program stops early. The loop, the queue, the log strip and the Python check change together | B1, D5, D9, D10, D11, K9, S6, S12, W11 | M |
| X2 | A turn counter in the core: the only clock. Every action advances it; moving things (spikes, patrols, walls) act on it, never on frame time or playback speed (core-rule 9) | D9, E6, E7, E8, E15, S14 | L |
| X3 | World state in replay and route editing: when the world changes (a key taken, a door opened), the bear's walk must replay it, and a Cut that removes a needed detour must be refused | every E entry that changes the world | L |

## E: world elements, for later

From the research on puzzle and dungeon games. Each makes a programming idea needed.

| Id | Element | The hero needs | Makes needed | Needs | Build |
|---|---|---|---|---|---|
| E1 | Key and locked door | pick up, the bag (K9), "have key?" | State, "if I have" | X3 | L |
| E2 | Keys and doors that match by shape (and colour) | matching | Variables, parameters | E1 | M |
| E3 | A button that opens a far door | press; the effect is out of sight | Cause and effect, events | X3 | L |
| E4 | A plate active only while something stands on it | wait, a block | Lasting versus passing state | X2, E16 | L |
| E5 | A switch that flips | "is it on?" | Booleans | X3 | M |
| E6 | Spikes on a timer | wait (D9), count turns | Timing, counters | X2 | L |
| E7 | An enemy on a fixed patrol | see it, wait | Prediction | X2 | L |
| E8 | An enemy that follows | flee, priorities | Rule order under pressure | X2 | L |
| E9 | Tools: pickaxe, bridge, boat, a bigger lamp | use an item | Preconditions | K9, X3 | L |
| E10 | Collect N gems before the exit opens | a tally (K11) | Counters, comparison | K11, X3 | M |
| E11 | Magic: swap, push, freeze, with charges | a new action with a cost | Resources, parameters | K11 | M each |
| E12 | Terrain: water, ice, mud | sense terrain | Rules over categories | — | M |
| E13 | One-way doors | look ahead | Irreversibility | L sensors | M |
| E14 | Teleporters | sense a portal | Mapping input to output | — | M |
| E15 | Walls that move on the turn counter | wait, time | Time in conditions | X2 | L |
| E16 | Push blocks | push, plan | Side effects, stuck states | X3 | L |
| E17 | Signs that say which way | read it (D15), keep it (K10), compare (W13) | Reading data (`design/vision.md`) | — | L |
| E18 | Floors joined by ladders | climb | — (block 4.17) | 4.17 | L |

Generators can stay solvable with lock and key: plan the needs as a graph, place each key
where it can be reached before its door, and check by walking from the start with a
growing bag
([Boris the Brave](https://www.boristhebrave.com/2021/02/27/lock-and-key-dungeons);
[cyclic generation in Unexplored](https://gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation-)).
That check holds for keys that are kept, not used up; used-up keys and one-way doors need
a search over states.

Creative ideas from the research (the researchers' own, untested): a sleeping dragon that
wakes on every third turn (counting); a door that opens only for a chalk pattern the hero
left earlier (memory as a key); an echo tile that repeats her last moves (a stored trick);
twin plates that need a block on one (an object as stored state).

## Creative ideas for the basics

Mechanics from other games that make a basic idea visible (programming-games research):

- **The rule that fired, lit up**: the game already shows each card's yes or no as the
  pointer passes (`ADR-0015`); the research credits gambit and robot games with the same
  idea (not checked).
- **A card limit** for a level, which may make her want a trick (S13). Question for play:
  does she ask for a trick when space runs out?
- **A hand that holds one thing**, as in Human Resource Machine: a backpack slot she can
  see (K9).
- **"Bug!"**: Robot Turtles lets a child undo the last card; here, a one-press undo of the
  last rule edit.
- **Act it out first**: Code.org teaches conditionals with paper cards before the screen;
  the parent can play the hero with real cards.

## Coverage against the frameworks

Brennan and Resnick's seven concepts, and three CSTA level 1B standards (grades 3 to 5,
[standards](https://csteachers.org/wp-content/uploads/2025/03/csta-k-12-computer-science-standards-revised.pdf):
1B-AP-09 variables that store and modify data; 1B-AP-10 sequences, events, loops and
conditionals; 1B-AP-11 decomposition). "Engine" means the game does it for her; "she
programs" means a card lets her do it herself.

| Concept | Today, she programs | Engine only today | From this catalogue, she programs |
|---|---|---|---|
| Sequences | S1 | — | D4, D5, S5, S6 |
| Loops | S3, S4 | — | S15 |
| Conditionals | W1 to W3, S2 | — | W4 to W14, L1 to L5, S7, S16 |
| Events | — | — | W11, S12 |
| Parallelism | — | — | S14 |
| Operators | — | counting ways | S7, S8 |
| Data, store and modify (1B-AP-09) | D3 writes one bit; rules read it only as a wall | the route, the log, breadcrumbs (K1 is written for her) | reads: W7, W8, W9, W13; writes and changes: K2, K3, K6, K11, D11, D15 |
| Decomposition (1B-AP-11) | — | — | S9, S10 |

Gaps today: events, parallelism, operators, decomposition, and data she can read on
purpose.

## Recommended first slice

The owner named three as needed early: looking ahead, breadcrumbs and random choice. The
review showed what each needs first.

1. **Random choice at a crossroads: W4 with D13 and R1**, plus one shared way order and
   seeded draws in both libraries. Today no condition holds at a fork, so the hero stands
   and waits; with this rule it moves on. It promises no exit within the round limit.
   Build M.
2. **Breadcrumbs: K1 with W8**, drawn on the board. The first memory she can see beyond
   chalk; enough to notice a loop, not to solve one (K3 does that). Build M.
3. **The exit next to me: W10 with D14.** Senses the exit beside a crossroads and steps
   onto it. Build S.
4. **Facing and turns: B1, W5, W6, D4, D5** with X1, once `ADR-0010` is reopened. Opens
   wall following, and gives looking ahead a direction. Build M.
5. **Looking ahead: L2, then L1**, reading the hero's map (`ADR-0047`, block 4.26). Build
   S, then M.

Each goes into the lab first as an owner prototype, like the maze tools.

## Open decisions for the owner

1. Which first slice, and in what order (above). Answered by the owner, 2026-12-19
   (`ADR-0040`, point 1).
2. Random choice: R1, R2, R3 or R4. Answered by the owner, 2026-12-19: R3 (`ADR-0040`,
   point 2).
3. Looking ahead: does the hero keep seeing only its neighbours (`ADR-0011`), or may some
   cards see further? Linked: the lamp as the normal mode (block 4.20). Answered 2026-12-20,
   in two parts: the lamp as the normal mode by the owner (`ADR-0046`); cards read the
   hero's map, which is what the lamp has shown, taken on recommendation (`ADR-0047`).
4. Facing: does the hero get a visible facing and turns (reopening `ADR-0010`), and do the
   cards switch from "ways on" to "left, ahead, right", or carry both? Answered by the owner,
   2026-12-19: facing yes, both kinds of card (`ADR-0040`, point 4; built in `ADR-0042`).
5. Prices: one currency for all capabilities, or a different cost per kind (later).
