# Play check: random choice at a crossroads

The visual half of block 4.22 (`ADR-0040`): the "crossroads" and "pick a way" cards in the
drawers in every view, and the dice on the board, a spinner for three ways and a coin for
two. The automated tests (`test_random_choice.gd`, the hero library check) prove the
picks; this check proves the screen shows them. It also covers the UX checklist's "look"
checks for the two cards (`design/rule-editor.md`, UX checklist).

## Run

From the repository root, with the game window visible (below 20 fps the driver prints
`PLAY CHECK REFUSED`).

```bash
~/.local/bin/godot --path game --resolution 1600x900 --script res://tests/visual/play_check_random_driver.gd -- /tmp/nili-play-check-random
```

The driver prints these lines; any other is a fail before looking at the shots. The
picks follow from seed 0, the seed of a hand-made level:

```text
SPINNER spinner picked right
COIN coin picked right
FACING AT START right
FACING AFTER right at 3,2
RANDOM CHECK DONE
```

## Look at, and what counts as a pass

| Shot | Pass when |
|---|---|
| `01-when-pictures` | "Around me" holds five cards; the fourth shows the hero, the way back dashed and arrows up, left and right; the fifth (block 4.24) a flag right of the hero. Under it a "Memory" section (block 4.23) holds "been here": the hero on a crumb, crumbs on the tiles round it, each crumb a dot big enough to see |
| `01-do-pictures`, exit | "Move" holds six cards: take it, turn back, step, turn left, turn right, and last (block 4.24) an arrow onto a flag |
| `01-when-symbols` | The fourth card is a circle with a fork: one stem, two arrows |
| `01-when-words` | The fourth card reads "crossroads" |
| `01-when-code` | Each card shows its whole call, `at_crossroads()` included; none is cut off |
| `01-do-pictures` | A "Chance" section under "Marks" holds a spinner card: a circle in three slices and an arrow |
| `01-do-words`, `01-do-code` | "pick a way"; `pick_a_way()` whole |
| `03-spinner` | Above the hero on the junction, a round spinner with three slices, each with its way's arrow (up, right, down); the right slice has a heavy rim and the pointer; rule 1 shows "yes" |
| `04-code-view` | `if hero.at_crossroads():` and `hero.pick_a_way()` in the program |
| `03-spinner`, `05-coin`, the board | A brown dot low on the left of every tile the hero walked (block 4.23), none on tiles it did not |
| `05-coin` | On the rules check's T junction, a coin above the hero: a double rim and one arrow, pointing right |
| `01-when-pictures`, facing | A "Facing" section (block 4.25) between "Around me" and "Memory": three cards, the hero with a nose up and one wall tile ahead, left, or right |
| `06-facing-at-start` | After a restart the hero on the start has a dark nose pointing right, its first open way |
| `07-facing-walk` | Three steps along the corridor under the top wall; the hero stops where the wall on its left opens up, nose still right; the last Go's cell is outlined with a dash (nothing happened) |
| `08-facing-words` | The two cards read "wall ahead" / "turn right" and "wall on my left" / "step" |
| every shot | Nothing cut off at the column's or drawer's edge; the picked way reads without colour (rim and pointer, or the coin's single arrow) |

## Records

One dated file per run in `records/`.
