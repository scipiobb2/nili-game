extends PanelContainer
class_name RulePanel
## The hero's rules (experiments E2 and E3). Play mode: a switch and a card per rule
## (`RuleCard`, `ADR-0012`), seen as Pictures, Symbols or Words, or the whole program as
## Code. Edit mode (`ADR-0023`): the rules stay picture cards; a tray above them holds the
## "when" and "do" pieces, which she drags onto a rule or taps and then taps the rule.
## Rules are dragged onto each other to reorder, and keep Up, Down and Delete buttons.
## A Repeat ×N card frames the whole program (`ADR-0021`); while it runs, its line counts
## the passes.
## During a Go the game shows each check here (`ADR-0015`): a pointer on the rule being
## read, and "yes" or "no" on each card.

signal rules_changed
signal edit_mode_changed(editing: bool)
signal go_requested
signal view_changed(view: String)
signal layout_changed(layout: String)

const CODE_PAGE_PROGRAM := "program"
## The Code view's pages, in order: key and button label.
const CODE_PAGES := [
	[CODE_PAGE_PROGRAM, "Program"],
	[HeroLibrarySource.LEVEL_CHILD, "Hero (simple)"],
	[HeroLibrarySource.LEVEL_FULL, "Hero (full)"],
]
## The page buttons are smaller than the view tabs so all three fit the column.
const CODE_PAGE_FONT_SIZE := 14
## Ends the Code view line of the rule being read during a Go (`ADR-0032`): a comment, so
## the text stays Python.
const POINTER_NOTE := "<- now"
## The Code view's note for a rule checked too early (`ADR-0035`).
const MISSED_NOTE := "no, then yes: too late"
const LAYOUT_COLUMN := "column"
const LAYOUT_WORKSHOP := "workshop"
## The layouts, in order: key and button label (`ADR-0016`, `ADR-0032`).
const LAYOUTS := [[LAYOUT_COLUMN, "Column"], [LAYOUT_WORKSHOP, "Workshop"]]

var _book: RuleBook
var _editing := false
var _view := RuleCard.VIEW_PICTURES
var _view_buttons := {}
var _rows: VBoxContainer
var _scroll: ScrollContainer
var _python: Label
## The Code view's page: the program, or a level of the hero's library (`ADR-0031`).
var _code_page := CODE_PAGE_PROGRAM
var _code_page_row: HBoxContainer
var _code_page_buttons := {}
var _library := HeroLibrarySource.new()
## The layout (`ADR-0032`). In Workshop, editing puts the tray beside the rules.
var _layout := LAYOUT_COLUMN
var _layout_buttons := {}
var _program: VBoxContainer
var _side_tray: VBoxContainer
## While editing in Column the tray is pinned here, above the scrolling rules, so a piece
## can be dragged onto any rule (the owner's play, 2026-12-08).
var _top_tray: VBoxContainer
var _edit_button: Button
var _add_button: Button
## The last Go's checks, by rule number from 1: `RuleCard.CHECK_YES` or `CHECK_NO`.
var _checks := {}
## The rule number being read now; 0 for none.
var _pointer := 0
var _go_button: Button
## A short message under the header, such as why queued Gos were dropped.
var _note: Label
## The waiting Gos in large type under the header (block 4.1t: "+3" on the button was easy
## to miss).
var _queue_label: Label
var _queued := 0
## True while a Go plays back: the program must not change under a running pass, or the
## queue would be judged by rules that are no longer there (push review, 2026-12-04).
var _locked := false
## The edit tray: one piece per condition and per action, shown only while editing.
var _tray: VBoxContainer
var _pieces: Array[RulePiece] = []
## The piece chosen by a tap, waiting for a tap on a rule; empty kind for none.
var _held_kind := ""
var _held_key := ""
## The Repeat card: its line above the rules, the frame round them, and its edit buttons.
var _repeat_label: Label
var _repeat_line: HBoxContainer
var _repeat_edit: HBoxContainer
var _add_repeat_button: Button
## "+ Until stuck": the second loop card (`ADR-0024`).
var _add_until_button: Button
var _loop_frame: PanelContainer
## The pass a running Repeat is on, and its N; 0 when none runs.
var _pass := 0
var _passes := 0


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
	_go_button = Button.new()
	_go_button.focus_mode = Control.FOCUS_NONE
	_go_button.pressed.connect(func(): go_requested.emit())
	header.add_child(title)
	header.add_child(_go_button)
	header.add_child(_edit_button)
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_note.add_theme_font_size_override("font_size", 15)
	_note.visible = false
	_queue_label = Label.new()
	_queue_label.add_theme_font_size_override("font_size", 22)
	_queue_label.visible = false
	set_queued(0)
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
	_code_page_row = _build_code_page_row()
	_rows = VBoxContainer.new()
	_add_button = Button.new()
	_add_button.text = "+ Add rule"
	_add_button.focus_mode = Control.FOCUS_NONE
	_add_button.pressed.connect(add_rule)
	_python = Label.new()
	_python.add_theme_font_size_override("font_size", 15)
	_tray = _build_tray()
	_build_repeat_controls()
	# The rules scroll when there are more than the column holds (`ADR-0016`).
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_program = VBoxContainer.new()
	_program.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_loop_frame.add_child(_rows)
	var loop_buttons := HBoxContainer.new()
	loop_buttons.add_child(_add_repeat_button)
	loop_buttons.add_child(_add_until_button)
	for child in [_tray, loop_buttons, _repeat_line, _loop_frame, _add_button, _python]:
		_program.add_child(child)
	_scroll.add_child(_program)
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_tray = VBoxContainer.new()
	_side_tray.visible = false
	_top_tray = VBoxContainer.new()
	_top_tray.visible = false
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_side_tray)
	body.add_child(_scroll)
	for child in [
		header, _build_layout_row(), _queue_label, _note, views, _code_page_row, _top_tray, body
	]:
		box.add_child(child)
	add_child(box)


