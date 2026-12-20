extends GutTest
## "The exit is known" and "head for the exit" (block 4.33; `design/exploring-in-the-dark.md`,
## section 3, item 1; `ADR-0047`): the exit is on the hero's map, and one step along the
## shortest way over known tiles. Chalk is a wall; the way back is allowed; ties go up,
## right, down, left; with no known route there is no move.

## Two equal routes round a wall, over the top and under the bottom:
##   # # # # #
##   # . . . #
##   # S # G #
##   # . . . #
##   # # # # #
const TWO_ROUTES := ["#####", "#...#", "#S#G#", "#...#", "#####"]
## The 7 x 5 maze of `test_hero_map.gd`: S (1, 1), G (5, 1), eight steps apart.
const LONG := ["#######", "#S..#G#", "#.#.#.#", "#.#...#", "#######"]


func _world(rows: Array) -> GridWorld:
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


## A map that knows everything a lamp of `reach` lights from `from`.
func _map(world: GridWorld, from: Vector2i, reach: int) -> HeroMap:
	var hero_map := HeroMap.new()
	hero_map.learn(world, Lamp.new(reach).lit_tiles(world, from))
	return hero_map


func _here(
	world: GridWorld, at: Vector2i, hero_map: HeroMap, chalk := Chalk.new(), back := Vector2i.ZERO
) -> Surroundings:
	return Surroundings.new(
		world, chalk, GridPos.new(at.x, at.y), back, null, Vector2i.UP, hero_map
	)


func _rule() -> Rule:
	var rule := Rule.new(Rule.CONDITION_EXIT_KNOWN, Rule.ACTION_HEAD_FOR_EXIT)
	rule.enabled = true
	return rule


func test_the_exit_is_known_only_once_the_lamp_has_shown_it():
	var world := _world(LONG)
	var runner := RuleRunner.new()
	var start := Vector2i(1, 1)
	assert_false(runner.holds(_rule(), _here(world, start, _map(world, start, 5))), "8 away")
	assert_true(runner.holds(_rule(), _here(world, start, _map(world, start, 8))))
	assert_false(runner.holds(_rule(), _here(world, start, null)), "no map, no exit")


func test_ties_go_up_first_and_chalk_is_a_wall():
	var world := _world(TWO_ROUTES)
	var runner := RuleRunner.new()
	var start := Vector2i(1, 2)
	var known := _map(world, start, 5)
	assert_eq(runner.way_to_exit(_here(world, start, known)), Vector2i.UP, "two of 4: up first")
	var chalk := Chalk.new()
	chalk.mark(Vector2i(1, 1))
	assert_eq(runner.way_to_exit(_here(world, start, known, chalk)), Vector2i.DOWN, "chalked")
	chalk.mark(Vector2i(1, 3))
	assert_eq(runner.way_to_exit(_here(world, start, known, chalk)), Vector2i.ZERO, "no route")


func test_the_route_may_go_back_the_way_it_came():
	var world := _world(TWO_ROUTES)
	var known := _map(world, Vector2i(1, 2), 5)
	var here := _here(world, Vector2i(1, 2), known, Chalk.new(), Vector2i.UP)
	assert_eq(RuleRunner.new().way_to_exit(here), Vector2i.UP, "back is allowed")


func test_the_route_uses_known_tiles_only():
	var world := _world(LONG)
	# Reach 3 from (3, 2) lights the floor up to (5, 3), but the exit at (5, 1) is 5 away.
	var known := _map(world, Vector2i(3, 2), 3)
	assert_false(known.knows(Vector2i(5, 1)))
	assert_eq(RuleRunner.new().way_to_exit(_here(world, Vector2i(3, 2), known)), Vector2i.ZERO)


# Push review 2026-12-20-d: the exit known, but only by the long way. A route over the real
# maze would go right along the bottom row; the hero knows only the top row.
##   # # # # # # #
##   # . . . . . #     known: the top row, S and G
##   # S . . . G #     unknown: the three tiles between S and G
##   # # # # # # #
func test_the_route_takes_the_known_long_way_not_an_unknown_shortcut():
	var world := _world(["#######", "#.....#", "#S...G#", "#######"])
	var hero_map := HeroMap.new()
	var known := {Vector2i(1, 2): true, Vector2i(5, 2): true}
	for x in range(1, 6):
		known[Vector2i(x, 1)] = true
	hero_map.learn(world, known)
	assert_false(hero_map.knows(Vector2i(2, 2)))
	var here := _here(world, Vector2i(1, 2), hero_map)
	assert_eq(RuleRunner.new().way_to_exit(here), Vector2i.UP, "the known way, six steps")


func test_one_rule_until_stuck_walks_the_shortest_known_way_out():
	var play := ManualPlay.new(_world(LONG), MovementService.new(), 5)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.RIGHT)
	play.try_move(Vector2i.DOWN)
	assert_true(play.get_known().has(Vector2i(5, 1)), "the lamp found the exit from (3, 2)")
	var book := RuleBook.new()
	book.add(_rule())
	book.set_until_stuck(true)
	play.set_round_limit(30)
	play.set_rules(book)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	assert_true(play.is_at_goal())
	var moves: Array[String] = []
	for event in play.get_events():
		if event.kind == RunEvent.KIND_MOVE and event.get_fields()["source"] == "auto":
			moves.append(event.get_fields()["direction"])
	assert_eq(moves, ["down", "right", "right", "up", "up"], "one step each round")


func test_two_such_rules_in_one_pass_make_two_steps():
	var play := ManualPlay.new(_world(LONG), MovementService.new(), 8)
	var book := RuleBook.new()
	book.add(_rule())
	book.add(_rule())
	play.set_rules(book)
	play.run_rules()
	assert_eq(play.get_current_position().x, 3, "two rules acted: two steps right")


func test_with_no_known_route_nothing_moves_and_nothing_changes():
	var play := ManualPlay.new(_world(LONG), MovementService.new(), 1)
	var book := RuleBook.new()
	var rule := Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_HEAD_FOR_EXIT)
	rule.enabled = true
	book.add(rule)
	play.set_rules(book)
	play.try_move(Vector2i.RIGHT)
	var before := play.get_current_position()
	play.run_rules()
	assert_eq(play.get_current_position().x, before.x)
	assert_true(play.is_stuck(), "no move is no progress")


func test_the_cards_have_words_a_sentence_and_a_drawer():
	var catalogue := CardCatalogue.new()
	var known := catalogue.card(Rule.CONDITION_EXIT_KNOWN)
	var head := catalogue.card(Rule.ACTION_HEAD_FOR_EXIT)
	assert_eq(known.words, "exit known")
	assert_eq(known.section, CardCatalogue.SECTION_MEMORY)
	assert_eq(head.words, "head for the exit")
	assert_eq(head.section, CardCatalogue.SECTION_MOVE)
	assert_true(CardCatalogue.SENTENCES.has(Rule.CONDITION_EXIT_KNOWN))
	assert_true(CardCatalogue.SENTENCES.has(Rule.ACTION_HEAD_FOR_EXIT))
	assert_true(Rule.MOVING_ACTIONS.has(Rule.ACTION_HEAD_FOR_EXIT))
