extends Control
class_name EditorScreen
## The editor screen (`design/rule-editor.md`, The editor screen; `ADR-0043`, `ADR-0044`):
## the program on the left, as blocks of rules, and on the right what fits the selection.
## With nothing selected the right side shows the help line and the program as code. It
## draws a `ProgramEditor` and passes taps and drops to it; it holds only what is about the
## screen itself: the view, whether the saved programs are open, and a name being typed.

signal done_pressed
## A program was saved, renamed or removed: the panel's list and name follow (`ADR-0045`).
signal programs_changed
## Cards marked "new" were shown among the choices: the owner has now seen them (`ADR-0041`
## section 5, U12).
signal cards_seen(keys: Array[String])

const TOP_BAR_HEIGHT := 64.0
const MARGIN := 16.0
## The program's share of the width; the choices take the rest.
const PROGRAM_SHARE := 0.55
const PAPER := Color(0.95, 0.93, 0.87)
const SHADE := Color(0.88, 0.86, 0.8)
const INK := Color(0.16, 0.16, 0.22)
## Touch targets (`design/rule-editor.md`, U4).
const TARGET := 44.0
## Heads and gaps are as small as the targets allow, so two blocks of seven rules fit (U6).
const HEAD_HEIGHT := 48.0
const GAP := 4
const BLOCK_GAP := 6
const NUMBER_WIDTH := 44.0
const COUNT_WIDTH := 52.0
const TOGGLE_WIDTH := 64.0
const PIECE_SIZE := Vector2(96, 76)
const LOOKING_PIECE_SIZE := Vector2(168, 152)
const FONT_SIZE := 18
const SMALL_FONT_SIZE := 15

const HELP := "Tap a rule's When or Do half to choose a card. Tap a rule's number for its settings, or a block's head for how it runs."
const NOT_SAVED := ProgramLibrary.NOT_SAVED
const PUT_IT_IN := "Put it in"
const NEW_BLOCK := "+ new block"
const CHOSEN := "chosen"
const JOINED := "joined to the rule above"
const NOT_JOINED := "not joined"
const SAVED_NOTE := "Saved."
const REMOVED_NOTE := "Removed. It is kept in the removed folder."
const NO_LIBRARY_NOTE := "Programs cannot be saved here."
const SAVE_TEXT := "Save"
const SAVED_TEXT := "Saved"
const RENAMED_NOTE := "Renamed."
const NAME_CANCELLED_NOTE := "Another program was loaded, so the name was not changed."
const SAVE_FAILED_NOTE := "The program could not be saved. Try again or another name."
## The views this screen offers: Code shows on the right instead (`ADR-0044`).
const VIEWS := [
	[RuleCard.VIEW_PICTURES, "Pictures"],
	[RuleCard.VIEW_SYMBOLS, "Symbols"],
	[RuleCard.VIEW_WORDS, "Words"]
]
## The right side's tabs with nothing selected (`ADR-0045`).
const TAB_CODE := "code"
const TAB_TEST := "test"
## What a name being typed is for: a new saved program, or the id being renamed.
const NAMING_NEW := "new"

var _editor: ProgramEditor
var _library: ProgramLibrary
var _catalogue := CardCatalogue.new()
var _view := RuleCard.VIEW_PICTURES
var _programs_open := false
## "" when no name is being typed, `NAMING_NEW`, or the id of the program being renamed.
var _naming := ""
var _programs_note := ""
## A name typed into a save that failed, shown again in the field; "" for the default.
var _typed := ""
## The tab the right side shows with nothing selected; it is remembered across edits.
var _right_tab := TAB_CODE
var _test: TestMaze
## What the last test Go showed on the cards and heads (`ADR-0045` point 2).
var _checks := {}
var _pointer := 0
var _running_block := 0
var _pass := 0
var _passes := 0
## The owner's "new" cards not yet shown, and those badged in the choices shown now, with
## the role they were shown for.
var _new_cards: Array[String] = []
var _shown_new: Array[String] = []
var _shown_role := ""

## The program's name in the top bar: a button that turns into a field to type the name,
## and "Save" beside it (the owner, 2026-12-20).
var _name_button: Button
var _top_field: LineEdit
var _save_button: Button
var _top_naming := false
## The saved id of the program the name field was opened for ("" for an unsaved one).
var _top_naming_id := ""
## A note from the top bar ("Saved.", or why a name was refused); "" for none.
var _top_note := ""
var _done_button: Button
var _test_button: Button
var _note_label: Label
var _undo_button: IconButton
var _programs_button: Button
var _view_buttons := {}
var _program_scroll: ScrollContainer
var _program_list: VBoxContainer
var _choices: VBoxContainer
var _name_field: LineEdit

