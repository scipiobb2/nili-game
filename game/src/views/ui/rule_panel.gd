extends PanelContainer
class_name RulePanel
## The hero's rules beside the maze (experiments E2 and E3): an on/off switch in words and a
## card per rule (`RuleCard`, `ADR-0012`), seen as Pictures, Symbols or Words, or the whole
## program as Code. The program shows as its blocks (`ADR-0043`): each block a frame whose
## head says how it runs; a program of one block that runs once has no head. While a Go
## plays, the running block's head counts its passes. "Edit rules" opens the editor screen
## (`EditorScreen`, `ADR-0044`); editing happens there, not here.
## During a Go the game shows each check here (`ADR-0015`): a pointer on the rule being
## read, and "yes" or "no" on each card.

signal rules_changed
## The editor screen opens (true) or closes (false).
signal edit_mode_changed(editing: bool)
signal go_requested
signal view_changed(view: String)
## A saved program was chosen from the "Switch" list, by id (`ADR-0045`).
signal program_chosen(id: String)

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
const EDIT_TEXT := "Edit rules"
const PROGRAM_TEXT := "Program: %s"
const SWITCH_TEXT := "Switch"
const NO_PROGRAMS_TEXT := "Switch (none saved)"
## A block's head once it has run in this Go.
const DONE_WORD := "done"
## A switch's width: room for "off" at a 44-pixel target (U4).
const SWITCH_WIDTH := 52.0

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
var _edit_button: Button
var _program_editor: ProgramEditor
## The program's name and the list to switch to a saved one (`ADR-0045`).
var _program_label: Label
var _changed_label: Label
var _switch_button: Button
var _switch_list: PopupMenu
## The saved programs the list offers, as [id, name] pairs.
var _saved_programs: Array[Array] = []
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
## Each rule's row by index, and each block's head by index (none for a headless block).
var _rule_rows: Array[Control] = []
var _heads := {}
## The block running now, by number from 1 (`ADR-0044`); 0 when no Go runs.
var _running_block := 0
## The pass the running block is on, and its N (0 for until stuck); 0 when none runs.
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
	_edit_button.text = EDIT_TEXT
	_edit_button.focus_mode = Control.FOCUS_NONE
	_edit_button.pressed.connect(func(): set_editing(true))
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
	_rows.add_theme_constant_override("separation", 6)
	_python = Label.new()
	_python.add_theme_font_size_override("font_size", 15)
	# A long line, such as one ending "# no, then yes: too late", wraps rather than pushing
	# the panel past the screen's edge (U7, play check of 2026-12-19).
	_python.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_python.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# The rules scroll when there are more than the column holds (`ADR-0016`).
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var program := VBoxContainer.new()
	program.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	program.add_child(_rows)
	program.add_child(_python)
	_scroll.add_child(program)
	for child in [
		header, _build_program_row(), _queue_label, _note, views, _code_page_row, _scroll
	]:
		box.add_child(child)
	add_child(box)


## "Program: Fox · changed" and "Switch" under the header (`ADR-0045`).
func _build_program_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	_program_label = Label.new()
	_program_label.text = PROGRAM_TEXT % ProgramLibrary.NOT_SAVED
	_program_label.add_theme_font_size_override("font_size", 15)
	_program_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_program_label.clip_text = true
	_program_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(_program_label)
	# "changed" stands apart, so a long name never hides it (finding 11).
	_changed_label = Label.new()
	_changed_label.add_theme_font_size_override("font_size", 15)
	row.add_child(_changed_label)
	_switch_button = Button.new()
	_switch_button.focus_mode = Control.FOCUS_NONE
	_switch_button.add_theme_font_size_override("font_size", 15)
	_switch_button.custom_minimum_size = Vector2(0, IconButton.MIN_SIDE)
	_switch_button.pressed.connect(open_switch_list)
	row.add_child(_switch_button)
	_switch_list = PopupMenu.new()
	_switch_list.add_theme_font_size_override("font_size", 18)
	_switch_list.id_pressed.connect(func(item: int): program_chosen.emit(_saved_programs[item][0]))
	row.add_child(_switch_list)
	set_saved_programs([] as Array[Array])
	return row


