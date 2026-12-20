extends GutTest
## The hero's map in the core (block 4.32, `ADR-0047`; `design/exploring-in-the-dark.md`,
## section 1): what the lamp has lit is what the hero knows, and it changes only by ordered
## core events that name each tile they made known and what it is.

## The test maze, 7 x 5; S starts at (1, 1), G is the exit at (5, 1):
##   # # # # # # #
##   # S . . # G #
##   # . # . # . #
##   # . # . . . #
##   # # # # # # #
const ROWS := ["#######", "#S..#G#", "#.#.#.#", "#.#...#", "#######"]

## Worked by hand: what a lamp of reach 1 lights from (1, 1). Floor within one step of
## walking, (1, 1), (2, 1), (1, 2), and every wall touching one of them, corners included.
## Sorted by row, then column.
const START_REACH_1 := [
	[0, 0, "wall"],
	[1, 0, "wall"],
	[2, 0, "wall"],
	[3, 0, "wall"],
	[0, 1, "wall"],
	[1, 1, "floor"],
	[2, 1, "floor"],
	[0, 2, "wall"],
	[1, 2, "floor"],
	[2, 2, "wall"],
	[0, 3, "wall"],
	[2, 3, "wall"],
]
## What one step right to (2, 1) adds with reach 1: the floor (3, 1) and the walls touching
## it that were not known yet.
const STEP_RIGHT_REACH_1 := [[4, 0, "wall"], [3, 1, "floor"], [4, 1, "wall"], [4, 2, "wall"]]


func _world(rows: Array = ROWS) -> GridWorld:
	var walls: Array[Vector2i] = []
	var start := GridPos.new(0, 0)
	var goal := GridPos.new(0, 0)
	for y in rows.size():
		for x in str(rows[y]).length():
			match str(rows[y])[x]:
				"#":
					walls.append(Vector2i(x, y))
				"S":
					start = GridPos.new(x, y)
				"G":
					goal = GridPos.new(x, y)
	return GridWorld.new(str(rows[0]).length(), rows.size(), start, goal, walls)


func _tiles(spec: Array) -> Array[Dictionary]:
	var tiles: Array[Dictionary] = []
	for entry in spec:
		tiles.append({"x": entry[0], "y": entry[1], "kind": entry[2]})
	return tiles


func _map_events(play: ManualPlay) -> Array[RunEvent]:
	var found: Array[RunEvent] = []
	for event in play.get_events():
		if event.kind == RunEvent.KIND_MAP_GREW:
			found.append(event)
	return found


func _kinds(play: ManualPlay) -> Array[String]:
	var kinds: Array[String] = []
	for event in play.get_events():
		kinds.append(event.kind)
	return kinds


func test_the_run_starts_by_lighting_the_start():
	var play := ManualPlay.new(_world(), MovementService.new(), 1)
	assert_eq(_kinds(play), [RunEvent.KIND_RUN_STARTED, RunEvent.KIND_MAP_GREW])
	var fields := _map_events(play)[0].get_fields()
	assert_eq(fields["cause"], RunEvent.MAP_CAUSE_START)
	assert_eq(fields["tiles"], _tiles(START_REACH_1))
	assert_eq(play.get_reach(), 1)
	assert_eq(play.get_known().size(), START_REACH_1.size())
	assert_eq(play.get_known()[Vector2i(1, 1)], HeroMap.KIND_FLOOR)
	assert_false(play.get_known().has(Vector2i(3, 1)), "two steps away is dark")


func test_a_move_lights_from_the_new_tile_and_names_only_new_tiles():
	var play := ManualPlay.new(_world(), MovementService.new(), 1)
	play.try_move(Vector2i.RIGHT)
	var kinds := _kinds(play)
	assert_eq(kinds.slice(2), [RunEvent.KIND_MOVE, RunEvent.KIND_MAP_GREW], "after the move")
	var fields := _map_events(play)[1].get_fields()
	assert_eq(fields["cause"], RunEvent.MAP_CAUSE_MOVE)
	assert_eq(fields["tiles"], _tiles(STEP_RIGHT_REACH_1))
	# Back left lights nothing new: no event.
	play.try_move(Vector2i.LEFT)
	assert_eq(_map_events(play).size(), 2)
	assert_true(play.get_known().has(Vector2i(3, 1)), "a remembered tile stays known")


func test_a_bump_lights_nothing():
	var play := ManualPlay.new(_world(), MovementService.new(), 1)
	play.try_move(Vector2i.UP)
	assert_eq(_kinds(play).back(), RunEvent.KIND_MOVE)
	assert_eq(_map_events(play).size(), 1)