## The controls drawn now, for tests and the play check.
var _rule_cards: Array[ScreenRuleCard] = []
var _numbers: Array[Button] = []
var _toggles: Array[Button] = []
var _heads: Array[Button] = []
var _slots: Array[NewRuleSlot] = []
var _new_block_button: Button
var _pieces: Array[RulePiece] = []
var _put_in_button: Button
var _settings_buttons := {}


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var paper := ColorRect.new()
	paper.color = PAPER
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	add_child(_build_top_bar())
	_note_label = _label("", SMALL_FONT_SIZE)
	_note_label.position = Vector2(MARGIN, TOP_BAR_HEIGHT)
	add_child(_note_label)
	_program_scroll = ScrollContainer.new()
	_program_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_program_scroll.gui_input.connect(_on_program_backdrop_input)
	add_child(_program_scroll)
	_program_list = VBoxContainer.new()
	_program_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_program_list.add_theme_constant_override("separation", BLOCK_GAP)
	_program_scroll.add_child(_program_list)
	var choices_scroll := ScrollContainer.new()
	choices_scroll.name = "Choices"
	choices_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(choices_scroll)
	_choices = VBoxContainer.new()
	_choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices.add_theme_constant_override("separation", 8)
	choices_scroll.add_child(_choices)
	_test = TestMaze.new()
	_test.visible = false
	_test.check_shown.connect(_on_test_check)
	_test.block_started.connect(
		func(number: int):
			_running_block = number
			_pass = 0
			_passes = 0
			_build_program()
	)
	_test.pass_started.connect(
		func(number: int, of: int):
			_running_block = maxi(_running_block, 1)
			_pass = number
			_passes = of
			_build_program()
	)
	_test.running_changed.connect(_on_test_running)
	_test.reset_done.connect(
		func():
			_clear_test_results()
			_build_program()
	)
	add_child(_test)
	resized.connect(_place_sides)


## Gives the screen the program's editor and the saved programs (null: no saving here).
func setup(editor: ProgramEditor, library: ProgramLibrary, view: String) -> void:
	_editor = editor
	_library = library
	if not _editor.program_changed.is_connected(_clear_test_results):
		_editor.program_changed.connect(_clear_test_results)
	if not _editor.program_replaced.is_connected(_cancel_top_naming):
		_editor.program_replaced.connect(_cancel_top_naming)
	_view = view if _is_screen_view(view) else RuleCard.VIEW_PICTURES
	_refresh()


## Marks these cards "new" until the choices first show them (U12).
func set_new_cards(keys: Array[String]) -> void:
	_new_cards = keys.duplicate()


## Whether card `key` carries the "new" badge among the choices shown now.
func is_badged(key: String) -> bool:
	return _shown_new.has(key)


func open() -> void:
	visible = true
	_programs_open = false
	_naming = ""
	_editor.let_go()
	_place_sides()
	_refresh()


func close() -> void:
	visible = false
	_top_naming = false
	_naming = ""


## Esc's jobs on this screen, one per press (`design/rule-editor.md`, Esc on the editor
## screen): a name being typed, the explanation box, the saved programs, the selection.
##
## Returns:
##     Whether Esc did something.
func handle_escape() -> bool:
	var did := true
	if _test.is_running():
		_test.stop()
	elif _top_naming:
		_top_naming = false
		_top_note = ""
	elif _naming != "":
		_naming = ""
	elif _editor.get_looking_at() != "":
		_editor.escape()
	elif _programs_open:
		_programs_open = false
	else:
		did = _editor.escape()
	_refresh()
	return did


func undo() -> void:
	_editor.undo()
	_refresh()


## Gives the Test tab the maze she came from (`ADR-0045`); called each time the screen
## opens, so the test starts fresh on that maze. See `TestMaze.setup`.
func setup_test(
	world: GridWorld,
	seed: int,
	round_limit: int,
	step_seconds: Callable,
	new_maze: Callable,
	change_speed: Callable = Callable(),
	run_log: RunLog = null,
	header: Dictionary = {}
) -> void:
	_test.setup(
		world,
		seed,
		_editor.get_book(),
		round_limit,
		step_seconds,
		new_maze,
		change_speed,
		run_log,
		header
	)
	_clear_test_results()


## The top bar's "Test": lets go of the selection and shows the Test tab.
func open_test() -> void:
	if _test.is_running():
		return
	_programs_open = false
	_naming = ""
	_editor.let_go()
	_right_tab = TAB_TEST
	_refresh()


func get_test() -> TestMaze:
	return _test


func is_test_shown() -> bool:
	return _test.visible


## The last test's checks no longer describe the program after a change (push review
## 2026-12-20): an edit, a load, an undo, a restart or a new test maze clears them.
func _clear_test_results() -> void:
	_checks.clear()
	_pointer = 0

	if _editor != null and visible:
		_build_program()


