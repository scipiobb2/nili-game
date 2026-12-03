extends Node2D

@onready var _input_adapter: ManualInputAdapter = $ManualInputAdapter
@onready var _world_view: WorldView = $WorldView
@onready var _hero_view: HeroView = $WorldView/HeroView
@onready var _action_log: ActionLog = $HUD/ActionLog
@onready var _win_overlay: WinOverlay = $HUD/WinOverlay

var _manual_play: ManualPlay
var _level_config: LevelData
var _has_won := false

@export var level_data: LevelData
## Off in tests, so scene tests write no telemetry files.
@export var telemetry_enabled := true

var _telemetry: TelemetrySink

const DEFAULT_LEVEL_PATH := "res://src/data/levels/demo_level.tres"


func _ready() -> void:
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
	var world := _build_world()
	_manual_play = ManualPlay.new(world, MovementService.new())
	if telemetry_enabled:
		_telemetry = TelemetrySink.for_this_build(_level_id())
	_forward_events()

	_world_view.tile_size = _level_config.tile_size
	_world_view.set_world(world)

	_hero_view.tile_size = _level_config.tile_size


func _build_world() -> GridWorld:
	return _level_config.create_world()


func _load_level_data() -> LevelData:
	if level_data != null:
		return level_data

	var loaded_level: LevelData = load(DEFAULT_LEVEL_PATH)
	if loaded_level == null:
		push_error("Unable to load default level data at %s" % DEFAULT_LEVEL_PATH)
		return LevelData.new()

	return loaded_level


func _on_move_attempted(direction: Vector2i) -> void:
	if _manual_play == null:
		return
	if _has_won:
		return

	var result := _manual_play.try_move(direction)
	_forward_events()
	_record_action_attempt(direction, result)

	if result.is_blocked():
		_hero_view.play_bonk(direction)
	elif result.is_moved():
		if _manual_play.is_at_goal():
			_record_goal_reached()
			_show_win_overlay()
		_sync_hero_to_state()


func _on_restart_requested() -> void:
	_reset_run()


func _on_replay_requested() -> void:
	_reset_run()


func _on_next_requested() -> void:
	_reset_run()


func _reset_run() -> void:
	if _manual_play == null:
		return

	_hide_win_overlay()
	_manual_play.reset()
	_forward_events()
	_action_log.clear_entries()
	_sync_hero_to_state()


func _sync_hero_to_state() -> void:
	var _position := _manual_play.get_current_position()
	_hero_view.set_grid_position(_position)


func get_current_grid_position() -> GridPos:
	if _manual_play == null:
		return GridPos.new()
	return _manual_play.get_current_position()


func _record_action_attempt(direction: Vector2i, result: MoveResult) -> void:
	if _action_log == null:
		return

	_action_log.add_entry(direction, result)


func _record_goal_reached() -> void:
	if _action_log == null:
		return

	_action_log.add_goal_entry()


func _show_win_overlay() -> void:
	if _win_overlay == null:
		return

	_has_won = true
	_win_overlay.show_overlay()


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
