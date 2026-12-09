"""The Python half of the hero-library check (`ADR-0031`).

For every run the game stored in `golden/hero_library_runs.json`, this executes the stored
program text, exactly as the Code view prints it, with each level of the hero's library
(`game/hero_library/child.py` and `full.py`) on the same maze, and asserts the same effects.
`test_hero_library_runs.gd` keeps the stored runs equal to the game.

Run from the repository root: `python3 game/tests/regression/test_hero_library.py`.
"""

from __future__ import annotations

import importlib
import json
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIBRARY = HERE.parent.parent / "hero_library"
GOLDEN = HERE / "golden" / "hero_library_runs.json"
LEVELS = ("child", "full")
WAYS = {"up": (0, -1), "down": (0, 1), "left": (-1, 0), "right": (1, 0)}

sys.path.insert(0, str(LIBRARY))
hero_body = importlib.import_module("hero_body")


class LibraryRun:
    """Plays one stored run with one level of the library."""

    def __init__(self, level: str, run: dict) -> None:
        """Args:
        level: The library file's name without `.py`, such as "child".
        run: One entry of the golden file's `runs`.
        """
        self.hero_class = importlib.import_module(level).Hero
        self.run = run

    def effects(self) -> list[str]:
        """Plays the hand moves, then each Go's program text, and returns the effects."""
        maze, start = hero_body.Maze.from_rows(self.run["maze"])
        hero = self.hero_class(maze, start, self.run["round_limit"])
        for key in self.run["keys"]:
            hero.move(WAYS[key])
        for _ in range(self.run["gos"]):
            hero.new_go()
            exec(self.run["program"], {"hero": hero})
        return hero.effects


class HeroLibraryTest(unittest.TestCase):
    """Each level of the library gives the game's effects for every stored run."""

    @classmethod
    def setUpClass(cls) -> None:
        cls.runs = json.loads(GOLDEN.read_text(encoding="utf-8"))["runs"]

    def test_there_are_runs_to_check(self) -> None:
        self.assertGreater(len(self.runs), 0)

    def test_every_level_matches_the_game(self) -> None:
        for level in LEVELS:
            for run in self.runs:
                with self.subTest(level=level, case=run["name"]):
                    self.assertEqual(LibraryRun(level, run).effects(), run["effects"])

    def test_the_shown_files_have_no_hidden_lines(self) -> None:
        # The Code view shows each level's file as it is: nothing may hide in it.
        for level in LEVELS:
            text = (LIBRARY / f"{level}.py").read_text(encoding="utf-8")
            with self.subTest(level=level):
                self.assertNotIn("\t", text, "tabs would show as wide gaps")


if __name__ == "__main__":
    unittest.main()
