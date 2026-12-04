extends GutTest
## The core's event stream (block 3.1): what ManualPlay records, and the field names that
## cross into telemetry (`design/telemetry.md`).


## 3x3, start (0,0), goal (2,0), a wall at (1,1).
func _play() -> ManualPlay:
	var world := GridWorld.new(3, 3, GridPos.new(0, 0), GridPos.new(2, 0), [Vector2i(1, 1)])
	return ManualPlay.new(world, MovementService.new())


func _sorted_keys(event: RunEvent) -> Array:
	var keys := event.get_fields().keys()
	keys.sort()
	return keys


func test_a_new_play_opens_a_run():
	var events := _play().get_events()
	assert_eq(events.size(), 1, "one event at the start")
	assert_eq(events[0].kind, RunEvent.KIND_RUN_STARTED)
	assert_eq(events[0].get_fields()["entry"], RunEvent.ENTRY_START)
	assert_eq(events[0].get_fields()["start"], {"x": 0, "y": 0})
	assert_eq(events[0].get_fields()["goal"], {"x": 2, "y": 0})


func test_moves_record_both_positions_and_the_outcome():
	var play := _play()
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	var events := play.get_events()

	var moved: Dictionary = events[1].get_fields()
	assert_eq(moved["sequence_index"], 0)
	assert_eq(moved["direction"], "right")
	assert_eq(moved["outcome"], "moved")
	assert_eq(moved["position_before"], {"x": 0, "y": 0})
	assert_eq(moved["position_after"], {"x": 1, "y": 0})
	assert_eq(moved["blocked_reason"], "none")

	var blocked: Dictionary = events[2].get_fields()
	assert_eq(blocked["sequence_index"], 1)
	assert_eq(blocked["outcome"], "blocked")
	assert_eq(blocked["blocked_reason"], "wall")
	assert_eq(blocked["position_after"], {"x": 1, "y": 0}, "a blocked move stays put")


func test_reaching_the_goal_adds_goal_reached_with_steps():
	var play := _play()
	play.try_move(Vector2i.UP)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.RIGHT)
	var events := play.get_events()
	assert_eq(events.size(), 5, "start, three moves, goal")
	assert_eq(events[1].get_fields()["blocked_reason"], "bounds")
	assert_eq(events[4].kind, RunEvent.KIND_GOAL_REACHED)
	assert_eq(events[4].get_fields()["steps_taken"], 3, "blocked attempts count as steps")


func test_reset_starts_a_new_run_and_restarts_the_count():
	var play := _play()
	play.try_move(Vector2i.RIGHT)
	play.reset()
	play.try_move(Vector2i.DOWN)
	var events := play.get_events()
	assert_eq(events[2].kind, RunEvent.KIND_RUN_STARTED)
	assert_eq(events[2].get_fields()["entry"], RunEvent.ENTRY_RESTART)
	assert_eq(events[3].get_fields()["sequence_index"], 0, "count restarts with the run")
	assert_eq(events[3].get_fields()["position_before"], {"x": 0, "y": 0})


func test_take_new_events_delivers_each_event_once():
	var play := _play()
	assert_eq(play.take_new_events().size(), 1, "the opening event")
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.take_new_events().size(), 1, "only the new move")
	assert_eq(play.take_new_events().size(), 0, "nothing twice")
	assert_eq(play.get_events().size(), 2, "the full stream is kept")


func test_the_same_moves_give_the_same_stream():
	var lines := []
	for attempt in 2:
		var play := _play()
		for direction in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i(1, 1)]:
			play.try_move(direction)
		var text := []
		for event in play.get_events():
			text.append(event.to_json())
		lines.append("\n".join(text))
	assert_eq(lines[0], lines[1], "deterministic stream (core-rule 9)")


func test_field_names_are_fixed():
	var play := _play()
	play.try_move(Vector2i.UP)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.RIGHT)
	var events := play.get_events()
	assert_eq(_sorted_keys(events[0]), ["entry", "goal", "level_height", "level_width", "start"])
	assert_eq(
		_sorted_keys(events[1]),
		[
			"blocked_reason",
			"direction",
			"outcome",
			"position_after",
			"position_before",
			"sequence_index",
			"source"
		]
	)
	assert_eq(_sorted_keys(events[4]), ["steps_taken"])


func test_invalid_offsets_are_named_invalid():
	var play := _play()
	play.try_move(Vector2i(1, 1))
	var fields: Dictionary = play.get_events()[1].get_fields()
	assert_eq(fields["direction"], "invalid")
	assert_eq(fields["blocked_reason"], "unknown")


func test_moves_record_their_source():
	var play := _play()
	play.try_move(Vector2i.RIGHT)
	assert_eq(play.get_events()[1].get_fields()["source"], RunEvent.SOURCE_MANUAL)
