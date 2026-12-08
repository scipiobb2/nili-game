extends PanelContainer
class_name MapEditorPanel
## Experiment E3 B: the route as a numbered list the player cleans before the bear walks
## it. Select a stretch (click, then shift-click; or Down and Up to step, with Shift to
## stretch); it can be cut when the hero ends it on the tile where it started, such as a
## detour into a dead end and back, or a bump.

signal selection_changed(first: int, last: int)
signal cut_requested(first: int, last: int)
signal undo_requested
signal give_requested

var _list: ItemList
var _status: Label
var _cut_button: Button
var _undo_button: Button
var _route: Route
var _first := -1
var _last := -1
## The line the arrow keys step from, and the line a Shift stretch is measured from.
var _cursor := -1
var _anchor := -1


func _init() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var title := Label.new()
	title.text = "Clean your map"
	title.add_theme_font_size_override("font_size", 28)
	var help := Label.new()
	help.text = (
		"The bear walks every line. Select a detour: click its first line, then "
		+ "shift-click its last, or step with Down and Up and hold Shift to stretch. "
		+ "You can cut it if the hero ends where it started."
	)
	help.add_theme_font_size_override("font_size", 14)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD
	_list = ItemList.new()
	_list.select_mode = ItemList.SELECT_MULTI
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.add_theme_font_size_override("font_size", 16)
	_list.multi_selected.connect(_on_clicked)
	_list.gui_input.connect(_on_list_input)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 16)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	var row := HBoxContainer.new()
	_cut_button = Button.new()
	_cut_button.text = "Cut"
	_cut_button.pressed.connect(func(): cut_requested.emit(_first, _last))
	_undo_button = Button.new()
	_undo_button.text = "Undo"
	_undo_button.pressed.connect(func(): undo_requested.emit())
	var give := Button.new()
	give.text = "Give the map to the bear"
	give.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	give.pressed.connect(func(): give_requested.emit())
	for child in [_cut_button, _undo_button, give]:
		row.add_child(child)
	for child in [title, help, _list, _status, row]:
		box.add_child(child)
	add_child(box)


## Shows a route to clean.
##
## Args:
##     route: The route as it stands.
##     can_undo: Whether an earlier cut can be undone.
func show_route(route: Route, can_undo: bool) -> void:
	_route = route
	_list.clear()
	var actions := route.get_actions()
	for index in actions.size():
		var action: Route.Action = actions[index]
		var text := "%d. move_%s()" % [index + 1, RunEvent.direction_name(action.direction)]
		if not action.moved:
			text += "  BONK"
		elif action.automatic:
			text += "  (rule)"
		text += "   -> %d, %d" % [action.to.x, action.to.y]
		_list.add_item(text)
	_undo_button.disabled = not can_undo
	_first = -1
	_last = -1
	_cursor = -1
	_anchor = -1
	_cut_button.disabled = true
	_status.text = "%d lines. Bear's walk so far: see the score after it walks." % actions.size()
	visible = true
	# The arrow keys step through the lines from the moment the list opens.
	if _list.is_inside_tree():
		_list.grab_focus()


## Steps the selection with Down and Up, or stretches it with Shift (the owner, 2026-12-07:
## Down goes to the next move, Up to the one before). Accepting the event stops the list's
## own handling, which only moves an outline in multi-select mode.
func _on_list_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.shift_pressed
		and _anchor >= 0
	):
		# Shift-click stretches from where the keys left the selection. Godot's own
		# shift-click starts from its current line, which the keys cannot move (it has no
		# `set_current`), so it would select the clicked line alone (push review,
		# 2026-12-08).
		var index := _list.get_item_at_position(event.position, true)
		if index >= 0:
			_list.accept_event()
			stretch_to(index)
		return
	if not (event is InputEventKey and event.pressed):
		return
	var step := 0
	if event.keycode == KEY_DOWN:
		step = 1
	elif event.keycode == KEY_UP:
		step = -1
	else:
		return
	_list.accept_event()
	step_selection(step, event.shift_pressed)


## Moves the selection one line.
##
## Args:
##     step: +1 for the next line, -1 for the one before.
##     stretch: Keep the first selected line and extend to the new one, as Shift does.
func step_selection(step: int, stretch: bool) -> void:
	if _list.item_count == 0:
		return
	if _cursor < 0:
		_cursor = 0 if step > 0 else _list.item_count - 1
	else:
		_cursor = clampi(_cursor + step, 0, _list.item_count - 1)
	if not stretch or _anchor < 0:
		_anchor = _cursor
	_list.deselect_all()
	for index in range(mini(_anchor, _cursor), maxi(_anchor, _cursor) + 1):
		_list.select(index, false)
	scroll_to_line(_cursor)
	_on_selection()


## Scrolls the list so line `index` shows. `ensure_current_is_visible` does not help here:
## selecting in multi-select mode leaves the list's current line where it was (the owner,
## 2026-12-08: at line 34 the list still showed lines 6 to 20).
func scroll_to_line(index: int) -> void:
	if index < 0 or index >= _list.item_count:
		return
	var bar := _list.get_v_scroll_bar()
	var line := _list.get_item_rect(index)
	var shown := _list.size.y - 8.0
	if line.position.y < bar.value:
		bar.value = line.position.y
	elif line.end.y > bar.value + shown:
		bar.value = line.end.y - shown


## Selects from the stretch's first line to line `index`, as Shift with a click does.
func stretch_to(index: int) -> void:
	if _anchor < 0 or index < 0 or index >= _list.item_count:
		return
	_cursor = index
	_list.deselect_all()
	for line in range(mini(_anchor, _cursor), maxi(_anchor, _cursor) + 1):
		_list.select(line, false)
	scroll_to_line(_cursor)
	_on_selection()


func _on_clicked(index: int, _selected: bool) -> void:
	_cursor = index
	if not Input.is_key_pressed(KEY_SHIFT) or _anchor < 0:
		_anchor = index
	_on_selection()


func _on_selection() -> void:
	var selected := _list.get_selected_items()
	if selected.is_empty():
		_first = -1
		_last = -1
		_cut_button.disabled = true
		selection_changed.emit(-1, -1)
		return
	_first = selected[0]
	_last = selected[-1]
	var ok := _route.can_cut(_first, _last)
	_cut_button.disabled = not ok
	if ok:
		_status.text = (
			"Lines %d to %d: the hero ends where it started. You can cut them."
			% [_first + 1, _last + 1]
		)
	else:
		_status.text = (
			"Lines %d to %d: the hero ends somewhere else, so the bear would get lost."
			% [_first + 1, _last + 1]
		)
	selection_changed.emit(_first, _last)
