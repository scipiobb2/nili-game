---
title: Exploring in the dark, the hero's map, looking and sending, and memory
type: design
status: draft (block 4.20, 2026-12-20), taken on recommendation in backlog mode (owner to review); every teaching claim is a hypothesis until play (core-rule 11)
date_added: 2026-12-20
source: block 4.20's questions in _meta/plans/bootstrap.md; the owner, 2026-12-19 and 2026-12-20; design/capabilities.md (K and L families); design/maze-research.md (the visibility dial); ADR-0038, ADR-0046
---

# Exploring in the dark

The owner, 2026-12-20: "how far you can look, how far you can send ... spells, pets,
whatever they can look for you, investigate", and "we don't have to fully develop it
now". So this file names the family, picks its first rungs and the order to build them,
and leaves the rest to block 4.27. Decisions: `ADR-0047` (the hero's map), `ADR-0048`
(the helper), `ADR-0049` (going back without looping).

## What changed

Since `ADR-0046` the player sees the remembered lamp: tiles near the hero light up and stay
on the map, dimmed. Until now that was drawing only (`ADR-0038`): the hero's rules still
sense only the four tiles next to it. So the player knows more than the hero, and memory
cards have nothing on screen to point at.

## 1. One map: what the lamp has shown is what the hero knows (`ADR-0047`)

- **The rule.** The hero keeps a map: every tile its lamp has lit on this run, walls
  included. The remembered lamp on screen draws that map. "What you see is what the hero
  remembers."
- **Range is one number.** The lamp's reach (1, 2, 3 or 5 steps of walking) is how far the
  hero sees as it walks. A reach of 1 is what the rules sense today.
- **Two kinds of card.** Only the lamp and the pet *add* tiles to the map. Every card that
  asks about something not next to the hero *reads* the map: it adds nothing, and it
  never sees through the dark. A remembered tile stays known when the lamp has moved on:
  a dead end found five steps away still counts when the reach is 2. A card that names a
  distance counts steps of walking over known tiles.
- **Unknown is not no.** A card about a far tile answers "no" when the map does not know
  (`design/capabilities.md`, the working rule for L). The card's sentence says so: "a dead
  end ahead, that I know of".
- **The view stays the player's.** Full map, remembered lamp or lamp only decide what is
  drawn, never what the hero knows. Switching to the full map does not change a run, and
  the map still grows while the full map is drawn.

### When the map changes (block 4.32)

The map changes only at these moments, each a core event in the run's event list, so the
playback, the run log and both hero libraries see the same order (core-rule 9). The local
run log (block 4.29) is what replays a run exactly, map included. Telemetry stays as it is
(`design/telemetry.md`) unless a named learning question needs one of these events:

1. **The run starts:** the lamp lights from the start tile.
2. **A move lands:** after each step the hero takes, the lamp lights from the new tile. A
   bump lights nothing new.
3. **The pet comes back** (block 4.35): what it lit is added in one event.
4. **The reach changes:** only between Gos. While a Go plays, the lab's lamp sizes and `L`
   wait, as "New maze" waits on the win screen. The new reach lights from where the hero
   stands. The event carries the new reach.
5. **Restart or a new maze:** a new run with an empty map and the reach in use.

Each event lists the tiles it newly made known and what each is (floor, wall, exit), so
the hero's knowledge grows event by event in every sight mode, never from the end state of
the pass (`ADR-0030`: the board follows what is shown). What the player sees is each
mode's own rule: the remembered lamp draws the known tiles as they become known; the full
map draws everything anyway; the lamp only draws what the lamp lights now. The run log's
header records the reach at the start.

### Checks (block 4.32)

- Godot: the map after each event, on a fixed maze, for each reach; restart empties it; in
  full-map mode the map still grows; a reach change during a Go is refused.
- Python: stored cases that compare every known tile *and what it is* after each event,
  not only the moves, bumps and marks `ADR-0031` compares today
  (`game/tests/regression/test_hero_library.py`). Two planted breaks must fail: a library
  that forgets a wall touching a lit floor, and one that stores a known wall as floor.

## 2. Looking and sending: one family

Three rungs. The lamp and the pet add to the map; looking ahead reads it.

| Rung | In her words | What it does to the map | Teaches |
|---|---|---|---|
| Lamp | (always on) | Adds the tiles within the reach, as the hero walks | Data gathered by walking |
| Look ahead (L2, L1) | "a dead end ahead, that I know of" | Reads it; adds nothing | Reading stored data |
| Send the pet (L7) | "send the pet ahead" | Adds what the pet lit | A call that goes away and changes shared data: a function with a side effect, not one that returns a value |

- **The helper (`ADR-0048`).** A small animal she can watch, sent by a rule's action
  `hero.send_pet()`, with no argument: it goes the way the hero faces (`ADR-0042`). It
  walks on while there is exactly one way on, so it follows bends, and stops on a dead end,
  a crossroads, the exit, or after 5 steps. It treats chalk as a wall, as the senses do
  (`ADR-0042`). On each tile it stands on it lights the tiles next to it (a reach of 1), so
  it can make known a tile one beyond its last step. Then it runs back. If the way ahead is
  a wall or chalk, the pet does not leave and nothing is added.
- **Progress.** A send that adds at least one tile counts as progress in all four places
  that judge it (`design/capabilities.md`, X1): "repeat until stuck", the Go queue, the
  log strip (a pet cell, showing how many tiles it added) and the Python check. The cell
  kind `pet` joins both the log strip's kinds and telemetry's log-cell kinds, which a test
  keeps equal (`design/telemetry.md`); the count of tiles stays in the local cell. A send
  that adds nothing is no progress anywhere, so a program that only sends cannot loop for
  ever. The event is `pet_returned` with the tiles it added.
- **Why a pet, not a spell.** The vision already uses "a trick or spell in a spellbook" for
  a function (`design/vision.md`, Concepts as things she can see; S9). Using "spell" for
  scouting would give one word two meanings. A walking pet also shows the process: she sees
  where it went. Which animal it is belongs to the story (open decision, story and
  characters). Magic that reveals a region (E11) stays later. One pet at a time; two at
  once is parallelism (S14), later.
- **Range grows later.** A bigger lamp (L9), a pet that walks further, a second pet: prices
  and unlocks are block 4.27's and the prices question's (`design/capabilities.md`, open
  decision 5).
- **Looking back** is the same family pointed the other way: "a side way I passed and
  never took", a map question for block 4.27. It is not block 4.15's "missed" mark, which
  answers a different question (a rule that said no but would have said yes on a tile the
  hero left earlier in the same Go) and stays its own block.

## 3. What exploring in the dark makes needed

Triggers the dark creates, each a yes/no card reading the map. Order is a recommendation
for block 4.27.

1. **The exit is known** (`exit_known()`): the exit tile is on the map. With **head for the
   exit** (`head_for_exit()`): one step along the shortest way over known floor tiles, each
   time the action runs, like every move card (`ADR-0014`: every rule whose condition holds
   acts, so two such rules in one pass make two steps). The example is one rule, "the exit
   is known: head for the exit", in a "repeat until stuck" block: one step a round until
   the hero stands on the exit. The route:
   - treats chalk as a wall, as the senses do (`ADR-0042`);
   - may go back the way the hero came: a plan ignores the way back;
   - breaks ties between equally short routes by the shared way order up, right, down,
     left (`RuleRunner.WAY_ORDER`, block 4.22);
   - when no known route exists, the action does nothing, like "take it" with no way on:
     no move, no progress.
   This answers the owner's run of 2026-12-19, where the hero walked back through explored
   ground with the flag in sight. The engine plans the route (the map is a dictionary she
   does not program yet); the card is the payoff of having a map. Build M.
2. **Something new came into view** (`saw_something_new()`): the last step lit at least one
   tile not on the map before. Build S once the map is in the core.
3. **A known crossroads with a way not yet taken** (`unexplored_known()`), with **head for
   the nearest one** (`head_for_unexplored()`, one step each time it runs, with the route
   rules of item 1). Together these are frontier exploration: go to the nearest edge of
   what you know, look, repeat (Yamauchi's frontier-based exploration, 1997; the idea, not
   his robot's details). Build M.
4. **A dead end ahead, that I know of** (L2 reading the map), then L1 with a number. This
   is block 4.26, re-scoped: it reads the map, not the maze. L1 is the first card that
   takes a value, so 4.26 also builds what a value needs (`design/rule-editor.md`, values):
   the picker with its allowed numbers (2, 3, 5) and default (3), save and load, undo, the
   generated Python, the value in the run's events, and a numeric telemetry field checked
   as a number (`ADR-0003`).
5. **Send the pet** (L7), after 4. Build L (a second walker on screen, its event, its log
   cell).

## 4. Going back without looping (`ADR-0049`)

The owner's question, 2026-12-19: which cards let her write "if I stand on a tile I have
been on, go back and try something else", without breaking the walks that must go back?
The owner's idea: a rule that fires once and is re-armed on an unmarked tile.

- **The problem.** "Been here" (W8) is true both when the hero loops into a known place
  (should turn back) and when it walks back on purpose from a dead end (should go on). A
  tile-level memory cannot tell the two apart.
- **What tells them apart** is which passage the hero came in by. That is Trémaux's method
  (`design/capabilities.md`, Solving methods): marks on passage entrances (K3), counted 0,
  1, 2, and three rules. Arriving at a known crossroads by a new passage: turn back.
  Otherwise: take a passage with no mark; if there is none, take one marked once; never
  one marked twice.
- **Recommendation: passage marks, not a fire-once rule.**
  - **The game marks.** Each time the hero goes through a passage end (leaving a
    crossroads by it, or arriving by it), that end gets one more mark, up to 2. She does not
    write marks; she reads them through cards, and sees them drawn at the passage entrances.
  - **Three cards:** "I came into a known place by a new way" (`new_way_into_known()`),
    with today's "turn back"; and "take the least-used way" (`take_least_used_way()`),
    which takes a passage with no mark, else one marked once, never one marked twice,
    breaking ties by the shared way order up, right, down, left. When every way is marked
    twice it does nothing. "A way not yet taken leads off here" (W9) is a helpful condition
    but not needed for the method.
  - **"A known place"** is a tile the hero has stood on before this arrival (it had a
    breadcrumb, W8), not a tile the lamp only lit. **"By a new way"**: the passage end it
    arrived by had no mark before this arrival.
  - **The program.** In one "repeat until stuck" block: if came into a known place by a new
    way, turn back; else, take the least-used way. The "else" is a card that does not exist
    yet: "last otherwise" (catalogue S16), which runs only when nothing earlier in its chain
    did. Today's "otherwise" (`ADR-0025`) always needs a condition of its own, so block 4.34
    builds S16 too. Block 4.34 stores the program as a case that reaches the goal on a fixed
    looped maze in both hero libraries.
  - **What it promises.** Trémaux's method reaches a reachable goal when it runs from the
    start of a run, with no marks yet, and nothing else moves the hero in between. Walking
    by hand first can leave marks that defeat it: in a corridor of three tiles, walking to
    the middle and back marks the start's only way twice, so "take the least-used way" has
    nowhere to go. Block 4.34 tests that case separately. The game adds a limit of its own:
    "repeat until stuck" stops after 500 rounds (`ADR-0024`), so a very large maze can stop
    first. The cards promise the method, not that one Go always arrives.
- **Why not fire-once.** The latch is state hidden inside a rule: nothing on the board
  shows it armed or spent, so when it misfires she cannot see why. It also needs a second
  idea, "re-armed", that is not a programming concept she will meet again. Passage marks
  are visible data, and the method is a real algorithm with a promise. Whether she reads
  the marks as the reason the hero turned back is a hypothesis for play (core-rule 11).
- **With a thread instead.** Ariadne's thread (K5, a stack) also stops loops with the
  visited mark (`design/capabilities.md`, depth first). It suits "go back to the last
  crossroads with a way not taken" (D16). Recommended second, after passage marks, because
  a stack she winds back is a bigger idea than a mark she reads.

## 5. Memory as everyday things

How each structure looks, for block 4.27 and the teaching ladder (4.1x). The game keeps
the first ones for her; she programs them later.

| Structure | Everyday thing | In the maze | Who keeps it first |
|---|---|---|---|
| A list | The step log, a shopping list | The log strip (exists) | The game |
| A set | A sticker album: have it or not | Breadcrumbs (exists), the map's tiles | The game |
| A counter | Tally marks | Passage marks 0, 1, 2 (K3) | The game counts; she reads the marks through cards |
| A stack | A pile of plates; Ariadne's thread | The thread (K5) | She, after K3 |
| A queue | The line at the ice-cream van | A list of places to look (K8) | Later |
| A dictionary | A notebook map, labelled jars | The hero's map: tile to what is there | The game; she reads it through cards |
| A graph | A map of rooms and doors | The maze itself | The game |

## 6. Build order

1. **4.32** The hero's map in the core (`ADR-0047`): the lamp's tiles kept per run, the
   reach in the run header and as a core event, the view drawing from it, both hero
   libraries. No new card. Prerequisite for the rest.
2. **4.33** The exit is known, and head for the exit (section 3, item 1).
3. **4.26** Looking ahead, re-scoped to read the map.
4. **4.34** Passage marks and Trémaux's cards (`ADR-0049`).
5. **4.35** The helper (`ADR-0048`).

"Something new came into view" and the frontier pair (section 3, items 2 and 3) go to
block 4.27 with the rest of the K and L families.

## What to watch in play

- Does she read the dark part of the map as "the hero does not know"?
- Does "that I know of" make sense to her, or does she expect the card to see through the
  dark?
- Does she send the pet before walking into a branch, or only after a dead end?
- With passage marks drawn, can she say why the hero turned back?