## "Layout: Column | Workshop" (`ADR-0032`).
func _build_layout_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = "Layout:"
	label.add_theme_font_size_override("font_size", CODE_PAGE_FONT_SIZE)
	row.add_child(label)
	var group := ButtonGroup.new()
	for spec in LAYOUTS:
		var button := Button.new()
		button.text = spec[1]
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", CODE_PAGE_FONT_SIZE)
		button.pressed.connect(set_layout.bind(spec[0]))
		row.add_child(button)
		_layout_buttons[spec[0]] = button
	_layout_buttons[_layout].button_pressed = true
	return row


## Switches between the Column and Workshop layouts. The game root resizes the panel and
## the maze on `layout_changed`; the program and any Go in progress are untouched.
func set_layout(layout: String) -> void:
	_layout = layout
	for key in _layout_buttons:
		_layout_buttons[key].set_pressed_no_signal(key == layout)
	_refresh()
	layout_changed.emit(layout)


func get_layout() -> String:
	return _layout


## While editing, the tray never scrolls with the rules: in Workshop it sits beside them, in
## Column above them. Out of edit mode it rests in the program, hidden.
func _place_tray() -> void:
	var beside := _layout == LAYOUT_WORKSHOP and _editing
	var above := _layout == LAYOUT_COLUMN and _editing
	var holder: Container = _program
	if beside:
		holder = _side_tray
	elif above:
		holder = _top_tray
	if _tray.get_parent() != holder:
		_tray.get_parent().remove_child(_tray)
		holder.add_child(_tray)
		if holder == _program:
			_program.move_child(_tray, 0)
	_side_tray.visible = beside
	_top_tray.visible = above


## Scrolls the Code view so the line being read shows (`ADR-0032`), once it has its layout.
func _keep_pointer_line_in_view() -> void:
	if not (_view == "code" and is_inside_tree()):
		return
	var lines := _python.text.split("\n")
	for index in lines.size():
		if lines[index].ends_with(POINTER_NOTE):
			var line_height := (
				_python.get_line_height() + _python.get_theme_constant("line_spacing")
			)
			var top := _python.position.y + index * line_height
			_scroll.scroll_vertical = int(maxf(top - _scroll.size.y * 0.3, 0.0))
			return


