extends RefCounted
class_name RuleRunner
## What the hero's rules sense and do (`ADR-0014`). It answers two questions for one rule
## where the hero stands: does its condition hold, and which way does its action move the
## hero. `ManualPlay` runs the pass itself: every switched-on rule, top to bottom, once per
## Go (`ADR-0013`), each checked where the previous rule left the hero.
##
## "Ways on" are the open neighbours except the way back and chalked tiles, always in
## `WAY_ORDER`, the order the hero libraries use too, so a roll picks the same way in each.

## The ways in the one order the game and the hero libraries share (`ADR-0040`): up, right,
## down, left. A roll's number means the same way everywhere.
const WAY_ORDER: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]


## Whether `rule`'s condition holds where the hero stands. Never on the goal.
##
## Args:
##     rule: The rule to check.
##     here: What the hero can sense where it stands.
## Returns:
##     True when the condition holds.
func holds(rule: Rule, here: Surroundings) -> bool:
	if here.world.is_goal(here.position):
		return false
	var tile := here.tile()
	match rule.condition:
		Rule.CONDITION_ONE_WAY_ON:
			return ways_on(here.world, here.chalk, tile, here.way_back).size() == 1
		Rule.CONDITION_DEAD_END:
			return ways_on(here.world, here.chalk, tile, here.way_back).is_empty()
		Rule.CONDITION_AT_CROSSROADS:
			return ways_on(here.world, here.chalk, tile, here.way_back).size() >= 2
		Rule.CONDITION_EXIT_NEXT_TO_ME:
			return exit_way(here.world, tile) != Vector2i.ZERO
		Rule.CONDITION_BEEN_HERE:
			# This arrival is one visit; an earlier one makes two.
			return here.crumbs != null and here.crumbs.visits(tile) >= 2
		Rule.CONDITION_WALL_AHEAD:
			return here.is_closed(here.facing)
		Rule.CONDITION_WALL_LEFT:
			return here.is_closed(left_of(here.facing))
		Rule.CONDITION_WALL_RIGHT:
			return here.is_closed(right_of(here.facing))
		Rule.CONDITION_EXIT_KNOWN:
			return here.hero_map != null and here.hero_map.knows_exit()
		Rule.CONDITION_LEADS_NOWHERE:
			var unchalked := 0
			for direction in WAY_ORDER:
				if not here.is_closed(direction):
					unchalked += 1
			return unchalked <= 1
	return false


## The way `rule`'s action moves the hero, or `Vector2i.ZERO` for no move: a chalk or turn
## action, "take it" with no single way on, or "turn back" with no way back. "Pick a way"
## with one way on takes it; with two or more it needs the dice, so `ManualPlay` rolls for
## it. "Step" goes the way the hero faces, even into a wall: that is a bump (block 4.25).
func move_for(rule: Rule, here: Surroundings) -> Vector2i:
	var tile := here.tile()
	match rule.action:
		Rule.ACTION_TAKE_THAT_WAY:
			var ways := ways_on(here.world, here.chalk, tile, here.way_back)
			if ways.size() == 1:
				return ways[0]
		Rule.ACTION_TURN_BACK:
			if here.way_back != Vector2i.ZERO and here.world.is_walkable(tile + here.way_back):
				return here.way_back
		Rule.ACTION_PICK_A_WAY:
			var ways := ways_on(here.world, here.chalk, tile, here.way_back)
			if ways.size() == 1:
				return ways[0]
		Rule.ACTION_STEP_TO_EXIT:
			return exit_way(here.world, tile)
		Rule.ACTION_STEP:
			return here.facing
		Rule.ACTION_HEAD_FOR_EXIT:
			return way_to_exit(here)
	return Vector2i.ZERO


## "Head for the exit" (block 4.33): the first step of the shortest way to the exit over
## tiles the hero's map knows to be open. Chalk is a wall, as for every sense (`ADR-0042`);
## the way back is allowed, since a plan ignores it; equally short ways go in `WAY_ORDER`.
##
## Args:
##     here: Where the hero stands, with its map.
## Returns:
##     The way to step, or `Vector2i.ZERO` when the exit is not known or no known way
##     reaches it.
func way_to_exit(here: Surroundings) -> Vector2i:
	if here.hero_map == null or not here.hero_map.knows_exit():
		return Vector2i.ZERO
	# Steps to the exit from every known open tile, counted back from the exit.
	var exit := here.hero_map.exit_tile()
	var steps := {exit: 0}
	var frontier: Array[Vector2i] = [exit]
	while not frontier.is_empty():
		var tile: Vector2i = frontier.pop_front()
		for direction in WAY_ORDER:
			var next: Vector2i = tile + direction
			if (
				not steps.has(next)
				and here.hero_map.is_known_open(next)
				and not here.chalk.is_marked(next)
			):
				steps[next] = steps[tile] + 1
				frontier.append(next)
	var best := Vector2i.ZERO
	var best_steps := -1
	for direction in WAY_ORDER:
		var next := here.tile() + direction
		if steps.has(next) and (best_steps < 0 or steps[next] < best_steps):
			best = direction
			best_steps = steps[next]
	return best


## The way the hero faces after `rule`'s action: a quarter turn for "turn left" or "turn
## right", else the facing as it is.
func facing_after(rule: Rule, facing: Vector2i) -> Vector2i:
	match rule.action:
		Rule.ACTION_TURN_LEFT:
			return left_of(facing)
		Rule.ACTION_TURN_RIGHT:
			return right_of(facing)
	return facing


## The way to the hero's left when it faces `way` (screen y grows downward): up gives left.
static func left_of(way: Vector2i) -> Vector2i:
	return Vector2i(way.y, -way.x)


## The way to the hero's right when it faces `way`: up gives right.
static func right_of(way: Vector2i) -> Vector2i:
	return Vector2i(-way.y, way.x)


## The way to the exit when it is on a tile next to `tile`, else `Vector2i.ZERO` (block
## 4.24). Chalk and the way back do not matter: the exit is never chalked.
func exit_way(world: GridWorld, tile: Vector2i) -> Vector2i:
	for direction in WAY_ORDER:
		var next := tile + direction
		if world.is_goal(GridPos.new(next.x, next.y)):
			return direction
	return Vector2i.ZERO


## Whether `rule`'s action chalks the hero's tile: a chalk action on an unmarked tile that
## is not the goal.
func chalks(rule: Rule, here: Surroundings) -> bool:
	return (
		rule.action == Rule.ACTION_CHALK_HERE
		and not here.chalk.is_marked(here.tile())
		and not here.world.is_goal(here.position)
	)


## The open neighbours except the way back and chalked tiles.
func ways_on(world: GridWorld, chalk: Chalk, tile: Vector2i, way_back: Vector2i) -> Array[Vector2i]:
	var ways: Array[Vector2i] = []
	for direction in WAY_ORDER:
		var next := tile + direction
		if direction != way_back and world.is_walkable(next) and not chalk.is_marked(next):
			ways.append(direction)
	return ways