## A load, an undo, a "Save as new" or removing the saved program changes which program this
## is: a name being typed for the old one is dropped, saved or not (follow-up push review,
## 2026-12-20; push review 2026-12-20-d).
func _cancel_top_naming() -> void:
	if _top_naming:
		_top_naming = false
		_top_note = NAME_CANCELLED_NOTE


func _on_test_check(rule_number: int, check: String) -> void:
	_checks[rule_number] = check
	if check != RuleCard.CHECK_MISSED:
		_pointer = rule_number
	_build_program()


## A test Go locks editing while it plays (`ADR-0045` point 2); its checks stay on the
## cards until the next Go or edit.
func _on_test_running(running: bool) -> void:
	_editor.set_locked(running)
	if running:
		_checks.clear()
	_pointer = 0
	_running_block = 0
	_pass = 0
	_passes = 0
	_refresh()


func set_view(view: String) -> void:
	if not _is_screen_view(view):
		return
	_view = view
	_refresh()


func get_view() -> String:
	return _view


func is_programs_open() -> bool:
	return _programs_open


func open_programs() -> void:
	_editor.let_go()
	_programs_open = true
	_programs_note = ""
	_refresh()


func get_rule_cards() -> Array[ScreenRuleCard]:
	return _rule_cards


func get_numbers() -> Array[Button]:
	return _numbers


func get_toggles() -> Array[Button]:
	return _toggles


func get_heads() -> Array[Button]:
	return _heads


func get_slots() -> Array[NewRuleSlot]:
	return _slots


func get_new_block_button() -> Button:
	return _new_block_button


func get_pieces() -> Array[RulePiece]:
	return _pieces


func get_put_in_button() -> Button:
	return _put_in_button


## A button of the right side by its label, such as "Once", "4", "Load Fox"; null if none.
func get_settings_button(label: String) -> Button:
	return _settings_buttons.get(label)


func get_name_text() -> String:
	return _name_button.text


func get_note() -> String:
	return _note_label.text


func get_name_field() -> LineEdit:
	return _name_field if _naming != "" else null


## The right side's text, for tests: the help line and code, or the explanation.
func get_choices_text() -> String:
	var parts: Array[String] = []
	for child in _choices.find_children("*", "Label", true, false):
		parts.append((child as Label).text)
	return "\n".join(parts)


func _unhandled_key_input(event: InputEvent) -> void:
	if (
		visible
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode == KEY_Z
		and event.ctrl_pressed
	):
		undo()
		get_viewport().set_input_as_handled()


func _build_top_bar() -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.position = Vector2(MARGIN, 8)
	bar.add_theme_constant_override("separation", 12)
	_done_button = _button("Done", func(): done_pressed.emit())
	var done := _done_button
	done.custom_minimum_size = Vector2(96, TARGET)
	bar.add_child(done)
	_name_button = _button("", start_top_naming)
	_name_button.custom_minimum_size = Vector2(260, TARGET)
	_name_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_name_button.clip_text = true
	_name_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_plain(_name_button)
	bar.add_child(_name_button)
	_top_field = LineEdit.new()
	_top_field.custom_minimum_size = Vector2(260, TARGET)
	_top_field.max_length = ProgramFile.NAME_MAX + 10
	_top_field.visible = false
	_top_field.text_submitted.connect(func(_text: String): finish_top_naming())
	bar.add_child(_top_field)
	_save_button = _button(SAVE_TEXT, save_from_top)
	_save_button.custom_minimum_size = Vector2(96, TARGET)
	bar.add_child(_save_button)
	_undo_button = IconButton.new(IconButton.ICON_UNDO)
	_undo_button.pressed.connect(undo)
	bar.add_child(_undo_button)
	_programs_button = _button("Programs", open_programs)
	_programs_button.custom_minimum_size = Vector2(120, TARGET)
	bar.add_child(_programs_button)
	_test_button = _button("Test", open_test)
	_test_button.custom_minimum_size = Vector2(96, TARGET)
	bar.add_child(_test_button)
	for spec in VIEWS:
		var key: String = spec[0]
		var view_button := _button(spec[1], func(): set_view(key))
		view_button.toggle_mode = true
		view_button.custom_minimum_size = Vector2(96, TARGET)
		_view_buttons[key] = view_button
		bar.add_child(view_button)
	return bar


## Lays the two sides out under the top bar.
func _place_sides() -> void:
	var top := TOP_BAR_HEIGHT + 24.0
	var split := floorf(size.x * PROGRAM_SHARE)
	_program_scroll.position = Vector2(MARGIN, top)
	_program_scroll.size = Vector2(split - MARGIN * 1.5, size.y - top - MARGIN)
	var choices_scroll: ScrollContainer = get_node("Choices")
	choices_scroll.position = Vector2(split + MARGIN * 0.5, top)
	choices_scroll.size = Vector2(size.x - split - MARGIN * 1.5, size.y - top - MARGIN)
	# The Test tab sits under the tab row, in the same place as the choices.
	_test.position = choices_scroll.position + Vector2(0, TARGET + 8)
	_test.size = choices_scroll.size - Vector2(0, TARGET + 8)


