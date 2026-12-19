"""The lower methods the Child level counts as given (`ADR-0031`).

Never shown in the game: `child.py` names these in a comment and inherits them, so it runs
exactly as it is shown. Each one is built on the Full level's definitions.
"""

from __future__ import annotations

from full import Hero as FullHero
from hero_body import Way


class Givens(FullHero):
    """The Full hero, plus the counting helpers the Child level reads."""

    def count_ways_on(self) -> int:
        """How many ways on there are: open, not back, not chalked."""
        return len(self.ways_on())

    def count_open(self) -> int:
        """How many open, unchalked tiles are next to the hero, back included."""
        return len(self.open_ways())

    def one_way_on(self) -> Way | None:
        """The way on when there is exactly one; else None."""
        ways = self.ways_on()
        return ways[0] if len(ways) == 1 else None

    def ahead(self) -> Way:
        """The way the hero faces."""
        return self.facing()

    def left(self) -> Way:
        """The way on the hero's left."""
        return self.left_of(self.facing())

    def right(self) -> Way:
        """The way on the hero's right."""
        return self.right_of(self.facing())

    def exit_way(self) -> Way | None:
        """The way to the exit when it is next to the hero; else None."""
        for way in self.DIRECTIONS:
            if self.is_exit(way):
                return way
        return None

    def any_way_on(self) -> Way | None:
        """One of the ways on: the only one, or one by the dice; None when there is none."""
        ways = self.ways_on()
        if len(ways) == 0:
            return None
        if len(ways) == 1:
            return ways[0]
        return ways[self.roll(len(ways))]
