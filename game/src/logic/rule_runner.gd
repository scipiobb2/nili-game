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
##     world: The level, for walls and bounds.
##     chalk: The marks; chalked tiles count as walls.
##     position: Where the hero stands.
##     way_back: The way to the tile the hero came from, or `Vector2i.ZERO` before its
##         first move (`ADR-0030`).
##     crumbs: The breadcrumbs (block 4.23); none means no tile has been visited before.
## Returns:
##     True when the condition holds.
func holds(
	rule: Rule,
	world: GridWorld,
	chalk: Chalk,
	position: GridPos,
	way_back: Vector2i,
	crumbs: Crumbs = null
) -> bool:
	if world.is_goal(position):
		return false
	var tile := Vector2i(position.x, position.y)
	match rule.condition:
		Rule.CONDITION_ONE_WAY_ON:
			return ways_on(world, chalk, tile, way_back).size() == 1
		Rule.CONDITION_DEAD_END:
			return ways_on(world, chalk, tile, way_back).is_empty()
		Rule.CONDITION_AT_CROSSROADS:
			return ways_on(world, chalk, tile, way_back).size() >= 2
		Rule.CONDITION_EXIT_NEXT_TO_ME:
			return exit_way(world, tile) != Vector2i.ZERO
		Rule.CONDITION_BEEN_HERE:
			# This arrival is one visit; an earlier one makes two.
			return crumbs != null and crumbs.visits(tile) >= 2
		Rule.CONDITION_LEADS_NOWHERE:
			var unchalked := 0
			for direction in WAY_ORDER:
				var next := tile + direction
				if world.is_walkable(next) and not chalk.is_marked(next):
					unchalked += 1
			return unchalked <= 1
	return false


## The way `rule`'s action moves the hero, or `Vector2i.ZERO` for no move: a chalk action,
## "take it" with no single way on, or "turn back" with no way back. "Pick a way" with one
## way on takes it; with two or more it needs the dice, so `ManualPlay` rolls for it.
func move_for(
	rule: Rule, world: GridWorld, chalk: Chalk, position: GridPos, way_back: Vector2i
) -> Vector2i:
	var tile := Vector2i(position.x, position.y)
	match rule.action:
		Rule.ACTION_TAKE_THAT_WAY:
			var ways := ways_on(world, chalk, tile, way_back)
			if ways.size() == 1:
				return ways[0]
		Rule.ACTION_TURN_BACK:
			if way_back != Vector2i.ZERO and world.is_walkable(tile + way_back):
				return way_back
		Rule.ACTION_PICK_A_WAY:
			var ways := ways_on(world, chalk, tile, way_back)
			if ways.size() == 1:
				return ways[0]
		Rule.ACTION_STEP_TO_EXIT:
			return exit_way(world, tile)
	return Vector2i.ZERO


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
func chalks(rule: Rule, world: GridWorld, chalk: Chalk, position: GridPos) -> bool:
	return (
		rule.action == Rule.ACTION_CHALK_HERE
		and not chalk.is_marked(Vector2i(position.x, position.y))
		and not world.is_goal(position)
	)


## The open neighbours except the way back and chalked tiles.
func ways_on(world: GridWorld, chalk: Chalk, tile: Vector2i, way_back: Vector2i) -> Array[Vector2i]:
	var ways: Array[Vector2i] = []
	for direction in WAY_ORDER:
		var next := tile + direction
		if direction != way_back and world.is_walkable(next) and not chalk.is_marked(next):
			ways.append(direction)
	return ways
