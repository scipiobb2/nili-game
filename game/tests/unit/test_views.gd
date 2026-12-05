extends GutTest
## View behaviour that the play check would show only by chance: the route after a resize,
## and the bear's step signals.


func test_the_route_follows_a_new_tile_size():
	var view := WorldView.new()
	view.tile_size = 32.0
	var tiles: Array[GridPos] = [GridPos.new(0, 0), GridPos.new(1, 1)]
	view.set_route(tiles)
	view.tile_size = 16.0
	assert_eq(view.get_route_points()[1], Vector2(24, 24), "tile (1, 1) at 16 pixels a tile")
	view.free()


func test_the_bear_signals_each_step_before_and_after_it():
	var bear := BearView.new()
	var heard := []
	bear.step_started.connect(func(index: int): heard.append("start %d" % index))
	bear.acted.connect(func(index: int): heard.append("done %d" % index))
	var actions: Array[Route.Action] = [
		Route.Action.new(Vector2i.RIGHT, true, GridPos.new(0, 0), GridPos.new(1, 0)),
		Route.Action.new(Vector2i.RIGHT, true, GridPos.new(1, 0), GridPos.new(2, 0)),
	]
	bear.walk(GridPos.new(0, 0), actions, 0.0)
	assert_eq(
		heard, ["start 0", "done 0", "start 1", "done 1"], "the cell lights as the step starts"
	)
	bear.free()