## The program's name as the editor shows it: "Fox", "Fox · changed" or "not saved".
func set_program_name(name: String) -> void:
	var suffix := " · " + ProgramLibrary.CHANGED
	var changed := name.ends_with(suffix)
	_program_label.text = PROGRAM_TEXT % name.trim_suffix(suffix)
	_changed_label.text = suffix.strip_edges() if changed else ""


func get_program_name() -> String:
	return _program_label.text + (" " + _changed_label.text if _changed_label.text != "" else "")


## The saved programs "Switch" lists, as [id, name] pairs in their order.
func set_saved_programs(programs: Array[Array]) -> void:
	_saved_programs = programs.duplicate()
	_refresh_switch()


func _refresh_switch() -> void:
	_switch_button.text = SWITCH_TEXT if not _saved_programs.is_empty() else NO_PROGRAMS_TEXT
	_switch_button.disabled = _saved_programs.is_empty() or _locked


## Opens the list of saved programs under "Switch"; refused while a Go plays.
func open_switch_list() -> void:
	if _switch_button.disabled:
		return
	_switch_list.clear()
	for index in _saved_programs.size():
		_switch_list.add_item(_saved_programs[index][1], index)
	if _switch_button.is_inside_tree():
		var at := _switch_button.get_screen_position() + Vector2(0, _switch_button.size.y)
		_switch_list.popup(Rect2i(Vector2i(at), Vector2i(0, 0)))


func get_switch_list() -> PopupMenu:
	return _switch_list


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


## Draws the program again after it changed elsewhere (the editor screen).
func refresh() -> void:
	_checks.clear()
	_pointer = 0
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


## Whether the editor screen is open.
func is_editing() -> bool:
	return _editing


## Opens (true) or closes (false) the editor screen; refused while a Go plays.
func set_editing(editing: bool) -> void:
	if editing and _blocked():
		return
	if editing == _editing:
		return
	_editing = editing
	edit_mode_changed.emit(editing)


## Switches rule `index` on or off (keys 1-9 call this). In the game it goes through the
## editor's undo (`set_program_editor`), so undo takes it back like any edit.
func toggle_rule(index: int) -> void:
	var rules := _book.get_rules()
	if index < 0 or index >= rules.size() or _blocked():
		return
	if _program_editor != null:
		_program_editor.toggle(index)
		return
	_change(func(): rules[index].enabled = not rules[index].enabled)


## The editor whose undo keys 1-9 and the switches use (design review 2026-12-20).
func set_program_editor(editor: ProgramEditor) -> void:
	_program_editor = editor


# Program changes from code: keys 1-9, and the setups of tests and play checks. She edits on
# the editor screen. Each is refused during a Go and announced with `rules_changed`.


## Adds a switched-on walker rule at the end of the last block.
func add_rule() -> void:
	_change(func(): _book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY)))


func set_condition(index: int, condition: String) -> void:
	_change(func(): _book.get_rules()[index].condition = condition)


func set_action(index: int, action: String) -> void:
	_change(func(): _book.get_rules()[index].action = action)


func remove_rule(index: int) -> void:
	_change(func(): _book.remove_at(index))


func move_rule(index: int, step: int) -> void:
	_change(func(): _book.move(index, step))


## Puts Repeat ×`count` round the first block (0 takes it away).
func set_repeat(count: int) -> void:
	_change(func(): _book.set_repeat(count))


## Puts "repeat until stuck" round the first block, or takes it away.
func set_until_stuck(on: bool) -> void:
	_change(func(): _book.set_until_stuck(on))


## Switches rule `index`'s "otherwise" on or off (`ADR-0025`).
func set_otherwise(index: int, on: bool) -> void:
	_change(func(): _book.get_rules()[index].otherwise = on)


## Shows one check of a Go: rule `rule_number` (from 1) said yes or no, and the pointer
## moves to it.
func show_check(rule_number: int, held: bool) -> void:
	_checks[rule_number] = RuleCard.CHECK_YES if held else RuleCard.CHECK_NO
	_point_at(rule_number)


