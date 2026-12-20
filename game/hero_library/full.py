# The hero's library, full level.
# Every rule card's code is defined here,
# down to the hero's body:
# is_open, is_exit, is_chalked,
# back, move, chalk, at_goal, stuck,
# roll (the dice: 0 up to sides - 1),
# times_here (the crumbs), facing,
# face (turn to a way), where (my
# tile), knows (my map: tile to
# "floor", "wall" or "exit") and
# is_chalked_tile.
from hero_body import HeroBody


class Hero(HeroBody):

    def ways_on(self):
        # Open, not back, not chalked.
        return [
            way for way in self.DIRECTIONS
            if way != self.back()
            and self.is_open(way)
            and not self.is_chalked(way)
        ]

    def open_ways(self):
        # Open and not chalked, back too.
        return [
            way for way in self.DIRECTIONS
            if self.is_open(way)
            and not self.is_chalked(way)
        ]

    def only_one_way_on(self):
        if self.at_goal():
            return False
        return len(self.ways_on()) == 1

    def dead_end(self):
        if self.at_goal():
            return False
        return len(self.ways_on()) == 0

    def leads_nowhere(self):
        if self.at_goal():
            return False
        return len(self.open_ways()) <= 1

    def at_crossroads(self):
        if self.at_goal():
            return False
        return len(self.ways_on()) >= 2

    # Left and right of a way, as the
    # hero turns (y grows downward).
    def left_of(self, way):
        return (way[1], -way[0])

    def right_of(self, way):
        return (-way[1], way[0])

    def is_wall(self, way):
        # A wall, the edge, or chalk.
        return (not self.is_open(way)
                or self.is_chalked(way))

    def wall_ahead(self):
        if self.at_goal():
            return False
        return self.is_wall(self.facing())

    def wall_left(self):
        if self.at_goal():
            return False
        return self.is_wall(self.left_of(self.facing()))

    def wall_right(self):
        if self.at_goal():
            return False
        return self.is_wall(self.right_of(self.facing()))

    def exit_next_to_me(self):
        if self.at_goal():
            return False
        return any(self.is_exit(way) for way in self.DIRECTIONS)

    def exit_known(self):
        # My lamp has shown me the exit.
        if self.at_goal():
            return False
        return "exit" in self.knows().values()

    def steps_to_exit(self):
        # Steps to the exit from each tile
        # I know is open, counted back from
        # the exit. Chalk is a wall.
        known = self.knows()
        steps = {}
        frontier = []
        for tile, kind in known.items():
            if kind == "exit":
                steps[tile] = 0
                frontier.append(tile)
        while frontier:
            tile = frontier.pop(0)
            for way in self.DIRECTIONS:
                there = (tile[0] + way[0],
                         tile[1] + way[1])
                if (there not in steps
                        and known.get(there)
                        in ("floor", "exit")
                        and not self.is_chalked_tile(
                            there)):
                    steps[there] = steps[tile] + 1
                    frontier.append(there)
        return steps

    def been_here(self):
        # This visit is one; before makes two.
        if self.at_goal():
            return False
        return self.times_here() >= 2

    def take_that_way(self):
        ways = self.ways_on()
        if len(ways) == 1:
            self.move(ways[0])

    def turn_back(self):
        if self.back() is not None:
            self.move(self.back())

    def chalk_here(self):
        self.chalk()

    def step(self):
        self.move(self.facing())

    def turn_left(self):
        self.face(self.left_of(self.facing()))

    def turn_right(self):
        self.face(self.right_of(self.facing()))

    def step_to_exit(self):
        for way in self.DIRECTIONS:
            if self.is_exit(way):
                self.move(way)
                return

    def head_for_exit(self):
        # One step on the shortest way I
        # know; the first of equal ones.
        steps = self.steps_to_exit()
        here = self.where()
        best = None
        for way in self.DIRECTIONS:
            there = (here[0] + way[0],
                     here[1] + way[1])
            if there in steps and (
                    best is None
                    or steps[there] < steps[best[1]]):
                best = (way, there)
        if best is not None:
            self.move(best[0])

    def pick_a_way(self):
        ways = self.ways_on()
        if len(ways) == 1:
            self.move(ways[0])
        elif len(ways) >= 2:
            self.move(ways[self.roll(len(ways))])

    # Your arrow keys, as in the log.
    def move_up(self):
        self.move(self.UP)

    def move_down(self):
        self.move(self.DOWN)

    def move_left(self):
        self.move(self.LEFT)

    def move_right(self):
        self.move(self.RIGHT)