func _refresh() -> void:
	if _editor == null:
		return
	for key in _view_buttons:
		_view_buttons[key].set_pressed_no_signal(key == _view)
	# While a test plays nothing may take it away (design review 2026-12-20, finding 7).
	var testing := _test.is_running()
	_undo_button.disabled = not _editor.can_undo() or testing
	_programs_button.visible = _library != null
	_programs_button.disabled = testing
	_done_button.disabled = testing
	_test_button.disabled = testing
	_name_button.text = _program_name()
	_note_label.text = _top_note if _top_note != "" else _editor.get_note()
	_refresh_top_naming(testing)
	_build_program()
	_build_choices()


func _program_name() -> String:
	return NOT_SAVED if _library == null else _library.describe(_editor.get_book())


# --- The program side -------------------------------------------------------------------


func _build_program() -> void:
	_clear(_program_list)
	_rule_cards.clear()
	_numbers.clear()
	_toggles.clear()
	_heads.clear()
	_slots.clear()
	var book := _editor.get_book()
	var first := 0
	var blocks := book.get_blocks()
	for block_index in blocks.size():
		_program_list.add_child(_block_frame(blocks[block_index], block_index, first))
		first += blocks[block_index].rules.size()
	_new_block_button = _button(NEW_BLOCK, func(): _act(_editor.add_block))
	_new_block_button.custom_minimum_size = Vector2(0, TARGET)
	_program_list.add_child(_new_block_button)


func _block_frame(block: RuleBlock, block_index: int, first: int) -> PanelContainer:
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = SHADE
	style.set_border_width_all(2)
	style.border_color = INK
	style.set_corner_radius_all(10)
	style.set_content_margin_all(BLOCK_GAP)
	frame.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", GAP)
	frame.add_child(column)
	var head := _button(
		"Block %d: %s%s" % [block_index + 1, block.describe(), _head_note(block_index)],
		func(): _select(ProgramEditor.SELECT_BLOCK, block_index)
	)
	head.custom_minimum_size = Vector2(0, HEAD_HEIGHT)
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_plain(head)
	_frame_if(head, _editor.is_selected(ProgramEditor.SELECT_BLOCK, block_index))
	_heads.append(head)
	column.add_child(head)
	for offset in block.rules.size():
		column.add_child(_rule_row(block.rules[offset], first + offset))
	var slot := NewRuleSlot.new()
	slot.ink = INK
	slot.tapped.connect(func(): _select(ProgramEditor.SELECT_SLOT, block_index))
	slot.piece_dropped.connect(
		func(_kind: String, key: String): _act(func(): _editor.drop_on_slot(key, block_index))
	)
	_frame_if(slot, _editor.is_selected(ProgramEditor.SELECT_SLOT, block_index))
	_slots.append(slot)
	column.add_child(slot)
	return frame


## While a test Go plays: the running block's pass count, or "done" for one that has run.
func _head_note(block_index: int) -> String:
	if _running_block == block_index + 1 and _pass > 0:
		return "   round %d" % _pass if _passes == 0 else "   left: %d" % (_passes - _pass)
	if _running_block > block_index + 1:
		return "   " + RulePanel.DONE_WORD
	return ""


func _rule_row(rule: Rule, index: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var number := _button(str(index + 1), func(): _select(ProgramEditor.SELECT_RULE, index))
	number.custom_minimum_size = Vector2(NUMBER_WIDTH, RuleCard.HEIGHT)
	_plain(number)
	_frame_if(number, _editor.is_selected(ProgramEditor.SELECT_RULE, index))
	_numbers.append(number)
	row.add_child(number)
	var toggle := _on_off(rule.enabled, func(): _act(func(): _editor.toggle(index)))
	toggle.custom_minimum_size = Vector2(TOGGLE_WIDTH, RuleCard.HEIGHT)
	_toggles.append(toggle)
	row.add_child(toggle)
	var card := ScreenRuleCard.new(rule, index)
	card.set_view(_view)
	card.in_chain = _editor.get_book().continues_chain(index)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if rule.enabled and not rule.is_finished():
		card.set_check(RuleCard.CHECK_UNFINISHED, false)
	elif _checks.has(index + 1):
		card.set_check(_checks[index + 1], _pointer == index + 1)
	if _editor.is_selected(ProgramEditor.SELECT_WHEN, index):
		card.set_selected_half(RuleCard.HALF_WHEN)
	elif _editor.is_selected(ProgramEditor.SELECT_DO, index):
		card.set_selected_half(RuleCard.HALF_DO)
	card.half_tapped.connect(_on_half_tapped)
	card.piece_dropped.connect(
		func(at: int, _kind: String, key: String): _act(func(): _editor.drop_on_rule(key, at))
	)
	card.rule_dropped.connect(func(from: int, to: int): _act(func(): _editor.drag_rule(from, to)))
	_rule_cards.append(card)
	row.add_child(card)
	return row


func _on_half_tapped(index: int, half: String) -> void:
	_select(
		ProgramEditor.SELECT_WHEN if half == RuleCard.HALF_WHEN else ProgramEditor.SELECT_DO, index
	)


## A tap on empty space on the program side lets go (`ADR-0043` point 2).
func _on_program_backdrop_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and not event.pressed
	):
		_programs_open = false
		_naming = ""
		_editor.let_go()
		_refresh()


