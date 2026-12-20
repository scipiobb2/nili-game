extends MazeTest
## The view angles and the 3D peek (blocks 4.18 and 4.19, `ADR-0039`).


func test_top_view_is_the_identity_and_flat() -> void:
	var top := ViewAngle.of(ViewAngle.Kind.TOP, _config())
	assert_true(top.is_flat())
	assert_eq(top.project(Vector2(3, 4)), Vector2(3, 4))
	assert_eq(top.screen_bounds(Vector2(10, 6), 1.0), Rect2(0, 0, 10, 6))


func test_tilted_squashes_and_lifts_walls_straight_up() -> void:
	var config := _config()
	var tilted := ViewAngle.of(ViewAngle.Kind.TILTED, config)
	assert_almost_eq(tilted.project(Vector2(2, 10)).y, 10.0 * config.tilted_squash, 0.0001)
	assert_almost_eq(tilted.project(Vector2(2, 10)).x, 2.0, 0.0001)
	# A lift of the wall's height on screen is that height over the squash in maze pixels.
	var lift := tilted.wall_lift(10.0)
	assert_almost_eq(lift.x, 0.0, 0.0001)
	assert_almost_eq(lift.y, -config.wall_height * 10.0 / config.tilted_squash, 0.0001)
	assert_almost_eq(tilted.project(lift).y, -config.wall_height * 10.0, 0.0001)
	var bounds := tilted.screen_bounds(Vector2(10, 6), 1.0)
	assert_almost_eq(bounds.position.y, -config.wall_height, 0.0001, "room for the wall tops")


func test_diamond_turns_up_to_up_and_right() -> void:
	var diamond := ViewAngle.of(ViewAngle.Kind.DIAMOND, _config())
	var up := diamond.screen_direction(Vector2i.UP)
	assert_gt(up.x, 0.0, "Up goes right")
	assert_lt(up.y, 0.0, "and up")
	var right := diamond.screen_direction(Vector2i.RIGHT)
	assert_gt(right.x, 0.0)
	assert_gt(right.y, 0.0, "Right goes down and right")
	var bounds := diamond.screen_bounds(Vector2(10, 10), 1.0)
	assert_lt(bounds.position.x, 0.0, "the left corner turns past the origin")


func test_raised_block_shows_only_faces_seen_face_on() -> void:
	var painter := BlockWallPainter.new()
	var tilted := ViewAngle.of(ViewAngle.Kind.TILTED, _config())
	# Straight up: the left and right sides are seen edge-on.
	var faces := painter.raised_faces(Vector2i(2, 3), 10.0, tilted.wall_lift(10.0))
	assert_eq(faces.size(), 3, "the far and near sides, then the top")
	assert_eq(faces[-1][0], Vector2(20, 30) + tilted.wall_lift(10.0), "the top face comes last")
	var diamond := ViewAngle.of(ViewAngle.Kind.DIAMOND, _config())
	assert_eq(painter.raised_faces(Vector2i(2, 3), 10.0, diamond.wall_lift(10.0)).size(), 5)
	assert_true(painter.can_raise())
	assert_false(LineWallPainter.new().can_raise(), "line looks stay flat")


func test_raised_walls_come_far_first_and_hidden_ones_are_left_out() -> void:
	var view := WorldView.new()
	view.set_world(world_from(BRANCH_ROWS))
	view.set_view(ViewAngle.of(ViewAngle.Kind.TILTED, _config()))
	assert_true(view.draws_raised_walls())
	var walls := view.raised_walls_in_order()
	assert_eq(walls.size(), world_from(BRANCH_ROWS).get_walls().size())
	assert_eq(walls[0], Vector2i(0, 0), "the top row is farthest")
	assert_eq(walls[-1], Vector2i(8, 4), "the bottom-right corner is nearest")
	view.set_sight(Sight.new(Sight.Mode.LAMP_ONLY, Lamp.new(1)))
	view.get_sight().look_from(world_from(BRANCH_ROWS), Vector2i(1, 1))
	var shown := view.raised_walls_in_order()
	assert_true(shown.has(Vector2i(0, 0)), "lit by the lamp")
	assert_false(shown.has(Vector2i(8, 4)), "in the dark: no top through the fog")
	view.set_view(ViewAngle.of(ViewAngle.Kind.TOP, _config()))
	assert_false(view.draws_raised_walls(), "flat from above")
	view.free()


