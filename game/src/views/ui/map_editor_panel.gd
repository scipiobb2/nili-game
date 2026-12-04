extends PanelContainer
class_name MapEditorPanel
## Experiment E3 B: the route as a numbered list the player cleans before the bear walks
## it. Select a stretch (click, then shift-click); it can be cut when the hero ends it on
## the tile where it started, such as a detour into a dead end and back, or a bump.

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


func _init() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var title := Label.new()
	title.text = "Clean your map"
	title.add_theme_font_size_override("font_size", 28)
	var help := Label.new()
	help.text = (
		"The bear walks every line. Select a detour: click its first line, then "
		+ "shift-click its last. You can cut it if the hero ends where it started."
	)
	help.add_theme_font_size_override("font_size", 14)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD
	_list = ItemList.new()
	_list.select_mode = ItemList.SELECT_MULTI
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.add_theme_font_size_override("font_size", 16)
	_list.multi_selected.connect(func(_index: int, _selected: bool): _on_selection())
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
			text += "  (auto)"
		text += "   -> %d, %d" % [action.to.x, action.to.y]
		_list.add_item(text)
	_undo_button.disabled = not can_undo
	_first = -1
	_last = -1
	_cut_button.disabled = true
	_status.text = "%d lines. Bear's walk so far: see the score after it walks." % actions.size()
	visible = true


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
