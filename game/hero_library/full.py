# The hero's library, full level.
# Every rule card's code is defined here,
# down to the hero's body:
# is_open, is_exit, is_chalked,
# back, move, chalk, at_goal, stuck,
# roll (the dice: 0 up to sides - 1)
# and times_here (the crumbs).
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

    def exit_next_to_me(self):
        if self.at_goal():
            return False
        return any(self.is_exit(way) for way in self.DIRECTIONS)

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

    def step_to_exit(self):
        for way in self.DIRECTIONS:
            if self.is_exit(way):
                self.move(way)
                return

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
