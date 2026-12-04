extends Node2D
## The entry scene: plays a level by hand and, at the exit, hands the route to the bear
## (experiment E1, `design/concept.md`). Views only: the rules live in `ManualPlay`, the
## scoring in `HandOverScore`.

## The E1 mazes, in order; "Next maze" moves along and wraps round.
const LEVEL_PATHS: Array[String] = [
	"res://src/data/levels/e1_maze_1.tres",
	"res://src/data/levels/e1_maze_2.tres",
	"res://src/data/levels/e1_maze_3.tres",
]
const SCORING_PATH := "res://src/config/scoring.tres"
## Screen space kept free for the log panel on the right, and the margin round the maze.
const SIDE_PANEL_WIDTH := 300.0
const MARGIN := 16.0
const MIN_TILE_SIZE := 8.0
## Used before the scene is in a tree (some tests call `_ready` directly).
const FALLBACK_VIEWPORT := Vector2(1152, 648)

## A fixed level (tests set one); when empty, the scene plays `LEVEL_PATHS`.
@export var level_data: LevelData
## Off in tests, so scene tests write no telemetry files.
@export var telemetry_enabled := true
## How long the bear takes per tile; 0 finishes the walk at once (tests).
@export var bear_seconds_per_step := 0.12

var _manual_play: ManualPlay
var _level_config: LevelData
var _level_index := 0
var _has_won := false
var _telemetry: TelemetrySink
var _bear_view: BearView
var _bear_route: Route

@onready var _input_adapter: ManualInputAdapter = $ManualInputAdapter
@onready var _world_view: WorldView = $WorldView
@onready var _hero_view: HeroView = $WorldView/HeroView
@onready var _action_log: ActionLog = $HUD/ActionLog
@onready var _win_overlay: WinOverlay = $HUD/WinOverlay


func _ready() -> void:
	_bear_view = BearView.new()
	_bear_view.visible = false
	_world_view.add_child(_bear_view)
	_bear_view.stepped.connect(_on_bear_stepped)
	_bear_view.walk_finished.connect(_on_bear_finished)
	_connect_input()
	_initialize_world()
	_sync_hero_to_state()


func _connect_input() -> void:
	_input_adapter.move_attempted.connect(_on_move_attempted)
	_input_adapter.restart_requested.connect(_on_restart_requested)
	if _win_overlay != null:
		_win_overlay.replay_pressed.connect(_on_replay_requested)
		_win_overlay.next_pressed.connect(_on_next_requested)


func _initialize_world() -> void:
	_level_config = _load_level_data()
	var world := _level_config.create_world()
	_manual_play = ManualPlay.new(world, MovementService.new())
	if telemetry_enabled:
		if _telemetry == null:
			_telemetry = TelemetrySink.for_this_build(_level_id())
		else:
			_telemetry.change_level(_level_id())
	_forward_events()

	var tile := _level_config.tile_size
	if tile <= 0.0:
		tile = _fitted_tile_size(world)
		_world_view.position = Vector2(MARGIN, MARGIN)
	_world_view.tile_size = tile
	_world_view.set_world(world)
	_hero_view.tile_size = tile
	_bear_view.tile_size = tile
	_bear_view.hide_bear()
	_action_log.clear_entries()


func _fitted_tile_size(world: GridWorld) -> float:
	var viewport := get_viewport_rect().size if is_inside_tree() else FALLBACK_VIEWPORT
	var available := viewport - Vector2(SIDE_PANEL_WIDTH + 2 * MARGIN, 2 * MARGIN)
	return maxf(floorf(minf(available.x / world.width, available.y / world.height)), MIN_TILE_SIZE)


func _load_level_data() -> LevelData:
	if level_data != null:
		return level_data
	var loaded_level: LevelData = load(LEVEL_PATHS[_level_index])
	if loaded_level == null:
		push_error("Unable to load level data at %s" % LEVEL_PATHS[_level_index])
		return LevelData.new()
	return loaded_level


func _on_move_attempted(direction: Vector2i) -> void:
	if _manual_play == null:
		return
	if _has_won:
		return

	var result := _manual_play.try_move(direction)
	_forward_events()
	_action_log.add_entry(direction, result)

	if result.is_blocked():
		_hero_view.play_bonk(direction)
	elif result.is_moved():
		_sync_hero_to_state()
		if _manual_play.is_at_goal():
			_action_log.add_goal_entry()
			_hand_over_to_bear()


func _on_restart_requested() -> void:
	_reset_run()


func _on_replay_requested() -> void:
	_reset_run()


func _on_next_requested() -> void:
	_hide_win_overlay()
	if level_data == null:
		_level_index = (_level_index + 1) % LEVEL_PATHS.size()
		_initialize_world()
		_sync_hero_to_state()
	else:
		_reset_run()


func _reset_run() -> void:
	if _manual_play == null:
		return

	_hide_win_overlay()
	_bear_view.hide_bear()
	_manual_play.reset()
	_forward_events()
	_action_log.clear_entries()
	_sync_hero_to_state()


## The hero reached the exit: the bear walks the route the player took, and the log
## replays the bear's commands one by one.
func _hand_over_to_bear() -> void:
	_has_won = true
	_bear_route = Route.from_events(_manual_play.get_events())
	_action_log.add_line("The bear follows your map:")
	_bear_view.walk(_bear_route.get_tiles(), bear_seconds_per_step)


func _on_bear_stepped(index: int) -> void:
	var tiles := _bear_route.get_tiles()
	var step := Vector2i(tiles[index].x - tiles[index - 1].x, tiles[index].y - tiles[index - 1].y)
	_action_log.add_line("bear: %s()" % ("move_" + RunEvent.direction_name(step)))


func _on_bear_finished() -> void:
	var world := _level_config.create_world()
	var shortest := PathFinder.new().shortest_steps(world, world.start, world.goal)
	var config: ScoringConfig = load(SCORING_PATH)
	var score := HandOverScore.score(_bear_route, shortest, config.two_star_ratio)
	var titles := {
		3: "The bear is delighted!", 2: "The bear is happy.", 1: "The bear is home, but tired."
	}
	_win_overlay.set_result(
		"%s  (%d of 3 stars)" % [titles[score.stars], score.stars],
		(
			"Your key presses: %d\nBear's steps: %d   Best possible: %d"
			% [score.presses, score.bear_steps, score.best_steps]
		)
	)
	_win_overlay.show_overlay()


func _sync_hero_to_state() -> void:
	_hero_view.set_grid_position(_manual_play.get_current_position())


func get_current_grid_position() -> GridPos:
	if _manual_play == null:
		return GridPos.new()
	return _manual_play.get_current_position()


func _hide_win_overlay() -> void:
	_has_won = false
	if _win_overlay != null:
		_win_overlay.hide_overlay()


## Sends new core events to telemetry right away: the sink stamps time on arrival.
func _forward_events() -> void:
	var events := _manual_play.take_new_events()
	if _telemetry != null:
		_telemetry.record(events)


func _level_id() -> String:
	if _level_config != null and _level_config.resource_path != "":
		return _level_config.resource_path.get_file().get_basename()
	return "unsaved"


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _telemetry != null:
		_telemetry.close("quit")