## The Code view's pages: the program, then the hero's library at two levels (`ADR-0031`).
func _build_code_page_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	var group := ButtonGroup.new()
	for spec in CODE_PAGES:
		var button := Button.new()
		button.text = spec[1]
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", CODE_PAGE_FONT_SIZE)
		button.pressed.connect(set_code_page.bind(spec[0]))
		row.add_child(button)
		_code_page_buttons[spec[0]] = button
	_code_page_buttons[_code_page].button_pressed = true
	row.visible = false
	return row


func set_book(book: RuleBook) -> void:
	_book = book
	_refresh()


## Shows the rules as "pictures", "symbols", "words", or the whole program as "code". The
## log strip follows the same switch (`ADR-0019`), through `view_changed`.
func set_view(view: String) -> void:
	_view = view
	for key in _view_buttons:
		_view_buttons[key].set_pressed_no_signal(key == view)
	_refresh()
	view_changed.emit(view)


func get_view() -> String:
	return _view


func is_editing() -> bool:
	return _editing


func set_editing(editing: bool) -> void:
	if _blocked():
		return
	_editing = editing
	_held_kind = ""
	_held_key = ""
	_refresh()
	edit_mode_changed.emit(editing)


## Switches rule `index` on or off (keys 1-9 call this).
func toggle_rule(index: int) -> void:
	if _blocked():
		return
	var rules := _book.get_rules()
	if index >= 0 and index < rules.size():
		rules[index].enabled = not rules[index].enabled
		_changed()


## Shows one check of a Go: rule `rule_number` (from 1) said yes or no, and the pointer
## moves to it.
func show_check(rule_number: int, held: bool) -> void:
	_checks[rule_number] = RuleCard.CHECK_YES if held else RuleCard.CHECK_NO
	_pointer = rule_number
	_refresh()
	_keep_pointer_line_in_view.call_deferred()
	if rule_number - 1 < _rows.get_child_count():
		_keep_in_view.call_deferred(_rows.get_child(rule_number - 1))


## Scrolls the program so the pointer's rule shows, once the rows have their layout.
func _keep_in_view(row: Control) -> void:
	if is_instance_valid(row) and row.is_inside_tree():
		_scroll.ensure_control_visible(row)


## Shows that rule `rule_number` (from 1) was skipped: an earlier rule in its "otherwise"
## chain held (`ADR-0025`). The pointer stops on it.
func show_skip(rule_number: int) -> void:
	_checks[rule_number] = RuleCard.CHECK_SKIPPED
	_pointer = rule_number
	_refresh()
	_keep_pointer_line_in_view.call_deferred()
	if rule_number - 1 < _rows.get_child_count():
		_keep_in_view.call_deferred(_rows.get_child(rule_number - 1))


## Rule `rule_number` (from 1) said no in its turn but would say yes where the hero now
## stands: it was checked too early (`ADR-0035`). The pointer stays where it is.
func show_missed(rule_number: int) -> void:
	_checks[rule_number] = RuleCard.CHECK_MISSED
	_refresh()


## The pointer leaves the program; the yes and no marks stay until `clear_checks`.
func end_checks() -> void:
	_pointer = 0
	_refresh()


func clear_checks() -> void:
	_checks.clear()
	_pointer = 0
	_refresh()


## What the last Go said about rule `rule_number` (from 1).
func get_check(rule_number: int) -> String:
	return _checks.get(rule_number, RuleCard.CHECK_NONE)


func get_pointer() -> int:
	return _pointer


## Shows how many Go presses wait their turn: "+3" on the Go button, and a large line
## under the header that says how to stop them.
func set_queued(count: int) -> void:
	_queued = count
	_go_button.text = "Go (Space)" + (" +%d" % count if count > 0 else "")
	_queue_label.text = ("%d more Go%s waiting  (Esc stops)" % [count, "" if count == 1 else "s"])
	_queue_label.visible = count > 0


func get_queue_text() -> String:
	return _queue_label.text if _queue_label.visible else ""


func get_queued() -> int:
	return _queued


## Shows a short message under the header; an empty text hides it.
func set_note(text: String) -> void:
	_note.text = text
	_note.visible = text != ""


func get_note() -> String:
	return _note.text


