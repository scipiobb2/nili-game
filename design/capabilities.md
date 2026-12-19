---
title: Capabilities catalogue, everything the hero could sense, do, remember and use
type: design
status: draft (block 4.16); every teaching claim is a hypothesis until play (core-rule 11)
date_added: 2026-12-19
source: the owner's brief of 2026-12-19; four research passes the same day (maze-solving methods, programming games and concept frameworks, teaching chance, puzzle-world elements); design/concept.md, design/vision.md, design/research-notes.md
---

# Capabilities catalogue

The owner, 2026-12-19: an exhaustive and creative search of what the hero could have, in
three groups: the **when** (what it senses), the **do** (what it does), and the special
things (looking ahead, breadcrumbs, random choice). The basics come first; doors, traps,
enemies, tools and magic come later but are listed now. Each capability will get a price
later (the owner's idea); this file gives the cost to build, not the price in the game.

This is a catalogue to choose from, not a plan. What is chosen becomes a decision record
and plan blocks. Where it meets her is the teaching ladder (block 4.1x).

## How to read an entry

- **Id** for reference: B body, W when, D do, K keeping (memory), R random, L looking
  ahead, S structures, E world elements.
- **In her words**: how the card or button would say it. **Code**: the `hero.` call in
  the Code view (`ADR-0018`).
- **Unlocks**: what she can solve with it that she could not before.
- **Teaches**: the programming idea, in the terms of Brennan and Resnick's concepts
  (sequences, loops, events, parallelism, conditionals, operators, data;
  [paper](https://scratched.gse.harvard.edu/ct/files/AERA2012.pdf)).
- **Needs**: other entries that must exist first.
- **Build**: **S** a new condition or action inside today's rule engine (card picture,
  Python line, hero library method, tests); **M** new state or a new view (a stored value,
  an animation, a layer on the board); **L** a new subsystem (a map, objects in the world,
  generator changes). Every entry also costs a card picture in each view and a method in
  the hero's Python library (`ADR-0031`).

## Today

Three conditions, **W1** one way on, **W2** dead end, **W3** leads nowhere; three actions,
**D1** take it, **D2** turn back, **D3** chalk it; and the structures **S1** plain `if`s in
order, **S2** otherwise (`elif`), **S3** Repeat ×N, **S4** repeat until stuck (`while`).
The rules sense only the four tiles next to the hero and the tile it came from
(`ADR-0011`, `ADR-0030`), and they never name a compass direction. The hero has a facing
in the core (`ManualPlay.get_facing`), which no rule reads yet.

## The ladder the research found

Maze-solving methods line up by how much the hero must remember
([Wikipedia, maze-solving algorithms](https://en.wikipedia.org/wiki/Maze-solving_algorithm)).
Each rung fixes the failure of the one before, which is the kind of need that makes a new
card wanted rather than taught (`design/vision.md`, tedium is the motivation).

| Rung | Method | Remembers | Fails on | New entries it needs |
|---|---|---|---|---|
| 1 | Random walk ("random mouse") | nothing | nothing, but it is slow | R1 |
| 2 | Wall following (keep a hand on the wall) | nothing | loops round the goal, islands | B1, W5, W6, D5 |
| 3 | Sealing dead ends with chalk | a mark per tile | loops | today's set |
| 4 | Pledge (wall following plus a turn count) | one number | a goal inside the maze | K4 |
| 5 | Trémaux (marks on each passage, counted) | a count per passage | nothing; not the shortest | K3 |
| 6 | Ariadne's thread (depth first, a stack) | a path back | nothing; not the shortest | K5 |
| 7 | Flood fill (number tiles by distance) | a map with numbers | nothing; finds the shortest | K6, K7 |
| 8 | Breadth-first planning | a map and a queue | nothing; a planner, not a walker | K7, K8 |

Real maze robots (micromouse) sense the walls ahead, left and right, keep a map of walls
found, explore once, then run the shortest route
([Wikipedia, micromouse](https://en.wikipedia.org/wiki/Micromouse)).

## B: the hero's body

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| B1 | The hero faces a way; an arrow shows it | `hero.facing` | Left and right make sense | State the hero carries | — | M: the core has it; show it and keep it through rules |
| B2 | A compass on the hero | `hero.facing_north()` | Pledge's "home direction"; signs that say "go north" | Absolute versus relative | B1 | S |

## W: when, what the hero senses

### Here, on its own tile and the tiles next to it

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| W1 | Only one way on | `only_one_way_on()` | Corridors | Conditionals | exists | — |
| W2 | Dead end | `dead_end()` | Turning round | Conditionals | exists | — |
| W3 | Leads nowhere | `leads_nowhere()` | Sealing branches | Conditionals | exists | — |
| W4 | A crossroads (two or more ways on) | `at_junction()` | Choosing at junctions; R1 | Conditionals; the complement of W1 | — | S |
| W5 | Wall ahead / open ahead | `wall_ahead()` | Walking straight until a wall | Relative sensing (Karel's `front_is_clear`, [Karel](https://en.wikipedia.org/wiki/Karel_(programming_language))) | B1 | S |
| W6 | Wall on my left / right | `wall_left()` | Wall following | Relative sensing | B1 | S |
| W7 | Chalk ahead / left / right | `chalk_ahead()` | Rules that read marks, not just avoid them | Data read back | B1, D3 | S |
| W8 | I have been here (a breadcrumb under me) | `been_here()` | Noticing a loop | Data; memory of the past | K1 | S |
| W9 | A way I have not walked yet | `new_way_ahead()` | Preferring new ground (Tarry's rule) | Data; choosing by state | K1 or K3 | S |
| W10 | On the exit | `at_goal()` | Stopping on purpose | Conditionals | — | S |
| W11 | I just bumped | `bumped()` | Blind walking by touch | Events | — | S |

### Looking ahead (the lamp family)

The owner's question: how many ways are there to look forward? Today the rules see one
tile; the lamp (`ADR-0038`) only limits what the player sees. These give the hero more
sight, which revisits `ADR-0011` (the hero sees only its neighbours) for each one.

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| L1 | Look N steps ahead | `look(2)` | Spotting a dead end before walking in | Parameters | B1 | S |
| L2 | Look down the hallway (to its end) | `hallway_ends_in_dead_end()` | Skipping whole dead corridors | Loops hidden in a sensor | B1 | S |
| L3 | Peek round the corner | `peek_left()` | Choosing a turn by what lies past it | Nested looking | B1, L1 | M |
| L4 | Can I see the exit from here (straight line)? | `see_goal()` | Running for the goal when in sight | Conditionals on far things | — | S |
| L5 | Which way is warmer (closer to the exit as the crow flies)? | `warmer_way()` | Greedy walking; and its failure in dead ends | Heuristics, and why they fail | — | S |
| L6 | Count the ways at the next crossroads | `ways_at_next()` | Avoiding busy junctions | Operators (counting) | L2 | M |
| L7 | Send a scout that walks ahead and reports | `scout(5)` | Knowing far without walking | Functions that return a value | L1 | M |
| L8 | Echo: a ping returns the distance to the wall | `echo()` | Measuring corridors | Numbers as data | B1 | S |
| L9 | A bigger lamp (as an item) | — | Each L-sensor reaches further | Parameters; resources | E-items | M |

Creative variants: a bat that "sees" by echo (L8); a firefly scout (L7) she can watch;
a smell trail from the exit that grows stronger (L5 as a story); a lantern that runs out
(L9 with a cost).

## D: do, what the hero does

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| D1 | Take it (the one way on) | `take_that_way()` | Corridors | Sequences | exists | — |
| D2 | Turn back | `turn_back()` | Dead ends | Sequences | exists | — |
| D3 | Chalk it | `chalk_here()` | Sealing branches | Data written | exists | — |
| D4 | Step forward | `step()` | Straight walking with W5 | Sequences | B1 | S |
| D5 | Turn left / turn right | `turn_left()` | Wall following | Sequences; relative moves | B1 | S |
| D6 | Go left / straight / right at a crossroads | `go_left()` | Fixed preferences ("always right") | Conditionals plus action | B1, W4 | S |
| D7 | Take a new way (never walked) | `take_new_way()` | Tarry and Trémaux without counting by hand | Choosing by data | W9 | S |
| D8 | Take the warmer way | `take_warmer_way()` | Greedy walking | Heuristics | L5 | S |
| D9 | Wait one step | `wait()` | Timing, once things move (E-traps, E-enemies) | Events and time | — | S |
| D10 | Stop here | `stop()` | Ending a loop on purpose | Control | — | S |
| D11 | Rub out the chalk here | `erase_chalk()` | Undoing a wrong seal | Data changed | D3 | S |
| D12 | Draw an arrow on the floor | `mark_arrow()` | Signs for the way back, for the bear | Data with a direction | B1 | M |
| D13 | Choose randomly | `pick_a_way()` | The random walk; escaping a stuck rule | Randomness | R1 | M |

## K: keeping, how the hero remembers

The research's ladder is a ladder of memory. Chalk is the first rung; the owner's
breadcrumbs are the next.

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| K1 | Breadcrumbs: every tile walked gets a crumb | `hero.crumbs` | Seeing where it has been; W8, W9 | Data, automatic | — | M: a layer on the board, kept in the core |
| K2 | Coloured chalk (two or three colours) | `chalk_here("red")` | Marks that mean different things | Parameters; categories | D3 | M |
| K3 | Count marks per passage (0, 1, 2) | `marks_on(way)` | Trémaux; loops solved for sure | Counters; data per place | D3 | M: marks between tiles, not on them |
| K4 | A turn counter (left adds one, right takes one) | `turns` | Pledge; islands solved | A variable that goes up and down | B1, D5 | M |
| K5 | Ariadne's thread: lay it going forward, wind it going back | `thread` | Depth-first search; always the way home | A stack | — | M |
| K6 | Write a number on a tile | `write(3)` | Flood fill by hand | Data on a map | — | M |
| K7 | A notebook map of what it has seen | `map` | Planning; flood fill; the shortest route | A dictionary | L1 helps | L |
| K8 | A to-do list of places to look | `queue` | Breadth-first search | A queue | K7 | L |
| K9 | A backpack (one slot, then more) | `bag` | Keys, items (E-world) | Variables you can hold (`design/vision.md`) | — | M |

A note on chalk (block 4.15): today a mark is one bit per tile, so it cannot count. Trémaux
needs a count on each passage (K3), which is why loops need more than chalk.

## R: random choice

The owner's idea: a coin for two ways, a six-sided die for three (1-2, 3-4, 5-6), a
four-sided die for four, and other dice beyond. What the research says:

- Children of 7 to 10 tend to assume every chance device is fair and even
  ([Gauvrit and Morsanyi](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4310748/)); the
  belief that a die "remembers" is common. Schools teach certain, likely and impossible
  first, then fair and unfair, then coin, dice and spinner experiments. Showing several
  results in a row is the usual cure for "it remembers" (the researcher's summary of
  common curricula, not checked against one).
- Scratch's "pick random" is how most children meet it first, mostly for fun effects
  ([Scratch forum](https://scratch.mit.edu/discuss/post/5815326)).
- The random walk solves any maze with no memory at all, slowly
  ([Wikipedia](https://en.wikipedia.org/wiki/Maze-solving_algorithm)).
- Device by device (the researcher's judgement, no study found): a coin is instant for
  two; a die for three needs a pairing rule she must learn; a four-sided die is hard to
  read in a flat 2D view; an equal spinner shows "one way, one equal slice" for any count
  and later bridges to unequal chances; a bag or a deck shows "each one once".

| Id | Option | For | Against |
|---|---|---|---|
| R1 | Coin for two ways, an equal spinner for three or more, each slice marked with its way | One rule for any count; fair by sight | Leaves out the owner's dice |
| R2 | The owner's dice: coin, d6 in pairs, d4, then others | Real objects, fun | A pairing rule; d4 hard to read; five ways has no die |
| R3 | R1 first, dice as a later unlock ("a dice charm") | Simple first, dice kept | Two systems to build |
| R4 | Draw a card from a small deck, one card per way | Any count; "each once" later | Slower; equal chance less visible |

Rules for any option: the roll comes from the game's seeded generator, so a replay rolls
the same (core-rule 9); the log keeps what was rolled; the animation is drawing only.
Later, "the same seed gives the same rolls" can itself be a lesson. Unequal slices
("likely") are a later rung.

## S: structures, how rules combine

| Id | In her words | Code | Unlocks | Teaches | Needs | Build |
|---|---|---|---|---|---|---|
| S1 | Rules run in order, each a plain `if` | `if` | Everything above | Sequences, conditionals | exists | — |
| S2 | Otherwise | `elif` | One rule per chain | Conditionals | exists | — |
| S3 | Repeat ×N | `for` | Long walks in one Go | Loops | exists | — |
| S4 | Repeat until nothing changes | `while` | Walking until stuck | Loops | exists | — |
| S5 | End turn | `return` | One action per Go | Control flow | functions | M (`ADR-0022`) |
| S6 | A trick: a named list of rules she can call (spellbook) | `def` | Reuse; short programs | Abstraction (Robot Turtles' Function Frog, Lightbot's procedures) | — | L |
| S7 | A trick with a number ("look 3") | parameters | One trick, many uses | Parameters | S6 | M |
| S8 | Not / and / or on conditions | `not`, `and` | Precise rules | Operators | — | M |
| S9 | When something happens (bump, reach a crossroads, find a key) | events | Reactions without polling | Events | W11 | M |
| S10 | A card budget: at most N cards | — | Wanting tricks (Lightbot) | Abstraction by need | — | S |
| S11 | Two heroes with the same rules (the bear helps) | — | Splitting the search | Parallelism (7 Billion Humans) | — | L |
| S12 | Repeat round one action, nested loops | — | Fine control | Loops | S3 | M |

## E: world elements, for later

From the research on puzzle and dungeon games. Each makes a programming idea needed.

| Id | Element | The hero needs | Makes needed |
|---|---|---|---|
| E1 | Key and locked door | pick up, bag (K9), "have key?" | State, "if I have" |
| E2 | Coloured keys and doors | matching | Variables, parameters |
| E3 | A button that opens a far door | press; the effect is out of sight | Cause and effect, events |
| E4 | A plate active only while pressed | wait, push a block onto it | Lasting versus passing state |
| E5 | A switch that flips | "is it on?" | Booleans |
| E6 | Spikes on a timer | wait (D9), count steps | Timing, counters |
| E7 | An enemy on a fixed patrol | see it, wait | Prediction |
| E8 | An enemy that follows | flee, priorities | Rule order under pressure |
| E9 | Tools: pickaxe, bridge, boat | use item | Preconditions |
| E10 | Collect N gems before the exit opens | a counter | Counters, comparison |
| E11 | Magic: swap, push, freeze, with charges | a new action with a cost | Resources, parameters |
| E12 | Terrain: water, ice, mud | sense terrain | Rules over categories |
| E13 | One-way doors | look ahead | Irreversibility |
| E14 | Teleporters | sense a portal | Mapping input to output |
| E15 | Walls that move on a clock | wait, time | Time in conditions |
| E16 | Push blocks | push, plan | Side effects, dead ends of state |
| E17 | Signs that say which way | read | Reading data (`design/vision.md`) |
| E18 | Floors joined by ladders | climb | (block 4.17) |

Generators can stay solvable with lock and key: plan the needs as a graph, place each key
where it can be reached before its door, and check by walking from the start with a
growing bag ([Boris the Brave on lock-and-key dungeons](https://www.boristhebrave.com/2021/02/27/lock-and-key-dungeons);
[cyclic generation in Unexplored](https://gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation-)).

Creative ideas from the research (the researchers' own, untested): a sleeping dragon that
wakes on every third step (counting); a door that opens only for a chalk pattern the hero
left earlier (memory as a key); an echo tile that repeats her last moves (a stored trick);
twin plates that need a block on one (an object as stored state).

## Creative ideas for the basics

Mechanics from other games that make a basic idea visible (programming-games research):

- **A live highlight of the rule that fired**, as Final Fantasy XII's gambits and
  Gladiabots show: the game already does this (`ADR-0015`).
- **A card budget** that makes her want a trick (Lightbot, Robot Turtles).
- **A hand that holds one thing**, as Human Resource Machine's worker does: a backpack
  slot she can see (K9).
- **"Bug!"**: Robot Turtles lets a child shout to undo the last card; here, a one-press
  undo of the last rule edit.
- **Act it out first**: Code.org teaches conditionals with paper cards before the screen;
  the parent can play the hero with real cards.

## Coverage against the frameworks

Brennan and Resnick's seven concepts, and CSTA level 1B (grades 3 to 5,
[standards](https://csteachers.org/wp-content/uploads/2025/03/csta-k-12-computer-science-standards-revised.pdf);
1B-AP-09 variables, 1B-AP-10 sequences, events, loops and conditionals, 1B-AP-11
decomposition, confirmed by the researcher's search; others not checked):

| Concept | Today | From this catalogue |
|---|---|---|
| Sequences | S1 | D4, D5 |
| Loops | S3, S4 | S12 |
| Conditionals | W1 to W3, S2 | W4 to W11, L-family, S8 |
| Events | none | W11, S9, E3 |
| Parallelism | none | S11 |
| Operators | none | L6, S8, K4 comparisons |
| Data | D3 (chalk) | K1 to K9, D12 |
| Decomposition (1B-AP-11) | none | S6, S7 |

Gaps today: events, parallelism, operators, decomposition. Data has one bit.

## Recommended first slice

The owner named three as needed early: looking ahead, breadcrumbs and random choice. The
research adds facing, which wall following and every left or right sense depend on.

1. **Random choice (D13 with R1).** The smallest change that solves every maze, and the
   one that ends the hero standing at a crossroads waiting for her. Build M.
2. **Breadcrumbs (K1, W8, W9, D7).** The first memory beyond chalk, visible on the board,
   and the base for Tarry's "take a new way". Build M.
3. **Crossroads and the exit (W4, W10).** Two small senses the above need. Build S.
4. **Facing and left/right (B1, W5, W6, D4, D5).** Opens wall following. Build M.
5. **Looking ahead (L1, L2).** Revisits `ADR-0011` first. Build S each.

Each goes into the lab first, as an owner prototype, like the maze tools.

## Open decisions for the owner

1. Which first slice, and in what order (above).
2. Random choice: R1, R2, R3 or R4.
3. Looking ahead: does the hero keep seeing only its neighbours (`ADR-0011`), or may
   some cards see further?
4. Facing: does the hero get a visible facing, and do the cards switch from "ways on" to
   "left, ahead, right", or carry both?
5. Prices: one currency for all capabilities, or a different cost per kind (left for
   later, the owner's idea).
