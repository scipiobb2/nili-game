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
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIBRARY = HERE.parent.parent / "hero_library"
GOLDEN = HERE / "golden" / "hero_library_runs.json"
LEVELS = ("child", "full")
WAYS = {"up": (0, -1), "down": (0, 1), "left": (-1, 0), "right": (1, 0)}
EXPECTED_ROLLS_OF_SEED_7 = [1, 1, 3]

sys.path.insert(0, str(LIBRARY))
hero_body = importlib.import_module("hero_body")


# Matches one tile in a "know" effect, such as "(3, 2) wall": the tile's x, its y, and its
# kind, the words `HeroMap` and `hero_body.Maze.kind_of` use.
KNOWN_TILE = re.compile(r"\((\d+), (\d+)\) (floor|wall|exit)")


def known_from(effects: list[str]) -> dict[tuple[int, int], str]:
    """Every tile the game's "know" effects made known, with its kind: the map a library
    must hold at the end of the run.
    """
    known: dict[tuple[int, int], str] = {}
    for effect in effects:
        if effect.startswith("know "):
            for x, y, kind in KNOWN_TILE.findall(effect):
                known[(int(x), int(y))] = kind
    return known


def maps_after_calls(effects: list[str]) -> list[dict[tuple[int, int], str]]:
    """The map the game's effects describe after the start and after each call that can
    change it: every move or bump, and every reach change, each with the "know" effect that
    directly follows it. What `LibraryRun` reads from the hero after each such call.
    """
    known: dict[tuple[int, int], str] = {}
    maps: list[dict[tuple[int, int], str]] = []
    index = 0

    def take_what_follows() -> None:
        nonlocal index
        while index < len(effects) and effects[index].startswith("know "):
            for x, y, kind in KNOWN_TILE.findall(effects[index]):
                known[(int(x), int(y))] = kind
            index += 1
        maps.append(dict(known))

    take_what_follows()
    while index < len(effects):
        effect = effects[index]
        index += 1
        if effect.startswith(("move ", "bump ", "reach ")):
            take_what_follows()
    return maps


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
        hero = self.hero_class(
            maze, start, self.run["round_limit"], self.run.get("seed", 0), self.run["reach"]
        )
        # The hero's map, read from outside after the start and after every call that can
        # change it, so a library cannot spoil its map between reports (second follow-up of
        # push review 2026-12-20-d).
        self.maps = [hero.knows()]
        library_move = hero.move

        def move_and_read(way: tuple[int, int]) -> None:
            library_move(way)
            self.maps.append(hero.knows())

        hero.move = move_and_read
        for key in self.run["keys"]:
            hero.move(WAYS[key])
        # A reach change between the hand moves and the Gos (block 4.32).
        if "reach_before_gos" in self.run and self.run["reach_before_gos"] != hero.reach:
            hero.set_reach(self.run["reach_before_gos"])
            self.maps.append(hero.knows())
        for _ in range(self.run["gos"]):
            hero.new_go()
            try:
                exec(self.run["program"], {"hero": hero})
            except Exception as error:  # A crash is a mismatch, reported as an effect.
                hero.effects.append(f"error {type(error).__name__}")
        self.hero = hero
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
                    played = LibraryRun(level, run)
                    self.assertEqual(played.effects(), run["effects"])
                    # The map it keeps, not only the tiles it reported (push review
                    # 2026-12-20-d): a library that forgot tiles later would still match.
                    self.assertEqual(played.hero.knows(), known_from(run["effects"]))
                    # And the map after every call that can change it, so a tile spoilt and
                    # later mended fails too (its follow-ups).
                    self.assertEqual(played.maps, maps_after_calls(run["effects"]))

    def test_the_log_lines_run_in_every_level(self) -> None:
        # The log strip shows key presses as these calls (`game/src/views/ui/log_strip.gd`).
        lines = {
            "hero.move_up()": "move up (1, 0)",
            "hero.move_down()": "move down (1, 2)",
            "hero.move_left()": "move left (0, 1)",
            "hero.move_right()": "move right (2, 1)",
        }
        for level in LEVELS:
            for line, effect in lines.items():
                maze, start = hero_body.Maze.from_rows(["G.#", ".S.", "..."])
                hero = importlib.import_module(level).Hero(maze, start, 1)
                exec(line + "  # bonk\n# goal reached", {"hero": hero})
                # The lamp's "know" effects are the map's (block 4.32), checked by the runs.
                moves = [e for e in hero.effects if not e.startswith("know ")]
                with self.subTest(level=level, line=line):
                    self.assertEqual(moves, [effect])

    def test_the_dice_match_the_game_and_the_way_order_is_shared(self) -> None:
        # The first rolls of seed 7 on 2, 3 and 4 sides, as the game's `Dice` gives them
        # (`test_rule_editor.gd` has the same numbers), and the game's way order.
        dice = hero_body.Dice(7)
        self.assertEqual([dice.roll(2), dice.roll(3), dice.roll(4)], EXPECTED_ROLLS_OF_SEED_7)
        self.assertEqual(
            hero_body.HeroBody.DIRECTIONS,
            (hero_body.UP, hero_body.RIGHT, hero_body.DOWN, hero_body.LEFT),
        )

    def test_a_negative_reach_is_refused(self) -> None:
        # Push review 2026-12-20-d: -1 lit the whole maze, so "exit known" said yes on "S...G".
        maze, start = hero_body.Maze.from_rows(["S...G"])
        for level in LEVELS:
            hero_class = importlib.import_module(level).Hero
            with self.subTest(level=level), self.assertRaises(ValueError):
                hero_class(maze, start, 1, 0, -1)
            hero = hero_class(maze, start, 1, 0, 1)
            before = (hero.knows(), list(hero.effects), hero.reach)
            with self.subTest(level=level), self.assertRaises(ValueError):
                hero.set_reach(-1)
            # Nothing changed, not even for a moment (its follow-up).
            self.assertEqual((hero.knows(), hero.effects, hero.reach), before)
            self.assertFalse(hero.exit_known(), "the refused reach changed nothing")

    def test_an_ambiguous_maze_is_refused(self) -> None:
        for rows in (["SSG"], ["S.", "G"], ["S?G"], ["S.."]):
            with self.subTest(rows=rows), self.assertRaises(ValueError):
                hero_body.Maze.from_rows(rows)

    def test_the_shown_files_have_no_hidden_lines(self) -> None:
        # The Code view shows each level's file as it is: nothing may hide in it.
        for level in LEVELS:
            text = (LIBRARY / f"{level}.py").read_text(encoding="utf-8")
            with self.subTest(level=level):
                self.assertNotIn("\t", text, "tabs would show as wide gaps")


if __name__ == "__main__":
    unittest.main()
