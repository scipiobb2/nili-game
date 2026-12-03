extends GutTest


func test_grid_world_tracks_bounds_and_walls():
	var start := GridPos.new(1, 1)
	var goal := GridPos.new(3, 2)
	var walls: Array[Vector2i] = [Vector2i(0, 1), Vector2i(2, 0)]
	var world := GridWorld.new(4, 3, start, goal, walls)

	assert_true(world.is_within_bounds(Vector2i(0, 0)))
	assert_true(world.is_within_bounds(Vector2i(3, 2)))
	assert_true(not world.is_within_bounds(Vector2i(-1, 0)))
	assert_true(not world.is_within_bounds(Vector2i(4, 1)))

	assert_true(world.is_wall(Vector2i(0, 1)), "wall lookup uses provided coordinates")
	assert_true(not world.is_wall(Vector2i(1, 1)), "non-wall tiles stay walkable")
	assert_true(world.is_goal(GridPos.new(3, 2)), "goal position matches definition")
	assert_true(world.is_walkable(Vector2i(1, 1)))
	assert_true(not world.is_walkable(Vector2i(0, 1)), "walls are not walkable")
	assert_true(not world.is_walkable(Vector2i(4, 1)), "out of bounds is not walkable")

	var retrieved_walls: Array[Vector2i] = world.get_walls()
	assert_true(retrieved_walls == walls, "wall getter returns configured walls")
	retrieved_walls.append(Vector2i(3, 3))
	assert_true(not world.is_wall(Vector2i(3, 3)), "wall lookup is not mutated by external changes")
	assert_true(world.is_walkable_pos(GridPos.new(1, 1)))
	assert_true(not world.is_walkable_pos(GridPos.new(0, 1)))


func test_goal_detection_matches_only_goal_tile():
	var start := GridPos.new(0, 0)
	var goal := GridPos.new(2, 1)
	var world := GridWorld.new(4, 3, start, goal, [])

	assert_true(world.is_goal(GridPos.new(2, 1)), "goal detection matches the configured goal tile")
	assert_true(not world.is_goal(GridPos.new(1, 1)), "non-goal tiles should not register as goal")


func test_move_result_represents_outcomes_and_copies_positions():
	var start := GridPos.new(0, 0)
	var destination := GridPos.new(1, 0)
	var moved := MoveResult.moved(start, destination)
	start.x = 5
	destination.y = 3

	assert_true(moved.is_moved())
	assert_true(moved.start.equals(GridPos.new(0, 0)), "start is copied, not referenced")
	assert_true(
		moved.destination.equals(GridPos.new(1, 0)), "destination is copied, not referenced"
	)
	assert_eq(moved.block_reason, MoveResult.BlockReason.NONE)

	var blocked_position := GridPos.new(2, 2)
	var blocked := MoveResult.blocked(blocked_position, MoveResult.BlockReason.WALL)
	blocked_position.x = 9

	assert_true(blocked.is_blocked())
	assert_true(blocked.start.equals(GridPos.new(2, 2)))
	assert_true(blocked.destination.equals(GridPos.new(2, 2)))
	assert_eq(blocked.block_reason, MoveResult.BlockReason.WALL)
