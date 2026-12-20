"""The hero's body and a small maze: the primitives the shown library builds on.

Never shown in the game. `full.py` and `child.py` define the hero's conditions and actions
on top of these (`_meta/decisions/ADR-0031-hero-library-files-and-check.md`). The game does
not run this file; a test runs it to prove the shown code behaves like the game.
"""

from __future__ import annotations

UP = (0, -1)
DOWN = (0, 1)
LEFT = (-1, 0)
RIGHT = (1, 0)
WAY_NAMES = {UP: "up", DOWN: "down", LEFT: "left", RIGHT: "right"}

Tile = tuple[int, int]
Way = tuple[int, int]

ZERO_SEED_STATE = 2463534242
WORD_MASK = 0xFFFFFFFF


def _check_reach(reach: int) -> None:
    """Refuses a lamp that lights less than its own tile, as the game's asserts do: a
    negative reach would light the whole maze (push review 2026-12-20-d)."""
    if reach < 0:
        raise ValueError(f"a lamp's reach is at least 0, not {reach}")


class Dice:
    """The hero's dice for "pick a way": seeded xorshift32, line for line as the game's
    `Dice` (`game/src/entities/dice.gd`), so both make the same picks from one seed.
    """

    def __init__(self, seed: int = 0) -> None:
        """Args:
        seed: The maze's seed; 0 starts from a fixed word, as xorshift32 needs one.
        """
        self._state = seed & WORD_MASK or ZERO_SEED_STATE

    def roll(self, sides: int) -> int:
        """One roll: a whole number from 0 to `sides` - 1."""
        if sides < 2:
            raise ValueError("a roll needs at least two sides")
        x = self._state
        x ^= (x << 13) & WORD_MASK
        x ^= x >> 17
        x ^= (x << 5) & WORD_MASK
        self._state = x
        return x % sides


class Maze:
    """A grid of open tiles and walls, with one goal. Outside the grid is a wall."""

    def __init__(self, width: int, height: int, walls: set[Tile], goal: Tile) -> None:
        """Args:
        width: Tiles across.
        height: Tiles down.
        walls: The wall tiles.
        goal: The goal tile.
        """
        self.width = width
        self.height = height
        self.walls = set(walls)
        self.goal = goal

    @classmethod
    def from_rows(cls, rows: list[str]) -> tuple[Maze, Tile]:
        """Reads a maze drawn as text: "#" wall, "." open, "S" start, "G" goal.

        Returns:
            The maze and the start tile.
        """
        width = len(rows[0]) if rows else 0
        if width == 0 or any(len(row) != width for row in rows):
            raise ValueError(f"maze rows must be equal and not empty: {rows}")
        marks = "".join(rows)
        if set(marks) - set("#.SG"):
            raise ValueError(f"unknown maze symbol in {rows}")
        if marks.count("S") != 1 or marks.count("G") != 1:
            raise ValueError(f"a maze needs exactly one S and one G: {rows}")
        walls: set[Tile] = set()
        start = goal = (-1, -1)
        for y, row in enumerate(rows):
            for x, mark in enumerate(row):
                if mark == "#":
                    walls.add((x, y))
                elif mark == "S":
                    start = (x, y)
                elif mark == "G":
                    goal = (x, y)
        return cls(len(rows[0]), len(rows), walls, goal), start

    def is_inside(self, tile: Tile) -> bool:
        """Whether `tile` is inside the grid."""
        x, y = tile
        return 0 <= x < self.width and 0 <= y < self.height

    def is_open(self, tile: Tile) -> bool:
        """Whether `tile` is inside the grid and not a wall."""
        return self.is_inside(tile) and tile not in self.walls

    def kind_of(self, tile: Tile) -> str:
        """What a tile is, as the hero's map names it: "wall", "exit" or "floor"."""
        if tile in self.walls:
            return "wall"
        return "exit" if tile == self.goal else "floor"

    def lit_from(self, tile: Tile, reach: int) -> set[Tile]:
        """What a lamp at `tile` lights, as the game's `Lamp` does: every open tile within
        `reach` steps of walking, and every wall inside the grid touching one, corners
        included.
        """
        walk = {tile: 0}
        frontier = [tile]
        while frontier:
            here = frontier.pop(0)
            if walk[here] == reach:
                continue
            for way in (UP, RIGHT, DOWN, LEFT):
                there = (here[0] + way[0], here[1] + way[1])
                if there not in walk and self.is_open(there):
                    walk[there] = walk[here] + 1
                    frontier.append(there)
        lit = set(walk)
        for x, y in walk:
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    side = (x + dx, y + dy)
                    if self.is_inside(side) and side in self.walls:
                        lit.add(side)
        return lit


