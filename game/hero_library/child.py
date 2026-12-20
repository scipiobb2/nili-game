# The hero's library, simple level.
# Given, shown without their insides:
# - at_goal(): on the goal?
# - count_ways_on(): ways on, not back,
#   not chalked
# - count_open(): open tiles, not chalked
# - one_way_on(): the one way on
# - any_way_on(): one way on, by the
#   dice when there are more
# - times_here(): visits to this tile
# - exit_way(): the way to the exit
#   next to me, or None
# - exit_on_my_map(): has my lamp
#   shown me the exit?
# - way_to_the_exit(): the first step
#   of the shortest way I know, or None
# - ahead(), left(), right(): ways as
#   I face; is_wall(way); face(way)
# - back(): the way it came from
# - move(way) and chalk()
from child_givens import Givens


class Hero(Givens):

    def only_one_way_on(self):
        if self.at_goal():
            return False
        return self.count_ways_on() == 1

    def dead_end(self):
        if self.at_goal():
            return False
        return self.count_ways_on() == 0

    def leads_nowhere(self):
        if self.at_goal():
            return False
        return self.count_open() <= 1

    def at_crossroads(self):
        if self.at_goal():
            return False
        return self.count_ways_on() >= 2

    def been_here(self):
        if self.at_goal():
            return False
        return self.times_here() >= 2

    def wall_ahead(self):
        if self.at_goal():
            return False
        return self.is_wall(self.ahead())

    def wall_left(self):
        if self.at_goal():
            return False
        return self.is_wall(self.left())

    def wall_right(self):
        if self.at_goal():
            return False
        return self.is_wall(self.right())

    def exit_next_to_me(self):
        if self.at_goal():
            return False
        return self.exit_way() is not None

    def exit_known(self):
        if self.at_goal():
            return False
        return self.exit_on_my_map()

    def take_that_way(self):
        if self.count_ways_on() == 1:
            self.move(self.one_way_on())

    def turn_back(self):
        if self.back() is not None:
            self.move(self.back())

    def chalk_here(self):
        self.chalk()

    def step(self):
        self.move(self.ahead())

    def turn_left(self):
        self.face(self.left())

    def turn_right(self):
        self.face(self.right())

    def step_to_exit(self):
        if self.exit_way() is not None:
            self.move(self.exit_way())

    def head_for_exit(self):
        if self.way_to_the_exit() is not None:
            self.move(self.way_to_the_exit())

    def pick_a_way(self):
        way = self.any_way_on()
        if way is not None:
            self.move(way)