## Shows that rule `rule_number` (from 1) was skipped: an earlier rule in its "otherwise"
## chain held (`ADR-0025`). The pointer stops on it.
func show_skip(rule_number: int) -> void:
	_checks[rule_number] = RuleCard.CHECK_SKIPPED
	_point_at(rule_number)


func _point_at(rule_number: int) -> void:
	_pointer = rule_number
	_refresh()
	_keep_pointer_line_in_view.call_deferred()
	if rule_number - 1 < _rule_rows.size():
		_keep_in_view.call_deferred(_rule_rows[rule_number - 1])


## Scrolls the program so the pointer's rule shows, once the rows have their layout.
func _keep_in_view(row: Control) -> void:
	if is_instance_valid(row) and row.is_inside_tree():
		_scroll.ensure_control_visible(row)


## Rule `rule_number` (from 1) said no in its turn but would say yes where the hero now
## stands: it was checked too early (`ADR-0035`). The pointer stays where it is.
func show_missed(rule_number: int) -> void:
	_checks[rule_number] = RuleCard.CHECK_MISSED
	_refresh()


## The pointer leaves the program; the yes and no marks stay until `clear_checks`.
func end_checks() -> void:
	_pointer = 0
	_running_block = 0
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


## Locks the program while a Go plays back; every change is refused until it is unlocked.
func set_locked(locked: bool) -> void:
	_locked = locked
	_refresh_switch()


func is_locked() -> bool:
	return _locked


## Whether a change must be refused now. A refused click on a switch is redrawn back, so
## the screen never shows a change that did not happen.
func _blocked() -> bool:
	if _locked:
		_refresh.call_deferred()
	return _locked


func _change(change: Callable) -> void:
	if _blocked():
		return
	var before := _book.copy()
	change.call()
	if _book.same_as(before):
		_refresh()
		return
	refresh()
	rules_changed.emit()


## Block `number` (from 1) of the program starts running (`ADR-0044`): its head counts the
## passes, and the Code view's loop note goes on its loop line.
func show_block(number: int) -> void:
	_running_block = number
	_pass = 0
	_passes = 0
	_refresh()


## Shows which pass of the running block is playing, as the passes left after it; 0 clears
## it.
func show_pass(pass_number: int, of: int) -> void:
	_pass = pass_number
	_passes = of
	if _running_block == 0 and pass_number > 0:
		_running_block = 1
	_refresh()


## The head of the running block as she reads it, else of the first block with a head; ""
## when no block has one.
func get_repeat_text() -> String:
	var number := _running_block if _heads.has(_running_block - 1) else _first_head() + 1
	if not _heads.has(number - 1):
		return ""
	return _heads[number - 1].text


func _first_head() -> int:
	var keys := _heads.keys()
	keys.sort()
	return keys[0] if not keys.is_empty() else -1


func get_python() -> String:
	return _python.text


## The switch of rule `index`, for tests and play checks.
func get_switch(index: int) -> Button:
	if index < 0 or index >= _rule_rows.size():
		return null
	return _rule_rows[index].get_child(1)


func _refresh() -> void:
	if _book == null:
		return
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_rule_rows.clear()
	_heads.clear()
	var show_code := _view == "code"
	if not show_code:
		var first := 0
		var blocks := _book.get_blocks()
		for block_index in blocks.size():
			_rows.add_child(_block(blocks[block_index], block_index, first))
			first += blocks[block_index].rules.size()
	_python.visible = show_code
	_code_page_row.visible = show_code
	_python.text = _python_text()


## One block: a head when it has one, then its rows, in a frame shaped like a bracket.
func _block(block: RuleBlock, block_index: int, first: int) -> Control:
	var column := VBoxContainer.new()
	var headed := _book.block_count() > 1 or block.is_loop()
	if headed:
		var head := Label.new()
		head.text = _head_text(block, block_index)
		head.add_theme_font_size_override("font_size", 17)
		_heads[block_index] = head
		column.add_child(head)
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.draw_center = false
	if headed:
		# A bracket: a heavy bar down the left and a foot, open on the right, like the body
		# of a Python block. Shape, not colour.
		style.border_width_left = 6
		style.border_width_bottom = 4
		style.border_width_top = 2
		style.border_color = RuleCard.PAPER.darkened(0.2)
		style.corner_radius_bottom_left = 8
		style.content_margin_left = 14
		style.content_margin_top = 6
		style.content_margin_bottom = 8
		style.content_margin_right = 2
	frame.add_theme_stylebox_override("panel", style)
	var rows := VBoxContainer.new()
	frame.add_child(rows)
	for offset in block.rules.size():
		var row := _play_row(first + offset, block.rules[offset])
		_rule_rows.append(row)
		rows.add_child(row)
	column.add_child(frame)
	return column


