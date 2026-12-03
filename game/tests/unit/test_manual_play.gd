extends GutTest


func build_world(
	width: int, height: int, start: GridPos, goal: GridPos, walls: Array[Vector2i] = []
) -> GridWorld:
	return GridWorld.new(width, height, start, goal, walls)


func test_defaults_to_world_start():
	var world := build_world(3, 3, GridPos.new(1, 1), GridPos.new(2, 2))
	var play := ManualPlay.new(world, MovementService.new())

	assert_true(
		play.get_current_position().equals(world.start), "current position starts at world.start"
	)


func test_try_move_updates_position_on_success():
	var world := build_world(3, 3, GridPos.new(0, 0), GridPos.new(2, 2))
	var play := ManualPlay.new(world, MovementService.new())

	var result := play.try_move(Vector2i.RIGHT)

	assert_true(result.is_moved(), "move should succeed")
	assert_true(
		play.get_current_position().equals(GridPos.new(1, 0)), "position updated after move"
	)


func test_try_move_keeps_position_when_blocked():
	var world := build_world(3, 3, GridPos.new(1, 1), GridPos.new(2, 2), [Vector2i(2, 1)])
	var play := ManualPlay.new(world, MovementService.new())

	var result := play.try_move(Vector2i.RIGHT)

	assert_true(result.is_blocked(), "blocked move reported")
	assert_true(
		play.get_current_position().equals(GridPos.new(1, 1)),
		"position unchanged after blocked move"
	)


func test_reset_restores_start_position():
	var world := build_world(4, 4, GridPos.new(1, 1), GridPos.new(3, 3))
	var play := ManualPlay.new(world, MovementService.new())

	play.try_move(Vector2i.DOWN)
	assert_true(
		play.get_current_position().equals(GridPos.new(1, 2)), "position moved before reset"
	)

	play.reset()

	assert_true(
		play.get_current_position().equals(GridPos.new(1, 1)), "reset returns to initial position"
	)


func test_get_current_position_returns_a_copy():
	var world := build_world(3, 3, GridPos.new(0, 0), GridPos.new(2, 2))
	var play := ManualPlay.new(world, MovementService.new())

	var position := play.get_current_position()
	position.x = 5

	assert_true(
		play.get_current_position().equals(GridPos.new(0, 0)),
		"editing the returned copy does not move the hero"
	)
