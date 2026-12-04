extends RefCounted
class_name CorridorReflex
## Experiment E2's reflex (`design/concept.md`): when the hero has exactly one way on, not
## counting the way it came, it takes it. That covers corridors and single corners, the
## owner's example "if right and ahead are blocked, go left". It senses only the tiles next
## to the hero (`ADR-0011`) and uses the hero's facing (`ADR-0010`).

## The most automatic moves in a row, so a hand-made loop can never run forever.
var max_steps: int


func _init(max_steps_in_a_row: int = 500):
	max_steps = max_steps_in_a_row


## Picks the next automatic move, if there is exactly one.
##
## Args:
##     world: The level, for walls and bounds.
##     position: Where the hero stands.
##     facing: The way the hero faces; the way back is its opposite.
## Returns:
##     The single way on, or `Vector2i.ZERO` at a junction, a dead end or the goal.
func next_direction(world: GridWorld, position: GridPos, facing: Vector2i) -> Vector2i:
	if world.is_goal(position):
		return Vector2i.ZERO
	var tile := Vector2i(position.x, position.y)
	var ways: Array[Vector2i] = []
	for direction in MazeGenerator.DIRECTIONS:
		if direction != -facing and world.is_walkable(tile + direction):
			ways.append(direction)
	return ways[0] if ways.size() == 1 else Vector2i.ZERO