## Locks the program while a Go plays back; every edit is refused until it is unlocked.
func set_locked(locked: bool) -> void:
	_locked = locked


func is_locked() -> bool:
	return _locked


## Whether an edit must be refused now. A refused click on a switch is redrawn back, so
## the screen never shows a change that did not happen.
func _blocked() -> bool:
	if _locked:
		_refresh.call_deferred()
	return _locked


func set_condition(index: int, condition: String) -> void:
	if _blocked():
		return
	_book.get_rules()[index].condition = condition
	_changed()


func set_action(index: int, action: String) -> void:
	if _blocked():
		return
	_book.get_rules()[index].action = action
	_changed()


## Adds a switched-on walker rule at the bottom, ready to be changed.
func add_rule() -> void:
	if _blocked():
		return
	_book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY))
	_changed()


func remove_rule(index: int) -> void:
	if _blocked():
		return
	_book.remove_at(index)
	_changed()


func move_rule(index: int, step: int) -> void:
	if _blocked():
		return
	_book.move(index, step)
	_changed()


## Puts the Repeat card round the program with count `count` (0 takes it away).
func set_repeat(count: int) -> void:
	if _blocked():
		return
	_book.set_repeat(count)
	_changed()


## Switches rule `index`'s "otherwise" on or off (`ADR-0025`).
func set_otherwise(index: int, on: bool) -> void:
	if _blocked():
		return
	_book.get_rules()[index].otherwise = on
	_changed()


## Puts the "repeat until stuck" card round the program, or takes it away (`ADR-0024`).
func set_until_stuck(on: bool) -> void:
	if _blocked():
		return
	_book.set_until_stuck(on)
	_changed()


## The − and + on the Repeat card.
func change_repeat(step: int) -> void:
	if _book.get_repeat() > 0:
		set_repeat(_book.get_repeat() + step)


## Shows which pass of a Repeat run is playing, as the passes left after it; 0 clears it.
func show_pass(pass_number: int, of: int) -> void:
	_pass = pass_number
	_passes = of
	_refresh_repeat()


## The Repeat card's line as she reads it, or "" when there is no card.
func get_repeat_text() -> String:
	return _repeat_label.text if _repeat_line.visible else ""


## Moves a rule to another place: a rule dragged onto another (`ADR-0023`).
func move_rule_to(from_index: int, to_index: int) -> void:
	if _blocked():
		return
	_book.move_to(from_index, to_index)
	_changed()


## Puts a tray piece into rule `index`: a condition piece replaces its condition, an action
## piece its action. Dragging and tapping both end here (`ADR-0023`).
func put_piece(index: int, piece_kind: String, key: String) -> void:
	if piece_kind == RulePiece.KIND_CONDITION:
		set_condition(index, key)
	else:
		set_action(index, key)


## A tap on a tray piece chooses it; a second tap on the same piece puts it back.
func hold_piece(piece_kind: String, key: String) -> void:
	if _held_kind == piece_kind and _held_key == key:
		_held_kind = ""
		_held_key = ""
		set_note("")
	else:
		_held_kind = piece_kind
		_held_key = key
		set_note("Now tap a rule to put this card in it.")
	_refresh()


## The chosen piece as [kind, key], or an empty array for none.
func get_held() -> Array:
	return [] if _held_kind == "" else [_held_kind, _held_key]


## A tap on rule `index`: with a piece chosen, the piece goes in and is put back.
func tap_rule(index: int) -> void:
	if _held_kind == "":
		return
	var piece_kind := _held_kind
	var key := _held_key
	_held_kind = ""
	_held_key = ""
	set_note("")
	put_piece(index, piece_kind, key)
	_refresh()


func get_python() -> String:
	return _python.text


func _changed() -> void:
	_checks.clear()
	_pointer = 0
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
	_tray.visible = _editing
	for piece in _pieces:
		piece.set_view(_view if _view != "code" else RuleCard.VIEW_PICTURES)
		var chosen := piece.kind == _held_kind and piece.key == _held_key
		piece.set_pointed(chosen)
		# While a piece is chosen the others fade, so the choice shows without colour.
		piece.modulate.a = 1.0 if _held_kind == "" or chosen else 0.35
	_add_button.visible = _editing
	_refresh_repeat()
	_place_tray()
	_python.visible = show_code or _editing
	_code_page_row.visible = show_code
	_python.text = _python_text()


