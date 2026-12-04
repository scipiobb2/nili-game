extends GutTest


func _create_game_root() -> Node2D:
	var scene: PackedScene = load("res://src/views/game_root.tscn")
	var instance: Node2D = scene.instantiate()
	instance.level_data = load("res://src/data/levels/demo_level.tres")
	instance.telemetry_enabled = false
	instance.bear_seconds_per_step = 0.0
	instance._ready()
	return instance


func test_successful_move_updates_hero_and_state():
	var game_root: Node2D = _create_game_root()

	var start: GridPos = game_root.get_current_grid_position()
	game_root._on_move_attempted(Vector2i.DOWN)
	var after_move: GridPos = game_root.get_current_grid_position()

	assert_true(
		Vector2i(after_move.x, after_move.y) != Vector2i(start.x, start.y),
		"hero moves on open tile"
	)

	var hero_view: HeroView = game_root.get_node("WorldView/HeroView")
	var hero_grid: GridPos = hero_view.get_grid_position()
	assert_eq(
		Vector2i(hero_grid.x, hero_grid.y),
		Vector2i(after_move.x, after_move.y),
		"view follows domain position"
	)
	game_root.free()


func test_blocked_move_does_not_change_position():
	var game_root: Node2D = _create_game_root()

	var start: GridPos = game_root.get_current_grid_position()
	game_root._on_move_attempted(Vector2i.RIGHT)
	var after_move: GridPos = game_root.get_current_grid_position()

	assert_eq(
		Vector2i(after_move.x, after_move.y),
		Vector2i(start.x, start.y),
		"blocked move keeps hero in place"
	)
	game_root.free()


func test_cutting_a_bump_before_the_bear_walks_drops_it_from_the_bears_walk():
	var game_root: Node2D = _create_game_root()
	var start: GridPos = game_root.get_current_grid_position()
	game_root._on_move_attempted(Vector2i.RIGHT)
	var after_bump: GridPos = game_root.get_current_grid_position()
	assert_true(after_bump.equals(start), "the demo level blocks right at the start")
	# Demo level: start (1, 1), goal (4, 3), walls (2, 1), (2, 2), (3, 3).
	var path := [
		Vector2i.UP,
		Vector2i.RIGHT,
		Vector2i.RIGHT,
		Vector2i.DOWN,
		Vector2i.DOWN,
		Vector2i.RIGHT,
		Vector2i.DOWN
	]
	for direction in path:
		game_root._on_move_attempted(direction)
	assert_true(game_root._has_won, "reached the goal")
	game_root._on_cut_requested(0, 0)
	assert_eq(game_root._bear_route.bump_count(), 0, "the bump is cut")
	assert_eq(game_root._walked_route.bump_count(), 1, "the walked route keeps it")
	game_root.free()