# --- The choices side -------------------------------------------------------------------


func _build_choices() -> void:
	_clear(_choices)
	_pieces.clear()
	_put_in_button = null
	_settings_buttons.clear()
	_name_field = null
	_test.visible = false
	if _programs_open:
		_build_programs()
		return
	if _editor.choice_role() == "":
		_shown_role = ""
	match _editor.get_selection_kind():
		ProgramEditor.SELECT_WHEN, ProgramEditor.SELECT_DO, ProgramEditor.SELECT_SLOT:
			_build_cards()
		ProgramEditor.SELECT_RULE:
			_build_rule_settings(_editor.get_selection_index())
		ProgramEditor.SELECT_BLOCK:
			_build_block_settings(_editor.get_selection_index())
		_:
			_choices.add_child(_tab_row())
			if _right_tab == TAB_TEST:
				_test.visible = true
				return
			_choices.add_child(_label(HELP, SMALL_FONT_SIZE, true))
			var code := _label(_editor.get_book().to_python(), SMALL_FONT_SIZE)
			code.add_theme_font_override("font", _code_font())
			_choices.add_child(code)


## "Code | Test" over the right side with nothing selected; the chosen tab is filled.
func _tab_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for spec in [[TAB_CODE, "Code"], [TAB_TEST, "Test"]]:
		var tab: String = spec[0]
		var button := _button(spec[1], func(): _act(func(): _right_tab = tab))
		_style(button, _right_tab == tab)
		button.disabled = _test.is_running()
		button.custom_minimum_size = Vector2(110, TARGET)
		_settings_buttons["tab " + tab] = button
		row.add_child(button)
	return row


func _build_cards() -> void:
	var role := _editor.choice_role()
	var looking := _editor.get_looking_at()
	if role != _shown_role:
		_shown_role = role
		_shown_new.clear()
		for card in _catalogue.for_role(role):
			if _new_cards.has(card.key):
				_shown_new.append(card.key)
				_new_cards.erase(card.key)
		if not _shown_new.is_empty():
			cards_seen.emit(_shown_new.duplicate())
	if looking != "":
		_choices.add_child(_explanation(looking, role))
	for section in _catalogue.sections_for(role):
		_choices.add_child(_label(CardCatalogue.SECTION_WORDS[section], FONT_SIZE))
		_choices.add_child(_label(CardCatalogue.SECTION_SENTENCES[section], SMALL_FONT_SIZE, true))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		for card in _catalogue.for_role(role):
			if card.section == section:
				flow.add_child(_piece(card, role, card.key == looking))
		_choices.add_child(flow)


func _piece(card: Card, role: String, looking: bool) -> RulePiece:
	var kind := RulePiece.KIND_CONDITION if role == Card.ROLE_WHEN else RulePiece.KIND_ACTION
	var piece := RulePiece.new(kind, card.key)
	piece.set_view(_view)
	piece.custom_minimum_size = PIECE_SIZE
	# The card being looked at: the dashed outline, so it differs from the selection frame.
	piece.hint_half = piece.half if looking else ""
	piece.tapped.connect(func(): _act(func(): _editor.tap_card(card.key)))
	if _shown_new.has(card.key):
		piece.add_child(NewBadge.new())
	_pieces.append(piece)
	return piece


## The explanation box: the card large, its words, its sentence, its code line, and "Put it
## in" (`ADR-0044` point 1).
func _explanation(key: String, role: String) -> PanelContainer:
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.set_border_width_all(2)
	style.border_color = INK
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	box.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var kind := RulePiece.KIND_CONDITION if role == Card.ROLE_WHEN else RulePiece.KIND_ACTION
	var large := RulePiece.new(kind, key)
	large.set_view(RuleCard.VIEW_PICTURES)
	large.custom_minimum_size = LOOKING_PIECE_SIZE
	large.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(large)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(_label(_catalogue.words(key), FONT_SIZE + 4))
	words.add_child(_label(_catalogue.sentence(key), SMALL_FONT_SIZE + 1, true))
	var code := _label("hero.%s()" % key, SMALL_FONT_SIZE - 2)
	code.add_theme_font_override("font", _code_font())
	words.add_child(code)
	_put_in_button = _button(PUT_IT_IN, func(): _act(_editor.put_in))
	_put_in_button.custom_minimum_size = Vector2(160, TARGET)
	words.add_child(_put_in_button)
	row.add_child(words)
	return box