## The Code view's text: the program, or a level of the hero's library (`ADR-0031`).
## Editing always shows the program.
func _python_text() -> String:
	if _view == "code" and not _editing and _code_page != CODE_PAGE_PROGRAM:
		return _library.read(_code_page)
	var notes := _checks.duplicate()
	for number in notes:
		if notes[number] == RuleCard.CHECK_MISSED:
			notes[number] = MISSED_NOTE
	if _pointer > 0:
		var check: String = notes.get(_pointer, "")
		notes[_pointer] = (check + "  " if check != "" else "") + POINTER_NOTE
	return _book.to_python(notes, _loop_note())


## Shows "program" or a library level ("child", "full") in the Code view.
func set_code_page(page: String) -> void:
	_code_page = page
	for key in _code_page_buttons:
		_code_page_buttons[key].set_pressed_no_signal(key == page)
	_refresh()


func get_code_page() -> String:
	return _code_page


func is_code_page_row_visible() -> bool:
	return _code_page_row.visible


func _play_row(index: int, rule: Rule) -> Control:
	var row := HBoxContainer.new()
	var pointer := Label.new()
	pointer.text = ">" if _pointer == index + 1 else " "
	pointer.custom_minimum_size = Vector2(14, 0)
	pointer.add_theme_font_size_override("font_size", 22)
	row.add_child(pointer)
	var switch := CheckBox.new()
	switch.focus_mode = Control.FOCUS_NONE
	switch.button_pressed = rule.enabled
	switch.text = str(index + 1)
	switch.toggled.connect(func(_on: bool): toggle_rule(index))
	var card := RuleCard.new(rule)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.in_chain = _book.continues_chain(index)
	card.set_view(_view)
	card.set_check(get_check(index + 1), _pointer == index + 1)
	row.add_child(switch)
	row.add_child(card)
	return row


func _edit_row(index: int, rule: Rule) -> Control:
	var box := VBoxContainer.new()
	var row := HBoxContainer.new()
	var switch := CheckBox.new()
	switch.focus_mode = Control.FOCUS_NONE
	switch.button_pressed = rule.enabled
	switch.text = str(index + 1)
	switch.toggled.connect(func(_on: bool): toggle_rule(index))
	var card := EditRuleCard.new(rule, index)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.in_chain = _book.continues_chain(index)
	# A Go can run from the editor; its checks show here too (push review, 2026-12-08).
	card.set_check(get_check(index + 1), _pointer == index + 1)
	card.set_view(_view if _view != "code" else RuleCard.VIEW_PICTURES)
	# In the Code view each card shows its code side (the owner's play, 2026-12-08).
	if _view == "code":
		card.flip()
	card.tapped.connect(tap_rule.bind(index))
	card.piece_dropped.connect(put_piece)
	card.rule_dropped.connect(move_rule_to)
	row.add_child(switch)
	row.add_child(card)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	if index > 0:
		# The first rule always starts a chain, so it has no switch (`ADR-0025`).
		var otherwise := CheckBox.new()
		otherwise.text = "otherwise"
		otherwise.focus_mode = Control.FOCUS_NONE
		otherwise.button_pressed = rule.otherwise
		otherwise.toggled.connect(func(on: bool): set_otherwise(index, on))
		buttons.add_child(otherwise)
	for spec in [["Up", -1], ["Down", 1]]:
		var button := Button.new()
		button.text = spec[0]
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(move_rule.bind(index, spec[1]))
		buttons.add_child(button)
	var delete := Button.new()
	delete.text = "Delete"
	delete.focus_mode = Control.FOCUS_NONE
	delete.pressed.connect(remove_rule.bind(index))
	buttons.add_child(delete)
	box.add_child(row)
	box.add_child(buttons)
	return box


