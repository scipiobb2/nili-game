extends GutTest
## The round limit the game ships with (push review, 2026-12-19): a walker on a ring never
## gets stuck, so "repeat until stuck" runs exactly the shipped limit, 500 rounds since the
## owner raised it (block 4.28), and then says so.

const PROGRAM_CONFIG_PATH := "res://src/config/program.tres"
const SHIPPED_LIMIT := 500


##   S . .
##   . # .     a ring round one wall; the goal is walled off below it, so the walk
##   . . .     never ends
##   # # #
##   # # G
func _ring() -> GridWorld:
	var walls: Array[Vector2i] = [
		Vector2i(1, 1),
		Vector2i(0, 3),
		Vector2i(1, 3),
		Vector2i(2, 3),
		Vector2i(0, 4),
		Vector2i(1, 4)
	]
	return GridWorld.new(3, 5, GridPos.new(0, 0), GridPos.new(2, 4), walls)


func test_the_shipped_limit_stops_a_ring_walk_after_500_rounds():
	var limit: int = load(PROGRAM_CONFIG_PATH).round_limit
	assert_eq(limit, SHIPPED_LIMIT)
	var world := _ring()
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	book.set_until_stuck(true)
	var play := ManualPlay.new(world, MovementService.new())
	play.set_round_limit(limit)
	play.try_move(Vector2i.RIGHT)
	play.set_rules(book)
	play.run_rules()
	while play.has_passes_left():
		play.run_next_pass()
	var passes := 0
	var stopped := {}
	for event in play.get_events():
		if event.kind == RunEvent.KIND_PASS_STARTED:
			passes += 1
		elif event.kind == RunEvent.KIND_LOOP_LIMIT_REACHED:
			stopped = event.get_fields()
	assert_eq(passes, SHIPPED_LIMIT, "exactly the limit")
	assert_eq(int(stopped.get("rounds", 0)), SHIPPED_LIMIT, "and the stop says so")