func _build_rule_settings(index: int) -> void:
	var book := _editor.get_book()
	if index < 0 or index >= book.size():
		return
	var rule := book.get_rules()[index]
	_choices.add_child(_label("Rule %d" % (index + 1), FONT_SIZE + 4))
	var toggle := _on_off(rule.enabled, func(): _act(func(): _editor.toggle(index)))
	toggle.custom_minimum_size = Vector2(TOGGLE_WIDTH, TARGET)
	_settings_buttons["on/off"] = toggle
	_choices.add_child(toggle)
	_choices.add_child(_label(CardCatalogue.ON_OFF_SENTENCE, SMALL_FONT_SIZE, true))
	_choices.add_child(_label("Otherwise", FONT_SIZE))
	var row := HBoxContainer.new()
	for spec in [[true, JOINED], [false, NOT_JOINED]]:
		var on: bool = spec[0]
		var choice := _choice(
			spec[1], rule.otherwise == on, func(): _act(func(): _editor.set_otherwise(index, on))
		)
		row.add_child(choice)
	_choices.add_child(row)
	var first_in_block := index == book.first_index_of_block(book.block_of(index))
	_choices.add_child(
		_label(
			(
				ProgramEditor.FIRST_IN_BLOCK_NOTE
				if first_in_block
				else _catalogue.sentence(CardCatalogue.STRUCTURE_OTHERWISE)
			),
			SMALL_FONT_SIZE,
			true
		)
	)
	_choices.add_child(_label("Move", FONT_SIZE))
	var moves := HBoxContainer.new()
	moves.add_child(
		_icon(IconButton.ICON_UP, "up", func(): _act(func(): _editor.move_rule(index, -1)))
	)
	moves.add_child(
		_icon(IconButton.ICON_DOWN, "down", func(): _act(func(): _editor.move_rule(index, 1)))
	)
	_choices.add_child(moves)
	if book.block_count() > 1:
		_choices.add_child(_label("Move to block", FONT_SIZE))
		var blocks := book.get_blocks()
		for block_index in blocks.size():
			if block_index == book.block_of(index):
				continue
			var label := "Block %d: %s" % [block_index + 1, blocks[block_index].describe()]
			var target := block_index
			_choices.add_child(
				_settings(label, func(): _act(func(): _editor.move_rule_to_block(index, target)))
			)
	_choices.add_child(
		_icon(IconButton.ICON_BIN, "remove", func(): _act(func(): _editor.remove_rule(index)))
	)


func _build_block_settings(block_index: int) -> void:
	var book := _editor.get_book()
	if block_index < 0 or block_index >= book.block_count():
		return
	var block := book.get_blocks()[block_index]
	_choices.add_child(_label("Block %d" % (block_index + 1), FONT_SIZE + 4))
	_choices.add_child(_label("How it runs", FONT_SIZE))
	for how in RuleBlock.RUNS:
		var chosen := block.runs == how
		var words: String = CardCatalogue.RUNS_WORDS[how]
		var choice := _choice(
			words, chosen, func(): _act(func(): _editor.set_block_runs(block_index, how))
		)
		choice.custom_minimum_size = Vector2(260, TARGET)
		_settings_buttons[words] = choice
		_choices.add_child(choice)
		_choices.add_child(_label(CardCatalogue.RUNS_SENTENCES[how], SMALL_FONT_SIZE, true))
	if block.runs == RuleBlock.RUNS_TIMES:
		# The chosen count is filled and named in words above the grid; "(chosen)" on a
		# number widened its column (play check, 2026-12-19).
		_choices.add_child(_label("How many times: %d" % block.count, FONT_SIZE))
		var grid := GridContainer.new()
		grid.columns = 7
		for count in range(RuleBlock.REPEAT_MIN, RuleBlock.REPEAT_MAX + 1):
			var times := count
			var number := _button(
				str(count),
				func():
					_act(func(): _editor.set_block_runs(block_index, RuleBlock.RUNS_TIMES, times))
			)
			_style(number, block.count == count)
			number.custom_minimum_size = Vector2(COUNT_WIDTH, TARGET)
			_settings_buttons[str(count)] = number
			grid.add_child(number)
		_choices.add_child(grid)
	_choices.add_child(_label("Move", FONT_SIZE))
	var moves := HBoxContainer.new()
	moves.add_child(
		_icon(IconButton.ICON_UP, "up", func(): _act(func(): _editor.move_block(block_index, -1)))
	)
	moves.add_child(
		_icon(
			IconButton.ICON_DOWN, "down", func(): _act(func(): _editor.move_block(block_index, 1))
		)
	)
	_choices.add_child(moves)
	_choices.add_child(
		_icon(
			IconButton.ICON_BIN, "remove", func(): _act(func(): _editor.remove_block(block_index))
		)
	)