func test_lab_view_row_marks_the_choice_and_shows_the_compass_for_diamond() -> void:
	var config := _config()
	var lab := MazeLab.new(config, MazeAnalyzer.new(config))
	watch_signals(lab)
	assert_eq(lab.get_view_buttons()[0].text, MazeLab.CHOSEN_MARK + "Top")
	assert_false(lab.get_compass().visible)
	lab.get_view_buttons()[ViewAngle.Kind.DIAMOND].pressed.emit()
	assert_signal_emitted_with_parameters(lab, "view_changed", [ViewAngle.Kind.DIAMOND])
	assert_true(lab.get_compass().visible, "Diamond turns the keys, so the compass shows")
	assert_gt(lab.get_compass().arrow_direction(Vector2i.UP).x, 0.0, "the compass turns too")
	lab.get_view_buttons()[MazeLab.VIEW_PEEK].pressed.emit()
	assert_false(lab.get_compass().visible)
	assert_eq(lab.get_view_buttons()[MazeLab.VIEW_PEEK].text, MazeLab.CHOSEN_MARK + "3D peek")
	lab.free()


func test_peek_builds_every_wall_and_the_ball_follows_the_hero() -> void:
	var world := world_from(BRANCH_ROWS)
	var board := WorldView.new()
	board.tile_size = 10.0
	board.set_world(world)
	var hero := HeroView.new()
	hero.tile_size = 10.0
	hero.set_grid_position(GridPos.new(3, 2))
	var peek := Maze3DPeek.new()
	peek.show_world(world, load("res://src/data/styles/blocks.tres"), hero, board)
	assert_eq(peek.wall_count(), world.get_walls().size())
	assert_eq(peek.hero_tile_position(), Vector2(1, 1), "at the start until it follows")
	peek.follow_hero()
	assert_eq(peek.hero_tile_position(), Vector2(3, 2))
	peek.free()
	hero.free()
	board.free()


func _config() -> MazeConfig:
	return load("res://src/config/maze.tres")


# Push review, 2026-12-19: over standing walls, chalk and the route come after the walls;
# flat, the old order holds.
func test_standing_walls_never_hide_chalk_or_the_route() -> void:
	var view := WorldView.new()
	view.set_world(world_from(BRANCH_ROWS))
	var flat := view.draw_layers()
	assert_lt(flat.find(WorldView.LAYER_WALLS), flat.find(WorldView.LAYER_CHALK))
	assert_eq(flat[-1], WorldView.LAYER_FOG, "flat: fog over everything")
	view.set_view(ViewAngle.of(ViewAngle.Kind.DIAMOND, _config()))
	var raised := view.draw_layers()
	var walls := raised.find(WorldView.LAYER_RAISED_WALLS)
	assert_gt(walls, raised.find(WorldView.LAYER_FOG), "walls after the fog")
	assert_gt(raised.find(WorldView.LAYER_CHALK), walls, "chalk above the walls")
	assert_gt(raised.find(WorldView.LAYER_ROUTE), walls, "the route above the walls")
	assert_false(raised.has(WorldView.LAYER_WALLS), "no flat walls under the standing ones")
	view.free()


# Push review, 2026-12-19: the lamp follows a hero that is not a child of the board. Block
# 4.32 (`ADR-0047`): what stays on the map is the core's, never the view's own memory.
func test_the_lamp_follows_a_watched_hero_and_only_the_heros_map_stays() -> void:
	var world := world_from(BRANCH_ROWS)
	var board := WorldView.new()
	board.tile_size = 10.0
	board.set_world(world)
	board.set_sight(Sight.new(Sight.Mode.LAMP_REMEMBERED, Lamp.new(1)))
	var hero := HeroView.new()
	hero.tile_size = 10.0
	board.watch_hero(hero)
	var walk: Array[GridPos] = [GridPos.new(2, 1), GridPos.new(3, 1), GridPos.new(4, 1)]
	hero.move_along(walk, 0.0)
	board._process(0.0)
	assert_false(board.get_sight().is_hidden(Vector2i(5, 1)), "lit now: the lamp is at (4, 1)")
	assert_true(board.get_sight().is_hidden(Vector2i(2, 1)), "the view remembers nothing")
	board.learn_tiles([Vector2i(2, 1), Vector2i(3, 2)] as Array[Vector2i])
	assert_true(board.get_sight().is_dimmed(Vector2i(2, 1)), "the map's tile: dimmed")
	assert_true(board.get_sight().is_dimmed(Vector2i(3, 2)))
	board.show_known({Vector2i(3, 2): HeroMap.KIND_FLOOR})
	assert_true(board.get_sight().is_hidden(Vector2i(2, 1)), "the core's map replaces it")
	assert_true(board.get_sight().is_dimmed(Vector2i(3, 2)))
	# In the full map the map still grows, and shows once the lamp is back.
	board.set_sight(Sight.new(Sight.Mode.FULL, Lamp.new(1)))
	board.learn_tiles([Vector2i(6, 1)] as Array[Vector2i])
	board.set_sight(Sight.new(Sight.Mode.LAMP_REMEMBERED, Lamp.new(1)))
	assert_false(board.get_sight().is_hidden(Vector2i(6, 1)))
	hero.free()
	board.free()