## The Repeat card's line, frame and buttons, as the book and the run stand.
func _refresh_repeat() -> void:
	var count := _book.get_repeat() if _book != null else 0
	var until := _book != null and _book.is_until_stuck()
	var looped := count > 0 or until
	_add_repeat_button.visible = _editing and not looped
	_add_until_button.visible = _editing and not looped
	_repeat_line.visible = looped and not (_view == "code" and not _editing)
	_repeat_edit.visible = _editing
	# Until stuck has no count to change: only Remove.
	_repeat_edit.get_child(0).visible = count > 0
	_repeat_edit.get_child(1).visible = count > 0
	var text := "Repeat ×%d" % count if count > 0 else "Repeat until stuck"
	if _loop_note() != "":
		text += "   " + _loop_note()
	_repeat_label.text = text
	if _book != null:
		_python.text = _python_text()
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	# The frame holds the cards; the Code view shows the loop as text instead.
	if looped and _repeat_line.visible:
		# A border and an indent, like the body of a Python loop: shape, not colour.
		frame.set_border_width_all(3)
		frame.border_color = RuleCard.INK.lightened(0.6)
		frame.set_corner_radius_all(10)
		frame.content_margin_left = 12
		frame.content_margin_top = 6
		frame.content_margin_bottom = 6
		frame.content_margin_right = 2
	_loop_frame.add_theme_stylebox_override("panel", frame)


## How many passes of a running Repeat come after the one playing: it counts down to 0
## (`design/research-notes.md`, repeat made visible). Empty when none runs.
func _loop_note() -> String:
	if _pass == 0:
		return ""
	if _passes == 0:
		# Repeat until stuck has no end to count down to: it counts the rounds.
		return "round %d" % _pass
	return "left: %d" % (_passes - _pass)


func _build_repeat_controls() -> void:
	_add_repeat_button = Button.new()
	_add_repeat_button.text = "+ Repeat"
	_add_repeat_button.focus_mode = Control.FOCUS_NONE
	_add_repeat_button.pressed.connect(set_repeat.bind(RuleBook.REPEAT_MIN))
	_repeat_line = HBoxContainer.new()
	_repeat_label = Label.new()
	_repeat_label.add_theme_font_size_override("font_size", 20)
	_repeat_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_repeat_line.add_child(_repeat_label)
	_repeat_edit = HBoxContainer.new()
	for spec in [["-", -1], ["+", 1]]:
		var button := Button.new()
		button.text = spec[0]
		button.custom_minimum_size = Vector2(32, 0)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(change_repeat.bind(spec[1]))
		_repeat_edit.add_child(button)
	var remove := Button.new()
	remove.text = "Remove"
	remove.focus_mode = Control.FOCUS_NONE
	remove.pressed.connect(_remove_loop)
	_repeat_edit.add_child(remove)
	_repeat_line.add_child(_repeat_edit)
	_loop_frame = PanelContainer.new()
	_add_until_button = Button.new()
	_add_until_button.text = "+ Until stuck"
	_add_until_button.focus_mode = Control.FOCUS_NONE
	_add_until_button.pressed.connect(set_until_stuck.bind(true))


## Remove on the loop line: takes away whichever loop card is there.
func _remove_loop() -> void:
	if _book.is_until_stuck():
		set_until_stuck(false)
	else:
		set_repeat(0)


## The tray: a row of "when" pieces and a row of "do" pieces, each labelled.
func _build_tray() -> VBoxContainer:
	var tray := VBoxContainer.new()
	tray.visible = false
	var help := Label.new()
	help.text = "Drag a card onto a rule, or tap it and then the rule."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD
	help.add_theme_font_size_override("font_size", 14)
	tray.add_child(help)
	for spec in [
		["When", RulePiece.KIND_CONDITION, Rule.CONDITIONS],
		["Do", RulePiece.KIND_ACTION, Rule.ACTIONS],
	]:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = spec[0]
		label.custom_minimum_size = Vector2(44, 0)
		row.add_child(label)
		for key in spec[2]:
			var piece := RulePiece.new(spec[1], key)
			piece.tapped.connect(hold_piece.bind(spec[1], key))
			_pieces.append(piece)
			row.add_child(piece)
		tray.add_child(row)
	return tray


func get_pieces() -> Array[RulePiece]:
	return _pieces