# --- Saved programs ---------------------------------------------------------------------


func _build_programs() -> void:
	_choices.add_child(_settings("Back", func(): _close_programs()))
	_choices.add_child(_label("Programs", FONT_SIZE + 4))
	if _library == null:
		_choices.add_child(_label(NO_LIBRARY_NOTE, SMALL_FONT_SIZE, true))
		return
	var book := _editor.get_book()
	if _naming == NAMING_NEW:
		_choices.add_child(_naming_row(_typed if _typed != "" else _library.default_name()))
	else:
		_choices.add_child(_settings("Save as new", func(): _start_naming(NAMING_NEW)))
	if _library.name_of(book.saved_id) != "" and _library.has_changed(book):
		_choices.add_child(_settings("Save", _save_over))
	if _programs_note != "":
		_choices.add_child(_label(_programs_note, SMALL_FONT_SIZE, true))
	for entry in _library.list():
		var id: String = entry[0]
		var name: String = entry[1]
		if _naming == id:
			_choices.add_child(_naming_row(name))
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var label := _label(name, FONT_SIZE)
		label.custom_minimum_size = Vector2(220, TARGET)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)
		row.add_child(_settings("Load " + name, func(): _load(id), "Load"))
		row.add_child(_settings("Rename " + name, func(): _start_naming(id), "Rename"))
		row.add_child(_icon(IconButton.ICON_BIN, "remove " + name, func(): _remove(id)))
		_choices.add_child(row)


