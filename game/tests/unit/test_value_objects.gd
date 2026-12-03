extends GutTest


func test_translation():
	var origin := GridPos.new(1, 2)
	var moved := origin.translated(Vector2i(3, -1))

	assert_true(origin.equals(GridPos.new(1, 2)), "original position retains coordinates")
	assert_true(moved.equals(GridPos.new(4, 1)), "translated position reflects offset")
	assert_true(not moved.equals(origin), "translated position is distinct from original")


func test_string_and_distance():
	var origin := GridPos.new(1, 2)
	var moved := GridPos.new(4, 1)

	assert_eq(origin.as_string(), "GridPos(1, 2)")
	assert_eq(origin.manhattan_distance_to(moved), 4, "manhattan distance matches offset")


func test_vector_supports_approx():
	var start := GridPos.new(0, 0)
	var result := start.translated(Vector2i(1, 1))
	assert_almost_eq(
		Vector2(result.x, result.y), Vector2(1.000001, 0.999999), Vector2(0.00001, 0.00001)
	)
