extends PanelContainer
class_name RulePanel
## The hero's rules (experiments E2 and E3). Play mode: a switch and a card per rule
## (`RuleCard`, `ADR-0012`), seen as Pictures, Symbols or Words, or the whole program as
## Code. Edit mode (experiment E3 C): each rule gets a condition menu, an action menu, and
## up, down and delete buttons; rules can be added.

signal rules_changed
signal edit_mode_changed(editing: bool)
signal go_requested

var _book: RuleBook
var _editing := false
var _view := RuleCard.VIEW_PICTURES
var _view_buttons := {}
var _rows: VBoxContainer
var _python: Label
var _edit_button: Button
var _add_button: Button


func _init() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var header := HBoxContainer.new()
	var title := Label.new()
	title.text = "Hero's rules"
	title.add_theme_font_size_override("font_size", 22)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit_button = Button.new()
	_edit_button.focus_mode = Control.FOCUS_NONE
	_edit_button.pressed.connect(func(): set_editing(not _editing))
	var go := Button.new()
	go.text = "Go (Space)"
	go.focus_mode = Control.FOCUS_NONE
	go.pressed.connect(func(): go_requested.emit())
	header.add_child(title)
	header.add_child(go)
	header.add_child(_edit_button)
	var views := HBoxContainer.new()
	var group := ButtonGroup.new()
	for spec in [
		[RuleCard.VIEW_PICTURES, "Pictures"],
		[RuleCard.VIEW_SYMBOLS, "Symbols"],
		[RuleCard.VIEW_WORDS, "Words"],
		["code", "Code"],
	]:
		var button := Button.new()
		button.text = spec[1]
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(set_view.bind(spec[0]))
		views.add_child(button)
		_view_buttons[spec[0]] = button
	_view_buttons[_view].button_pressed = true
	_rows = VBoxContainer.new()
	_add_button = Button.new()
	_add_button.text = "+ Add rule"
	_add_button.focus_mode = Control.FOCUS_NONE
	_add_button.pressed.connect(add_rule)
	_python = Label.new()
	_python.add_theme_font_size_override("font_size", 15)
	for child in [header, views, _rows, _add_button, _python]:
		box.add_child(child)
	add_child(box)


func set_book(book: RuleBook) -> void:
	_book = book
	_refresh()


## Shows the rules as "pictures", "symbols", "words", or the whole program as "code".
func set_view(view: String) -> void:
	_view = view
	for key in _view_buttons:
		_view_buttons[key].set_pressed_no_signal(key == view)
	_refresh()


func get_view() -> String:
	return _view


func is_editing() -> bool:
	return _editing


func set_editing(editing: bool) -> void:
	_editing = editing
	_refresh()
	edit_mode_changed.emit(editing)


## Switches rule `index` on or off (keys 1-9 call this).
func toggle_rule(index: int) -> void:
	var rules := _book.get_rules()
	if index >= 0 and index < rules.size():
		rules[index].enabled = not rules[index].enabled
		_changed()


## Switches the first walker rule ("one way on: take it"), for the C key.
func toggle_walker() -> void:
	var rules := _book.get_rules()
	for index in rules.size():
		if rules[index].condition == Rule.CONDITION_ONE_WAY_ON:
			toggle_rule(index)
			return


func set_condition(index: int, condition: String) -> void:
	_book.get_rules()[index].condition = condition
	_changed()


func set_action(index: int, action: String) -> void:
	_book.get_rules()[index].action = action
	_changed()


## Adds a switched-on walker rule at the bottom, ready to be changed.
func add_rule() -> void:
	_book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	_changed()


func remove_rule(index: int) -> void:
	_book.remove_at(index)
	_changed()


func move_rule(index: int, step: int) -> void:
	_book.move(index, step)
	_changed()


func get_python() -> String:
	return _python.text


func _changed() -> void:
	_refresh()
	rules_changed.emit()


func _refresh() -> void:
	if _book == null:
		return
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	var rules := _book.get_rules()
	var show_code := _view == "code" and not _editing
	if not show_code:
		for index in rules.size():
			_rows.add_child(
				_edit_row(index, rules[index]) if _editing else _play_row(index, rules[index])
			)
	_edit_button.text = "Done" if _editing else "Edit rules"
	_add_button.visible = _editing
	_python.visible = show_code or _editing
	_python.text = _book.to_python()


func _play_row(index: int, rule: Rule) -> Control:
	var row := HBoxContainer.new()
	var switch := CheckBox.new()
	switch.focus_mode = Control.FOCUS_NONE
	switch.button_pressed = rule.enabled
	switch.text = str(index + 1)
	switch.toggled.connect(func(_on: bool): toggle_rule(index))
	var card := RuleCard.new(rule)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.set_view(_view)
	row.add_child(switch)
	row.add_child(card)
	return row


func _edit_row(index: int, rule: Rule) -> Control:
	var box := VBoxContainer.new()
	var top := HBoxContainer.new()
	var switch := CheckBox.new()
	switch.focus_mode = Control.FOCUS_NONE
	switch.button_pressed = rule.enabled
	switch.text = "%d. if" % (index + 1)
	switch.toggled.connect(func(_on: bool): toggle_rule(index))
	var condition := _menu(Rule.CONDITIONS, Rule.CONDITION_WORDS, rule.condition)
	condition.item_selected.connect(func(item: int): set_condition(index, Rule.CONDITIONS[item]))
	top.add_child(switch)
	top.add_child(condition)
	var bottom := HBoxContainer.new()
	var then := Label.new()
	then.text = "    then"
	var action := _menu(Rule.ACTIONS, Rule.ACTION_WORDS, rule.action)
	action.item_selected.connect(func(item: int): set_action(index, Rule.ACTIONS[item]))
	bottom.add_child(then)
	bottom.add_child(action)
	for spec in [["Up", -1], ["Down", 1]]:
		var button := Button.new()
		button.text = spec[0]
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(move_rule.bind(index, spec[1]))
		bottom.add_child(button)
	var delete := Button.new()
	delete.text = "Delete"
	delete.focus_mode = Control.FOCUS_NONE
	delete.pressed.connect(remove_rule.bind(index))
	bottom.add_child(delete)
	box.add_child(top)
	box.add_child(bottom)
	return box


func _menu(keys: Array[String], words: Dictionary, selected: String) -> OptionButton:
	var menu := OptionButton.new()
	menu.focus_mode = Control.FOCUS_NONE
	for key in keys:
		menu.add_item(words[key])
	menu.select(keys.find(selected))
	return menu
