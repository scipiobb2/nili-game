extends GutTest
## Experiment E2's corridor reflex (block 4.1c): facing, automatic moves, press counting.


## A corridor with a corner and a junction:
##   S . . #
##   # # . #
##   . . . .
##   # # G #
func _world() -> GridWorld:
	var walls: Array[Vector2i] = [
		Vector2i(3, 0),
		Vector2i(0, 1),
		Vector2i(1, 1),
		Vector2i(3, 1),
		Vector2i(0, 3),
		Vector2i(1, 3),
		Vector2i(3, 3),
	]
	return GridWorld.new(4, 4, GridPos.new(0, 0), GridPos.new(2, 3), walls)


func _play(with_reflex: bool) -> ManualPlay:
	var play := ManualPlay.new(_world(), MovementService.new())
	if with_reflex:
		play.set_reflex(CorridorReflex.new())
	return play


func test_facing_follows_every_attempt_even_a_bump():
	var play := _play(false)
	assert_eq(play.get_facing(), Vector2i.ZERO, "no facing before the first move")
	play.try_move(Vector2i.DOWN)
	assert_eq(play.get_facing(), Vector2i.DOWN, "a bump still turns the hero")
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.get_facing(), Vector2i.RIGHT)
	play.reset()
	assert_eq(play.get_facing(), Vector2i.ZERO, "reset clears it")


func test_the_reflex_walks_the_corridor_and_turns_the_corner():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	assert_true(play.get_current_position().equals(GridPos.new(2, 2)), "stops at the junction")
	var route := Route.from_events(play.get_events())
	assert_eq(route.press_count(), 1, "one key press")
	assert_eq(route.automatic_count(), 3, "right, the corner down, then down to the junction")


func test_the_reflex_stops_at_a_junction_dead_end_or_goal():
	var reflex := CorridorReflex.new()
	var world := _world()
	assert_eq(
		reflex.next_direction(world, GridPos.new(2, 2), Vector2i.DOWN), Vector2i.ZERO, "junction"
	)
	assert_eq(
		reflex.next_direction(world, GridPos.new(0, 2), Vector2i.LEFT), Vector2i.ZERO, "dead end"
	)
	assert_eq(reflex.next_direction(world, GridPos.new(2, 3), Vector2i.DOWN), Vector2i.ZERO, "goal")
	assert_eq(
		reflex.next_direction(world, GridPos.new(1, 0), Vector2i.RIGHT), Vector2i.RIGHT, "corridor"
	)
	assert_eq(
		reflex.next_direction(world, GridPos.new(2, 0), Vector2i.RIGHT), Vector2i.DOWN, "corner"
	)


func test_the_reflex_reaches_the_goal_and_records_it():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	assert_true(play.is_at_goal())
	var kinds := []
	for event in play.get_events():
		kinds.append(event.kind)
	assert_eq(kinds[-1], RunEvent.KIND_GOAL_REACHED)


func test_without_the_reflex_nothing_moves_by_itself():
	var play := _play(false)
	play.try_move(Vector2i.RIGHT)
	assert_true(play.get_current_position().equals(GridPos.new(1, 0)))
	assert_eq(Route.from_events(play.get_events()).automatic_count(), 0)


func test_the_step_limit_stops_a_loop():
	# A 3x3 ring round a wall: every tile has one way on, forever.
	var ring := GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(9, 9), [Vector2i(1, 1)])
	var play := ManualPlay.new(ring, MovementService.new())
	play.set_reflex(CorridorReflex.new(20))
	play.try_move(Vector2i.RIGHT)
	assert_eq(Route.from_events(play.get_events()).automatic_count(), 20, "stops at the limit")


func test_the_bear_pays_for_automatic_moves_but_presses_do_not():
	var play := _play(true)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	var score := HandOverScore.score(Route.from_events(play.get_events()), 5, 1.5, 2)
	assert_eq([score.presses, score.bear_cost], [2, 5], "2 presses, 5 moves for the bear")