## A block's head: how it runs, with the pass count while it runs (`ADR-0021`), and its
## number when the program has more than one block.
func _head_text(block: RuleBlock, block_index: int) -> String:
	var text := (
		"Repeat ×%d" % block.count if block.runs == RuleBlock.RUNS_TIMES else block.describe()
	)
	if block.runs == RuleBlock.RUNS_UNTIL_STUCK:
		text = "Repeat until stuck"
	if _book.block_count() > 1:
		text = "Block %d: %s" % [block_index + 1, text]
	if _running_block == block_index + 1 and _loop_note() != "":
		text += "   " + _loop_note()
	elif _running_block > block_index + 1:
		# A block that has run in this Go (`design/rule-editor.md`, The screen).
		text += "   " + DONE_WORD
	return text


## The Code view's text: the program, or a level of the hero's library (`ADR-0031`).
func _python_text() -> String:
	if _view == "code" and _code_page != CODE_PAGE_PROGRAM:
		return _library.read(_code_page)
	var notes := _checks.duplicate()
	for number in notes:
		if notes[number] == RuleCard.CHECK_MISSED:
			notes[number] = MISSED_NOTE
	if _pointer > 0:
		var check: String = notes.get(_pointer, "")
		notes[_pointer] = (check + "  " if check != "" else "") + POINTER_NOTE
	var loop_notes := {} if _loop_note() == "" else {maxi(_running_block, 1): _loop_note()}
	return _book.to_python(notes, loop_notes)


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
	# On and off in words (`ADR-0043` point 4): tick boxes were read as a selection.
	var switch := Button.new()
	switch.focus_mode = Control.FOCUS_NONE
	switch.text = "%d %s" % [index + 1, "on" if rule.enabled else "off"]
	switch.custom_minimum_size = Vector2(SWITCH_WIDTH, IconButton.MIN_SIDE)
	switch.add_theme_font_size_override("font_size", 14)
	switch.pressed.connect(func(): toggle_rule(index))
	var style := StyleBoxFlat.new()
	# On the dark column "on" is lit and "off" hollow, so "off" never looks lit (play check,
	# 2026-12-19); the word says it either way.
	style.bg_color = RuleCard.PAPER
	style.draw_center = rule.enabled
	style.set_border_width_all(2)
	style.border_color = RuleCard.PAPER
	style.set_corner_radius_all(16)
	for state in ["normal", "hover", "pressed"]:
		switch.add_theme_stylebox_override(state, style)
	var text_color := RuleCard.INK if rule.enabled else RuleCard.PAPER
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		switch.add_theme_color_override(state, text_color)
	var card := RuleCard.new(rule)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.in_chain = _book.continues_chain(index)
	card.set_view(_view)
	card.set_check(_check_for(index, rule), _pointer == index + 1)
	row.add_child(switch)
	row.add_child(card)
	return row


## What a rule's card shows: the last Go's check, or "not finished" for a switched-on rule
## with an empty half, which a Go never checks (`ADR-0041`).
func _check_for(index: int, rule: Rule) -> String:
	if rule.enabled and not rule.is_finished():
		return RuleCard.CHECK_UNFINISHED
	return get_check(index + 1)


## How many passes of the running block come after the one playing: it counts down to 0
## (`design/research-notes.md`, repeat made visible); until stuck counts the rounds. Empty
## when none runs.
func _loop_note() -> String:
	if _pass == 0:
		return ""
	if _passes == 0:
		return "round %d" % _pass
	return "left: %d" % (_passes - _pass)
