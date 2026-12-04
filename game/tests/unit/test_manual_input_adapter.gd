extends GutTest

const _ACTION_KEYCODES := {
	"move_up": [Key.KEY_UP, Key.KEY_W],
	"move_down": [Key.KEY_DOWN, Key.KEY_S],
	"move_left": [Key.KEY_LEFT, Key.KEY_A],
	"move_right": [Key.KEY_RIGHT, Key.KEY_D],
	"restart": [Key.KEY_R],
}


func _ensure_project_input_map():
	InputMap.load_from_project_settings()

	for action in _ACTION_KEYCODES.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)

		var existing_events := InputMap.action_get_events(action)
		for keycode in _ACTION_KEYCODES[action]:
			if not _has_event_with_key(existing_events, keycode):
				var event := InputEventKey.new()
				event.keycode = keycode
				event.physical_keycode = keycode
				InputMap.action_add_event(action, event)


func _has_event_with_key(events: Array, keycode: int) -> bool:
	for event in events:
		if not (event is InputEventKey):
			continue

		if event.keycode == keycode or event.physical_keycode == keycode:
			return true

	return false


func test_emits_move_attempt_on_arrow_press():
	_ensure_project_input_map()
	var adapter := ManualInputAdapter.new()

	var captured := []
	adapter.move_attempted.connect(func(direction: Vector2i): captured.append(direction))

	var event := InputEventKey.new()
	event.keycode = Key.KEY_RIGHT
	event.physical_keycode = Key.KEY_RIGHT
	event.pressed = true
	adapter._unhandled_input(event)

	assert_eq(captured.size(), 1, "one move emitted")
	assert_eq(captured[0], Vector2i(1, 0), "right arrow maps to +x movement")
	adapter.free()


func test_emits_restart_on_restart_press():
	_ensure_project_input_map()
	var adapter := ManualInputAdapter.new()

	var restart_events := []
	adapter.restart_requested.connect(func(): restart_events.append(true))

	var event := InputEventKey.new()
	event.keycode = Key.KEY_R
	event.physical_keycode = Key.KEY_R
	event.pressed = true
	adapter._unhandled_input(event)

	assert_eq(restart_events.size(), 1, "restart signal emitted once")
	adapter.free()


func test_ignores_echo_events():
	_ensure_project_input_map()
	var adapter := ManualInputAdapter.new()

	var captured := []
	adapter.move_attempted.connect(func(direction: Vector2i): captured.append(direction))

	var event := InputEventKey.new()
	event.keycode = Key.KEY_UP
	event.physical_keycode = Key.KEY_UP
	event.pressed = true
	event.echo = true
	adapter._unhandled_input(event)

	assert_true(captured.is_empty(), "echo inputs are ignored")
	adapter.free()


func _key(keycode: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	return event


func test_holding_a_key_repeats_at_a_steady_pace():
	_ensure_project_input_map()
	var adapter := ManualInputAdapter.new()
	adapter.repeat_delay = 0.25
	adapter.repeat_interval = 0.1
	var captured := []
	adapter.move_attempted.connect(func(direction: Vector2i): captured.append(direction))

	adapter._unhandled_input(_key(Key.KEY_RIGHT, true))
	assert_eq(captured.size(), 1, "the press moves once")
	adapter.tick_repeat(0.2)
	assert_eq(captured.size(), 1, "no repeat before the delay")
	adapter.tick_repeat(0.05)
	assert_eq(captured.size(), 2, "the first repeat at the delay")
	adapter.tick_repeat(0.1)
	assert_eq(captured.size(), 3, "one per interval")
	adapter.tick_repeat(0.25)
	assert_eq(captured.size(), 5, "a long frame catches up, no more")
	assert_eq(captured[4], Vector2i(1, 0), "the held direction")

	adapter._unhandled_input(_key(Key.KEY_RIGHT, false))
	adapter.tick_repeat(1.0)
	assert_eq(captured.size(), 5, "releasing stops the repeats")
	adapter.free()


func test_a_new_press_restarts_the_hold():
	_ensure_project_input_map()
	var adapter := ManualInputAdapter.new()
	adapter.repeat_delay = 0.25
	adapter.repeat_interval = 0.1
	var captured := []
	adapter.move_attempted.connect(func(direction: Vector2i): captured.append(direction))
	adapter._unhandled_input(_key(Key.KEY_RIGHT, true))
	adapter.tick_repeat(0.3)
	adapter._unhandled_input(_key(Key.KEY_DOWN, true))
	adapter.tick_repeat(0.2)
	assert_eq(
		captured, [Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1)], "down waits its own delay"
	)
	adapter.free()