func _naming_row(start: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_name_field = LineEdit.new()
	_name_field.text = start
	_name_field.max_length = ProgramFile.NAME_MAX + 10
	_name_field.custom_minimum_size = Vector2(260, TARGET)
	_name_field.text_submitted.connect(func(_text: String): _finish_naming())
	row.add_child(_name_field)
	row.add_child(_settings("Save name", _finish_naming, "Save"))
	row.add_child(_settings("Cancel", func(): _act(func(): _naming = "")))
	_name_field.call_deferred("grab_focus")
	_name_field.call_deferred("select_all")
	return row


## The top bar's name and "Save" as the program stands: "Save" is greyed when there is
## nothing to save ("Saved"), with no programs folder, or while a test plays.
func _refresh_top_naming(testing: bool) -> void:
	_name_button.visible = not _top_naming
	_top_field.visible = _top_naming
	_name_button.disabled = _library == null or testing
	_top_field.editable = not testing
	var book := _editor.get_book()
	var saved := _library != null and _library.name_of(book.saved_id) != ""
	var up_to_date := saved and not _library.has_changed(book)
	_save_button.text = SAVED_TEXT if up_to_date and not _top_naming else SAVE_TEXT
	_save_button.disabled = _library == null or testing or (up_to_date and not _top_naming)


## A tap on the name in the top bar: type a name. A saved program's name is renamed; an
## unsaved program is saved under the name typed (the owner, 2026-12-20).
func start_top_naming() -> void:
	if _library == null or _test.is_running():
		return
	var name := _library.name_of(_editor.get_book().saved_id)
	_top_field.text = name if name != "" else _library.default_name()
	_top_naming = true
	_top_naming_id = _editor.get_book().saved_id
	_top_note = ""
	_refresh()
	_top_field.call_deferred("grab_focus")
	_top_field.call_deferred("select_all")


## "Save" in the top bar: saves a saved program's changes at once; asks an unsaved one for
## its name first; with the name field open, saves the name.
func save_from_top() -> void:
	if _library == null or _test.is_running():
		return
	if _top_naming:
		finish_top_naming()
		return
	var book := _editor.get_book()
	if _library.name_of(book.saved_id) == "":
		start_top_naming()
		return
	_top_note = SAVED_NOTE if _library.save_over(book) else SAVE_FAILED_NOTE
	programs_changed.emit()
	_refresh()


## Saves the name typed in the top bar: a rename, or a new saved program. A refused name
## keeps the field open, with the reason under the top bar.
func finish_top_naming() -> void:
	if not _top_naming or _test.is_running():
		return
	var typed := _top_field.text
	var book := _editor.get_book()
	var id := book.saved_id
	if id != _top_naming_id:
		# Another program came in while she typed (push review, 2026-12-20).
		_top_naming = false
		_top_note = NAME_CANCELLED_NOTE
		_refresh()
		return
	var problem := ""
	if _library.name_of(id) != "":
		problem = _library.rename(id, typed)
		_top_note = RENAMED_NOTE
	else:
		problem = _library.name_problem(typed)
		if problem == "":
			var new_id := _library.save_new(typed, book.copy())
			if new_id == "":
				problem = SAVE_FAILED_NOTE
			else:
				_editor.mark_saved(new_id)
				_top_note = SAVED_NOTE
	if problem != "":
		_top_note = problem
	else:
		_top_naming = false
		programs_changed.emit()
	_refresh()


func is_top_naming() -> bool:
	return _top_naming


func get_top_field() -> LineEdit:
	return _top_field


func get_save_button() -> Button:
	return _save_button


func get_name_button() -> Button:
	return _name_button


func _start_naming(what: String) -> void:
	_naming = what
	_typed = ""
	_programs_note = ""
	_refresh()


## Saves the name being typed: a new program, or a rename. A refused name keeps the field
## open with the reason.
func _finish_naming() -> void:
	if _name_field == null:
		return
	var typed := _name_field.text
	if _naming == NAMING_NEW:
		var problem := _library.name_problem(typed)
		if problem == "":
			var id := _library.save_new(typed, _editor.get_book().copy())
			if id != "":
				_editor.mark_saved(id)
				# Another program now: a name typed in the top bar for the old one goes (push review
				# 2026-12-20-d).
				_cancel_top_naming()
				_programs_note = SAVED_NOTE
				_naming = ""
			else:
				# The disk refused it: say so, and keep what she typed (push review).
				_programs_note = SAVE_FAILED_NOTE
				_typed = typed
		else:
			_programs_note = problem
	else:
		var problem := _library.rename(_naming, typed)
		_programs_note = problem
		if problem == "":
			_naming = ""
	programs_changed.emit()
	_refresh()


func _save_over() -> void:
	_programs_note = SAVED_NOTE if _library.save_over(_editor.get_book()) else NOT_SAVED
	programs_changed.emit()
	_refresh()


func _load(id: String) -> void:
	var loaded := _library.load_program(id)
	if loaded != null:
		_editor.load_program(loaded)
	_programs_note = _editor.get_note()
	_refresh()


func _remove(id: String) -> void:
	if _library.remove(id):
		_programs_note = REMOVED_NOTE
		if _editor.get_book().saved_id == id:
			_editor.mark_saved("")
			_cancel_top_naming()
	programs_changed.emit()
	_refresh()


func _close_programs() -> void:
	_programs_open = false
	_naming = ""
	_refresh()


# --- Helpers ----------------------------------------------------------------------------


## Runs an action of the editor, then draws the screen again.
func _act(action: Callable) -> void:
	_top_note = ""
	action.call()
	_refresh()


func _select(kind: String, index: int) -> void:
	# A test Go plays on the right; selecting would hide it (`ADR-0045`).
	if _test.is_running():
		return
	_programs_open = false
	_naming = ""
	_editor.select(kind, index)
	_refresh()


func _button(text: String, on_press: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", FONT_SIZE)
	button.pressed.connect(on_press)
	return button


## A right-side button, kept by `key` (its text unless named) for tests.
func _settings(text: String, on_press: Callable, shown: String = "") -> Button:
	var button := _button(text if shown == "" else shown, on_press)
	button.custom_minimum_size = Vector2(0, TARGET)
	_settings_buttons[text] = button
	return button


func _icon(icon: String, key: String, on_press: Callable) -> IconButton:
	var button := IconButton.new(icon)
	button.set_word_shown(true)
	button.pressed.connect(on_press)
	_settings_buttons[key] = button
	return button


## A choice that reads "chosen" when it is: filled when chosen, an outline when not, so
## the two differ in greyscale (U5).
func _choice(text: String, chosen: bool, on_press: Callable) -> Button:
	var button := _button("%s  (%s)" % [text, CHOSEN] if chosen else text, on_press)
	_style(button, chosen)
	return button


## The on/off toggle in words (`ADR-0043` point 4): "on" filled, "off" an outline.
func _on_off(on: bool, on_press: Callable) -> Button:
	var button := _button("on" if on else "off", on_press)
	_style(button, on)
	return button


func _style(button: Button, filled: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = INK if filled else PAPER
	style.set_border_width_all(2)
	style.border_color = INK
	style.set_corner_radius_all(18)
	style.set_content_margin_all(6)
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, style)
	var text := PAPER if filled else INK
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, text)


## A light button with an ink outline: heads and rule numbers, so the selection's heavy
## frame and corner tab stand out on them (play check, 2026-12-19).
func _plain(button: Button) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.set_border_width_all(2)
	style.border_color = INK
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, INK)


func _frame_if(control: Control, selected: bool) -> void:
	if selected:
		control.add_child(SelectionFrame.new())


func _label(text: String, font_size: int, wrap: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 200
	return label


func _code_font() -> Font:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["monospace"])
	return font


func _clear(container: Container) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _is_screen_view(view: String) -> bool:
	for spec in VIEWS:
		if spec[0] == view:
			return true
	return false
