extends RefCounted
class_name RuleRunner
## Runs the hero's rules for one step (experiments E2 and E3). Top to bottom: a chalk
## action marks the tile and the next rule is read; a moving action ends the step. When no
## rule moves the hero, it waits for the player.
##
## "Ways on" are the open neighbours except the way back and chalked tiles. With the
## starter rules this seals dead branches: the hero chalks a dead end, turns back, chalks
## each tile of the branch on the way out (each then leads nowhere), and stops at the
## junction, or walks on if only one unchalked way is left.


## The result of one step: the tiles chalked, and the move to make (`Vector2i.ZERO`: none).
class Step:
	var chalked: Array[Vector2i] = []
	var direction := Vector2i.ZERO


## The most automatic moves in a row, so a hand-made loop can never run forever.
var max_steps: int


func _init(max_steps_in_a_row: int = 500):
	max_steps = max_steps_in_a_row


## Decides one step and applies its chalk marks.
##
## Args:
##     world: The level, for walls and bounds.
##     chalk: The marks; chalk actions add to it.
##     position: Where the hero stands.
##     facing: The way the hero faces; the way back is its opposite.
##     rules: The rules to run, in order (switched-off rules already left out).
## Returns:
##     The chalked tiles and the move to make.
func decide(
	world: GridWorld, chalk: Chalk, position: GridPos, facing: Vector2i, rules: Array[Rule]
) -> Step:
	var step := Step.new()
	var tile := Vector2i(position.x, position.y)
	for rule in rules:
		if not _holds(rule.condition, world, chalk, tile, facing):
			continue
		match rule.action:
			Rule.ACTION_CHALK_HERE:
				if not chalk.is_marked(tile) and not world.is_goal(position):
					chalk.mark(tile)
					step.chalked.append(tile)
			Rule.ACTION_TAKE_THAT_WAY:
				var ways := ways_on(world, chalk, tile, facing)
				if ways.size() == 1:
					step.direction = ways[0]
					return step
			Rule.ACTION_TURN_BACK:
				if facing != Vector2i.ZERO and world.is_walkable(tile - facing):
					step.direction = -facing
					return step
	return step


## The open neighbours except the way back and chalked tiles.
func ways_on(world: GridWorld, chalk: Chalk, tile: Vector2i, facing: Vector2i) -> Array[Vector2i]:
	var ways: Array[Vector2i] = []
	for direction in MazeGenerator.DIRECTIONS:
		var next := tile + direction
		if direction != -facing and world.is_walkable(next) and not chalk.is_marked(next):
			ways.append(direction)
	return ways


func _holds(
	condition: String, world: GridWorld, chalk: Chalk, tile: Vector2i, facing: Vector2i
) -> bool:
	if world.is_goal(GridPos.new(tile.x, tile.y)):
		return false
	match condition:
		Rule.CONDITION_ONE_WAY_ON:
			return ways_on(world, chalk, tile, facing).size() == 1
		Rule.CONDITION_DEAD_END:
			return ways_on(world, chalk, tile, facing).is_empty()
		Rule.CONDITION_LEADS_NOWHERE:
			var unchalked := 0
			for direction in MazeGenerator.DIRECTIONS:
				var next := tile + direction
				if world.is_walkable(next) and not chalk.is_marked(next):
					unchalked += 1
			return unchalked <= 1
	return false