class HeroBody:
    """The hero's body: where it stands, what it can sense next to it, and what it can do.

    Every effect is written to `effects` in the same words the game's check uses, such as
    "move right (2, 0)", "bump up" or "chalk (1, 0)".
    """

    UP = UP
    DOWN = DOWN
    LEFT = LEFT
    RIGHT = RIGHT
    # The game's order (`RuleRunner.WAY_ORDER`): a roll's number means the same way in both.
    DIRECTIONS = (UP, RIGHT, DOWN, LEFT)

    def __init__(
        self, maze: Maze, start: Tile, round_limit: int, seed: int = 0, reach: int = 2
    ) -> None:
        """Args:
        maze: The maze the hero walks.
        start: Where the hero starts.
        round_limit: The most rounds a "repeat until stuck" loop runs (`ADR-0024`).
        seed: The maze's seed, which starts the dice (block 4.22).
        reach: How many steps of walking the hero's lamp lights (block 4.32); 2 as the
            game's `ManualPlay.DEFAULT_REACH`.
        """
        self.maze = maze
        self._dice = Dice(seed)
        self.position = start
        self.round_limit = round_limit
        self.effects: list[str] = []
        self._way_back: Way | None = None
        self._marks: set[Tile] = set()
        # Breadcrumbs (block 4.23): arrivals per tile, the start counted.
        self._visits: dict[Tile, int] = {start: 1}
        # Facing (block 4.25, ADR-0042): the first open way from the start, in DIRECTIONS.
        self._facing: Way = next((w for w in self.DIRECTIONS if self.is_open(w)), UP)
        # What counts as progress for stuck(): moves made, chalk marks, turns; not bumps.
        self._changes = 0
        self._changes_at_round_start = 0
        self._rounds = 0
        # The hero's map (block 4.32, ADR-0047): each tile the lamp has lit, and its kind.
        _check_reach(reach)
        self.reach = reach
        self._known: dict[Tile, str] = {}
        # The map after each change, for the check (push review 2026-12-20-d follow-up): a
        # library that spoils its map between reports must fail too.
        self.map_snapshots: list[dict[Tile, str]] = []
        self._light()

    def _light(self) -> None:
        """The lamp lights from where the hero stands; the tiles it newly shows are one
        "know" effect, none when nothing is new, as the game's `map_grew` event.
        """
        lit = self.maze.lit_from(self.position, self.reach)
        # By row, then column, as the game's `HeroMap.reads_before`.
        new = [tile for tile in lit if tile not in self._known]
        added = sorted(new, key=lambda t: (t[1], t[0]))
        if not added:
            return
        for tile in added:
            self._known[tile] = self.maze.kind_of(tile)
        listed = ", ".join(f"({x}, {y}) {self._known[(x, y)]}" for x, y in added)
        self.effects.append(f"know {listed}")
        self._snapshot()

    def _snapshot(self) -> None:
        """Keeps a copy of the map as it is now: one per "know" and "reach" effect."""
        self.map_snapshots.append(dict(self._known))

    def set_reach(self, reach: int) -> None:
        """Changes the lamp's reach between Gos, then lights from where the hero stands."""
        _check_reach(reach)
        if reach == self.reach:
            return
        self.reach = reach
        self.effects.append(f"reach {reach}")
        self._snapshot()
        self._light()

    def knows(self) -> dict[Tile, str]:
        """A copy of the hero's map: each known tile and its kind."""
        return dict(self._known)

    def where(self) -> Tile:
        """The hero's tile."""
        return self.position

    def is_chalked_tile(self, tile: Tile) -> bool:
        """Whether `tile` carries a chalk mark."""
        return tile in self._marks

    def _next(self, way: Way) -> Tile:
        return (self.position[0] + way[0], self.position[1] + way[1])

    def is_open(self, way: Way) -> bool:
        """Whether the tile that way is open."""
        return self.maze.is_open(self._next(way))

    def is_exit(self, way: Way) -> bool:
        """Whether the tile that way is the exit."""
        return self._next(way) == self.maze.goal

    def is_chalked(self, way: Way) -> bool:
        """Whether the tile that way carries a chalk mark."""
        return self._next(way) in self._marks

    def back(self) -> Way | None:
        """The way to the tile the hero came from; None before its first move (`ADR-0030`)."""
        return self._way_back

    def at_goal(self) -> bool:
        """Whether the hero stands on the goal."""
        return self.position == self.maze.goal

    def move(self, way: Way) -> None:
        """Steps one tile that way, or bumps when it is not open. Either way the hero then
        faces that way (ADR-0010)."""
        self._facing = way
        if not self.is_open(way):
            self.effects.append(f"bump {WAY_NAMES[way]}")
            return
        self._changes += 1
        self.position = self._next(way)
        self._way_back = (-way[0], -way[1])
        self._visits[self.position] = self._visits.get(self.position, 0) + 1
        self.effects.append(f"move {WAY_NAMES[way]} ({self.position[0]}, {self.position[1]})")
        self._light()

    def chalk(self) -> None:
        """Marks the hero's tile, unless it is marked already or is the goal."""
        if self.position in self._marks or self.at_goal():
            return
        self._marks.add(self.position)
        self._changes += 1
        self.effects.append(f"chalk ({self.position[0]}, {self.position[1]})")

    def facing(self) -> Way:
        """The way the hero faces."""
        return self._facing

    def face(self, way: Way) -> None:
        """Turns the hero to face that way, without moving (block 4.25)."""
        self._facing = way
        self._changes += 1
        self.effects.append(f"face {WAY_NAMES[way]}")

    def times_here(self) -> int:
        """How many times the hero has arrived on this tile, this time included."""
        return self._visits.get(self.position, 0)

    def roll(self, sides: int) -> int:
        """Rolls the dice: a whole number from 0 to `sides` - 1."""
        return self._dice.roll(sides)

    def stuck(self) -> bool:
        """Whether the last round changed nothing, asked before each round of a loop.

        The game also stops the loop after `round_limit` rounds, so this says stuck then
        too. Each call that answers no starts a new round. A yes ends the loop, so the
        count starts again: a second `while` loop in the same Go starts fresh, as each
        block does in the game (`ADR-0044`).
        """
        if (
            (self._rounds > 0 and self._changes == self._changes_at_round_start)
            or self._rounds >= self.round_limit
            or self.at_goal()
        ):
            self.new_go()
            return True
        self._rounds += 1
        self._changes_at_round_start = self._changes
        return False

    def new_go(self) -> None:
        """Starts a new Go: a loop's rounds count from zero again."""
        self._rounds = 0
        self._changes_at_round_start = self._changes