func test_the_exit_is_known_as_the_exit_and_lit_before_the_goal_event():
	var corridor := ["#####", "#S.G#", "#####"]
	var play := ManualPlay.new(_world(corridor), MovementService.new(), 2)
	assert_eq(play.get_known()[Vector2i(3, 1)], HeroMap.KIND_EXIT)
	var near := ManualPlay.new(_world(corridor), MovementService.new(), 1)
	assert_false(near.get_known().has(Vector2i(3, 1)))
	near.try_move(Vector2i.RIGHT)
	near.try_move(Vector2i.RIGHT)
	var kinds := _kinds(near)
	assert_eq(kinds.back(), RunEvent.KIND_GOAL_REACHED)
	assert_eq(kinds[kinds.size() - 2], RunEvent.KIND_MOVE, "the last step lit nothing new")
	assert_eq(near.get_known()[Vector2i(3, 1)], HeroMap.KIND_EXIT)
	# Push review 2026-12-20-d: a last step that does light something keeps the order move,
	# map_grew, goal_reached. "S . G ." with reach 1: the exit's step lights (4, 1).
	var past := ManualPlay.new(_world(["######", "#S.G.#", "######"]), MovementService.new(), 1)
	past.try_move(Vector2i.RIGHT)
	past.try_move(Vector2i.RIGHT)
	var tail := _kinds(past).slice(-3)
	assert_eq(
		tail, [RunEvent.KIND_MOVE, RunEvent.KIND_MAP_GREW, RunEvent.KIND_GOAL_REACHED], "in order"
	)
	assert_true(past.get_known().has(Vector2i(4, 1)))


func test_a_restart_starts_an_empty_map_with_the_reach_in_use():
	var play := ManualPlay.new(_world(), MovementService.new(), 1)
	play.try_move(Vector2i.RIGHT)
	play.reset()
	assert_eq(play.get_known().size(), START_REACH_1.size(), "only the start's light")
	var events := _map_events(play)
	assert_eq(events.back().get_fields()["tiles"], _tiles(START_REACH_1))
	assert_eq(play.get_reach(), 1)


func test_a_reach_change_between_gos_is_an_event_and_lights_more():
	var play := ManualPlay.new(_world(), MovementService.new(), 1)
	assert_true(play.set_reach(2))
	var kinds := _kinds(play)
	assert_eq(kinds.slice(2), [RunEvent.KIND_REACH_CHANGED, RunEvent.KIND_MAP_GREW])
	assert_eq(play.get_events()[2].get_fields(), {"reach": 2})
	assert_eq(_map_events(play)[1].get_fields()["cause"], RunEvent.MAP_CAUSE_REACH)
	assert_true(play.get_known().has(Vector2i(3, 1)), "two steps away is lit now")
	assert_true(play.set_reach(2), "the same reach again is no change")
	assert_eq(play.get_events().size(), kinds.size(), "and makes no event")
	assert_true(play.set_reach(1))
	assert_true(play.get_known().has(Vector2i(3, 1)), "a smaller lamp forgets nothing")


func test_a_reach_change_during_a_go_is_refused():
	# A corridor, so "only one way on" holds at the start and the Go keeps walking.
	var play := ManualPlay.new(
		_world(["########", "#S....G#", "########"]), MovementService.new(), 1
	)
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	book.set_until_stuck(true)
	play.set_round_limit(30)
	play.set_rules(book)
	play.run_rules()
	assert_true(play.has_passes_left(), "the Go is still running")
	var before := play.get_events().size()
	assert_false(play.set_reach(3))
	assert_eq(play.get_reach(), 1)
	assert_eq(play.get_events().size(), before, "no event")
	# Esc ends the Go: a new reach is accepted again (push review 2026-12-20-d).
	play.stop_repeat()
	assert_true(play.set_reach(3))
	assert_eq(play.get_reach(), 3)
	assert_eq(play.get_events()[before].kind, RunEvent.KIND_REACH_CHANGED)


func test_the_map_returns_copies():
	var play := ManualPlay.new(_world(), MovementService.new(), 1)
	var known := play.get_known()
	known[Vector2i(5, 1)] = HeroMap.KIND_EXIT
	assert_false(play.get_known().has(Vector2i(5, 1)))


func test_hero_map_learns_only_new_tiles_and_sorts_them():
	var world := _world()
	var hero_map := HeroMap.new()
	var lit := {Vector2i(2, 1): true, Vector2i(1, 1): true, Vector2i(0, 0): true}
	var added := hero_map.learn(world, lit)
	assert_eq(
		added,
		[Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 1)] as Array[Vector2i],
		"row, then column"
	)
	assert_eq(hero_map.kind_of(Vector2i(0, 0)), HeroMap.KIND_WALL)
	assert_eq(hero_map.kind_of(Vector2i(3, 3)), "", "unknown")
	assert_eq(hero_map.learn(world, {Vector2i(1, 1): true}), [] as Array[Vector2i])
	hero_map.clear()
	assert_false(hero_map.knows(Vector2i(1, 1)))
