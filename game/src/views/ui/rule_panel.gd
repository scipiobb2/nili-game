extends PanelContainer
class_name RulePanel
## The hero's rules (experiments E2 and E3). Play mode: a switch and a card per rule
## (`RuleCard`, `ADR-0012`), seen as Pictures, Symbols or Words, or the whole program as
## Code. Edit mode (`ADR-0023`, `ADR-0041`): the rules stay picture cards; the card box's
## three drawers (When, Do, Repeat & join) hold the cards, which she drags onto a rule or
## taps and then taps where they go. A tapped rule is selected and shows its icon buttons;
## a bin shows while a rule is dragged; the "+ new rule" slot starts a rule; undo takes
## back an edit. A loop is a bracket round the whole program (`ADR-0021`, `ADR-0024`);
## while it runs, its head counts the passes.
## During a Go the game shows each check here (`ADR-0015`): a pointer on the rule being
## read, and "yes" or "no" on each card.

signal rules_changed
signal edit_mode_changed(editing: bool)
signal go_requested
signal view_changed(view: String)
signal layout_changed(layout: String)
## A drawer opened that held cards marked "new": the owner has now seen them (`ADR-0041`).
signal cards_seen(keys: Array[String])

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
## The card box's help line: tap first, since dragging is harder for children (`ADR-0041`).
const CARD_HELP := "Tap a tab for cards. Tap a card, then where it goes. Or drag it."
## The note while a card is chosen, and for cards that go somewhere else.
const HELD_NOTE := "Now tap a rule to put this card in it."
const HELD_NOTES := {
	CardCatalogue.STRUCTURE_REPEAT:
	"Now tap a rule or the new-rule slot: the loop goes round them all.",
	CardCatalogue.STRUCTURE_UNTIL_STUCK:
	"Now tap a rule or the new-rule slot: the loop goes round them all.",
	CardCatalogue.STRUCTURE_OTHERWISE: "Now tap the rule to join to the one above it.",
}
const FIRST_RULE_NOTE := "The first rule has nothing above it to join."
const OTHERWISE_NOTE := "Otherwise joins a rule to the one above it: tap a rule, not the slot."
const NEW_RULE_NOTE := "Choose a card for the new rule, then tap the slot."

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
## In Workshop the card box sits here, beside the rules, its drawer always open.
var _side_tray: VBoxContainer
## In Column the card box's tabs sit here, above the scrolling rules; the drawer floats
## beside the panel (`ADR-0041`).
var _top_tray: VBoxContainer
var _edit_button: Button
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
## The card box (`ADR-0041`): its tabs, help line and undo button, shown only while editing.
var _card_box: CardBox
var _card_help: Label
var _undo_button: IconButton
var _history := EditHistory.new(ProgramConfig.new().undo_limit)
## The card chosen by a tap, waiting for a tap on where it goes: its role
## (`Card.ROLE_*`) and key; empty role for none.
var _held_role := ""
var _held_key := ""
## The rule tapped with no card chosen: it shows its icon buttons. -1 for none.
var _selected := -1
var _new_slot: NewRuleSlot
var _bin: RuleBin
## The loop's bracket: its head above the rules, the frame round them, the count chip
## (Repeat ×N only, `ADR-0041` section 4) and the bin.
var _loop_head: LoopHead
var _loop_buttons := {}
var _count_chip: ValueChip
var _loop_frame: PanelContainer
## The block running now, by number from 1 (`ADR-0044`).
var _running_block := 1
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
	_new_slot = NewRuleSlot.new()
	_new_slot.tapped.connect(tap_new_rule)
	_new_slot.piece_dropped.connect(add_rule_with)
	_new_slot.structure_dropped.connect(put_structure.bind(-1))
	_python = Label.new()
	_python.add_theme_font_size_override("font_size", 15)
	# A long line, such as one ending "# no, then yes: too late", wraps rather than pushing
	# the panel past the screen's edge (U7, play check of 2026-12-19).
	_python.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_python.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_tray = VBoxContainer.new()
	_side_tray.visible = false
	_top_tray = VBoxContainer.new()
	_top_tray.visible = false
	_build_card_box()
	_build_loop_head()
	# The rules scroll when there are more than the column holds (`ADR-0016`).
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_program = VBoxContainer.new()
	_program.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var framed := VBoxContainer.new()
	framed.add_child(_rows)
	framed.add_child(_new_slot)
	_loop_frame.add_child(framed)
	for child in [_loop_head, _loop_frame, _python]:
		_program.add_child(child)
	_scroll.add_child(_program)
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_side_tray)
	body.add_child(_scroll)
	_bin = RuleBin.new()
	_bin.rule_dropped.connect(remove_rule)
	_bin.loop_dropped.connect(_remove_loop)
	for child in [
		header,
		_build_layout_row(),
		_queue_label,
		_note,
		views,
		_code_page_row,
		_top_tray,
		body,
		_bin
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


## While editing, the card box never scrolls with the rules: in Workshop it sits beside
## them with its drawer open, in Column its tabs sit above them and the drawer floats
## beside the panel. Out of edit mode it is hidden and its drawer closed.
func _place_card_box() -> void:
	var beside := _layout == LAYOUT_WORKSHOP and _editing
	var above := _layout == LAYOUT_COLUMN and _editing
	var holder: Container = _side_tray if beside else _top_tray
	if _card_box.get_parent() != holder:
		_card_box.get_parent().remove_child(_card_box)
		holder.add_child(_card_box)
	if _card_help.get_parent() != holder:
		_card_help.get_parent().remove_child(_card_help)
		holder.add_child(_card_help)
		holder.move_child(_card_help, 0)
	if _card_box.is_floating() == beside or not _editing:
		_card_box.set_floating(not beside)
	if not _editing and _card_box.is_drawer_open():
		_card_box.close()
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
	_drop_held()
	_selected = -1
	_count_chip.close_picker()
	_refresh()
	edit_mode_changed.emit(editing)


## Switches rule `index` on or off (keys 1-9 call this).
func toggle_rule(index: int) -> void:
	var rules := _book.get_rules()
	if index >= 0 and index < rules.size():
		_edit(func(): rules[index].enabled = not rules[index].enabled)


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


## Every edit of the program comes through here: refused during a Go, kept for undo when
## it changed something, then shown (`ADR-0041`).
func _edit(change: Callable) -> void:
	if _blocked():
		return
	var before := _book.copy()
	change.call()
	if _book.same_as(before):
		_refresh()
		return
	_history.remember(before)
	_changed()


## Takes back the last edit (the curved arrow, Ctrl+Z). Nothing happens during a Go or with
## nothing to undo.
func undo() -> void:
	if _blocked() or not _history.can_undo():
		return
	_book.restore(_history.undo())
	_selected = -1
	# An open picker would still mark the undone count (push review, 2026-12-19).
	_count_chip.close_picker()
	_changed()


func can_undo() -> bool:
	return _history.can_undo()


## The most edits undo keeps (`config/program.tres`); the game sets it from its config.
func set_undo_limit(limit: int) -> void:
	_history = EditHistory.new(limit)


func set_condition(index: int, condition: String) -> void:
	_edit(func(): _book.get_rules()[index].condition = condition)


func set_action(index: int, action: String) -> void:
	_edit(func(): _book.get_rules()[index].action = action)


## Adds a switched-on walker rule at the bottom, ready to be changed. Kept for the play
## checks' setups; the editor itself starts rules from a card (`add_rule_with`).
func add_rule() -> void:
	_edit(func(): _book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY)))


## Starts a rule from one card: a When card fills its condition, a Do card its action; the
## other half is "?" until she fills it (`ADR-0041`).
func add_rule_with(piece_kind: String, key: String) -> void:
	var rule := (
		Rule.new(key, Rule.EMPTY)
		if piece_kind == RulePiece.KIND_CONDITION
		else Rule.new(Rule.EMPTY, key)
	)
	_edit(func(): _book.add(rule))


func remove_rule(index: int) -> void:
	# A refused edit must not change the selection either (push review, 2026-12-19).
	if _blocked():
		return
	_selected = -1
	_edit(func(): _book.remove_at(index))


func move_rule(index: int, step: int) -> void:
	if _blocked():
		return
	if _selected == index:
		_selected = clampi(index + step, 0, _book.size() - 1)
	_edit(func(): _book.move(index, step))


## Puts the Repeat card round the program with count `count` (0 takes it away).
func set_repeat(count: int) -> void:
	_edit(func(): _book.set_repeat(count))


## Switches rule `index`'s "otherwise" on or off (`ADR-0025`).
func set_otherwise(index: int, on: bool) -> void:
	_edit(func(): _book.get_rules()[index].otherwise = on)


## Puts the "repeat until stuck" card round the program, or takes it away (`ADR-0024`).
func set_until_stuck(on: bool) -> void:
	_edit(func(): _book.set_until_stuck(on))


## Puts a Repeat & join card in the program (`design/rule-editor.md`, section 2): a loop
## wraps the whole list wherever it lands and swaps a loop of the other kind; "otherwise"
## joins rule `index` to the rule above, never the first.
##
## Args:
##     key: The card, a `CardCatalogue.STRUCTURE_*`.
##     index: The rule it was put on; -1 for the "+ new rule" slot or the loop's head.
func put_structure(key: String, index: int) -> void:
	match key:
		CardCatalogue.STRUCTURE_REPEAT:
			if _book.get_repeat() == 0:
				set_repeat(RuleBook.REPEAT_MIN)
		CardCatalogue.STRUCTURE_UNTIL_STUCK:
			set_until_stuck(true)
		CardCatalogue.STRUCTURE_OTHERWISE:
			if index <= 0:
				set_note(FIRST_RULE_NOTE)
			else:
				set_otherwise(index, true)


## The − and + on the loop's head.
func change_repeat(step: int) -> void:
	if _book.get_repeat() > 0:
		set_repeat(_book.get_repeat() + step)


## Shows which pass of a Repeat run is playing, as the passes left after it; 0 clears it.
func show_pass(pass_number: int, of: int) -> void:
	_pass = pass_number
	_passes = of
	_refresh_repeat()


## The loop's head as she reads it, or "" when there is no loop.
func get_repeat_text() -> String:
	return _loop_head.label.text if _loop_head.visible else ""


## Moves a rule to another place: a rule dragged onto another (`ADR-0023`).
func move_rule_to(from_index: int, to_index: int) -> void:
	if _blocked():
		return
	_selected = -1
	_edit(func(): _book.move_to(from_index, to_index))


## Puts a When or Do card into rule `index`: a condition piece replaces its condition, an
## action piece its action. Dragging and tapping both end here (`ADR-0023`).
func put_piece(index: int, piece_kind: String, key: String) -> void:
	if piece_kind == RulePiece.KIND_CONDITION:
		set_condition(index, key)
	else:
		set_action(index, key)


## A tap on a When or Do card: `hold_card` with its role.
func hold_piece(piece_kind: String, key: String) -> void:
	hold_card(Card.ROLE_WHEN if piece_kind == RulePiece.KIND_CONDITION else Card.ROLE_DO, key)


## A tap on a card in the drawer chooses it; a second tap puts it back, and a tap on another
## card chooses that one instead.
func hold_card(role: String, key: String) -> void:
	if _held_role == role and _held_key == key:
		_drop_held()
	else:
		_held_role = role
		_held_key = key
		_selected = -1
		set_note(HELD_NOTES.get(key, HELD_NOTE))
	_refresh()


## The chosen card as [piece kind, key] ("structure" for a Repeat & join card), or an empty
## array for none.
func get_held() -> Array[String]:
	if _held_role == "":
		return [] as Array[String]
	var kind := "structure"
	if _held_role == Card.ROLE_WHEN:
		kind = RulePiece.KIND_CONDITION
	elif _held_role == Card.ROLE_DO:
		kind = RulePiece.KIND_ACTION
	var held: Array[String] = [kind, _held_key]
	return held


func _drop_held() -> void:
	if _held_role != "":
		set_note("")
	_held_role = ""
	_held_key = ""


## A tap on rule `index`: with a card chosen, the card goes there and is put back; with
## none, the rule is selected, or let go if it was.
func tap_rule(index: int) -> void:
	var held := get_held()
	if held.is_empty():
		_selected = -1 if _selected == index else index
		_refresh()
		return
	_drop_held()
	if held[0] == "structure":
		put_structure(held[1], index)
	else:
		put_piece(index, held[0], held[1])
	_refresh()


## A tap on the "+ new rule" slot: a chosen When or Do card starts a rule, a chosen loop
## wraps the program; with no card chosen, the When drawer opens.
func tap_new_rule() -> void:
	var held := get_held()
	if held.is_empty():
		_card_box.open(Card.ROLE_WHEN)
		set_note(NEW_RULE_NOTE)
		return
	if held[1] == CardCatalogue.STRUCTURE_OTHERWISE:
		set_note(OTHERWISE_NOTE)
		return
	_drop_held()
	if held[0] == "structure":
		put_structure(held[1], -1)
	else:
		add_rule_with(held[0], held[1])
	_refresh()


## A tap on the loop's head with a loop card chosen swaps the loop.
func _tap_loop_head() -> void:
	var held := get_held()
	if held.is_empty() or not NewRuleSlot.LOOPS.has(held[1]):
		return
	_drop_held()
	put_structure(held[1], -1)
	_refresh()


## The rule showing its icon buttons, or -1.
func get_selected() -> int:
	return _selected


## Esc when no Go plays (`design/rule-editor.md`, section 1): closes an open picker, else puts
## back a chosen card, else closes a floating drawer. Returns whether Esc had something to do here.
func handle_escape() -> bool:
	if not _editing:
		return false
	if _count_chip.is_picker_open():
		_count_chip.close_picker()
		return true
	if _held_role != "":
		_drop_held()
		_refresh()
		return true
	if _card_box.is_drawer_open() and _card_box.is_floating():
		_card_box.close()
		return true
	return false


func get_card_box() -> CardBox:
	return _card_box


## Marks these cards "new" on their tabs and in their drawers (`ADR-0041` section 5).
func set_new_cards(keys: Array[String]) -> void:
	_card_box.set_new_cards(keys)


func get_new_rule_slot() -> NewRuleSlot:
	return _new_slot


func get_bin() -> RuleBin:
	return _bin


func get_undo_button() -> IconButton:
	return _undo_button


## The loop head's buttons by icon (`IconButton.ICON_BIN`).
func get_loop_button(icon: String) -> IconButton:
	return _loop_buttons[icon]


## The Repeat count's chip on the loop's head.
func get_count_chip() -> ValueChip:
	return _count_chip


## The counts the Repeat card offers: `RuleBook.REPEAT_MIN` to `REPEAT_MAX`.
func _repeat_values() -> Array[int]:
	var values: Array[int] = []
	for count in range(RuleBook.REPEAT_MIN, RuleBook.REPEAT_MAX + 1):
		values.append(count)
	return values


## Ctrl+Z while editing.
func _unhandled_key_input(event: InputEvent) -> void:
	if (
		_editing
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode == KEY_Z
		and event.ctrl_pressed
	):
		undo()
		get_viewport().set_input_as_handled()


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
	_card_box.visible = _editing
	_card_help.visible = _editing
	_card_box.set_view(_view)
	# While a card is chosen the others fade, so the choice shows without colour.
	_card_box.set_held(_held_key)
	_undo_button.disabled = not _history.can_undo()
	_undo_button.set_word_shown(_view == RuleCard.VIEW_WORDS)
	_new_slot.visible = _editing
	_new_slot.hinted = (
		_held_role in [Card.ROLE_WHEN, Card.ROLE_DO] or NewRuleSlot.LOOPS.has(_held_key)
	)
	_refresh_repeat()
	_place_card_box()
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
	var loop_notes := {} if _loop_note() == "" else {_running_block: _loop_note()}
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
	var switch := CheckBox.new()
	switch.focus_mode = Control.FOCUS_NONE
	switch.button_pressed = rule.enabled
	switch.text = str(index + 1)
	switch.toggled.connect(func(_on: bool): toggle_rule(index))
	var card := RuleCard.new(rule)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.in_chain = _book.continues_chain(index)
	card.set_view(_view)
	card.set_check(_check_for(index, rule), _pointer == index + 1)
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
	switch.custom_minimum_size = Vector2(IconButton.MIN_SIDE, IconButton.MIN_SIDE)
	switch.toggled.connect(func(_on: bool): toggle_rule(index))
	var card := EditRuleCard.new(rule, index)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.in_chain = _book.continues_chain(index)
	# A Go can run from the editor; its checks show here too (push review, 2026-12-08).
	card.set_check(_check_for(index, rule), _pointer == index + 1 or _selected == index)
	card.set_view(_view if _view != "code" else RuleCard.VIEW_PICTURES)
	# In the Code view each card shows its code side (the owner's play, 2026-12-08).
	if _view == "code" and rule.is_finished():
		card.flip()
	var held := get_held()
	if not held.is_empty():
		# The same data a drag of that card carries (`RulePiece.drag_data`).
		var data := {"structure": held[1]}
		if held[0] != "structure":
			var half := (
				RuleCard.HALF_WHEN if held[0] == RulePiece.KIND_CONDITION else RuleCard.HALF_DO
			)
			data = {"piece_kind": held[0], "key": held[1], "half": half}
		card.hint_half = (
			EditRuleCard.hint_for(data) if card._can_drop_data(Vector2.ZERO, data) else ""
		)
	card.tapped.connect(tap_rule.bind(index))
	card.piece_dropped.connect(put_piece)
	card.rule_dropped.connect(move_rule_to)
	card.structure_dropped.connect(func(at: int, key: String): put_structure(key, at))
	row.add_child(switch)
	row.add_child(card)
	box.add_child(row)
	if index == _selected:
		box.add_child(_selected_bar(index, rule))
	return box


## The selected rule's icon buttons: up, down, unjoin (for an "otherwise"), the bin.
func _selected_bar(index: int, rule: Rule) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_END
	var specs := [[IconButton.ICON_UP, move_rule.bind(index, -1), index > 0]]
	specs.append([IconButton.ICON_DOWN, move_rule.bind(index, 1), index < _book.size() - 1])
	if rule.otherwise:
		specs.append([IconButton.ICON_UNJOIN, set_otherwise.bind(index, false), true])
	specs.append([IconButton.ICON_BIN, remove_rule.bind(index), true])
	for spec in specs:
		var button := IconButton.new(spec[0])
		button.disabled = not spec[2]
		button.set_word_shown(_view == RuleCard.VIEW_WORDS)
		button.pressed.connect(spec[1])
		bar.add_child(button)
	return bar


## What a rule's card shows: the last Go's check, or "not finished" for a switched-on rule
## with an empty half, which a Go never checks (`ADR-0041`).
func _check_for(index: int, rule: Rule) -> String:
	if rule.enabled and not rule.is_finished():
		return RuleCard.CHECK_UNFINISHED
	return get_check(index + 1)


## The loop's head, its buttons and its frame, as the book and the run stand.
func _refresh_repeat() -> void:
	var count := _book.get_repeat() if _book != null else 0
	var until := _book != null and _book.is_until_stuck()
	var looped := count > 0 or until
	_loop_head.visible = looped and not (_view == "code" and not _editing)
	_loop_head.editing = _editing
	var bin: IconButton = _loop_buttons[IconButton.ICON_BIN]
	bin.visible = _editing
	bin.set_word_shown(_view == RuleCard.VIEW_WORDS)
	# Until stuck has no count to change: only the bin.
	_count_chip.visible = _editing and count > 0
	if count > 0:
		_count_chip.set_values(_repeat_values(), count)
	else:
		_count_chip.close_picker()
	# While editing the count is on the chip, so the words leave it out.
	var text := "Repeat ×%d" % count if count > 0 else "Repeat until stuck"
	if _editing and count > 0:
		text = "Repeat"
	if _loop_note() != "":
		text += "   " + _loop_note()
	_loop_head.label.text = text
	if _book != null:
		_python.text = _python_text()
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	# The frame holds the cards; the Code view shows the loop as text instead.
	if looped and _loop_head.visible:
		# A bracket: a heavy bar down the left and a foot, open on the right, like the
		# body of a Python loop. Shape, not colour.
		frame.border_width_left = 6
		frame.border_width_bottom = 4
		frame.border_width_top = 2
		frame.border_color = RuleCard.PAPER.darkened(0.2)
		frame.corner_radius_bottom_left = 8
		frame.content_margin_left = 14
		frame.content_margin_top = 6
		frame.content_margin_bottom = 8
		frame.content_margin_right = 2
	_loop_frame.add_theme_stylebox_override("panel", frame)


## How many passes of a running Repeat come after the one playing: it counts down to 0
## (`design/research-notes.md`, repeat made visible). Empty when none runs.
## Block `number` (from 1) of the program starts running (`ADR-0044`): the loop note in the
## Code view goes on its loop line.
func show_block(number: int) -> void:
	_running_block = number


func _loop_note() -> String:
	if _pass == 0:
		return ""
	if _passes == 0:
		# Repeat until stuck has no end to count down to: it counts the rounds.
		return "round %d" % _pass
	return "left: %d" % (_passes - _pass)


func _build_loop_head() -> void:
	_loop_head = LoopHead.new()
	_loop_head.tapped.connect(_tap_loop_head)
	_loop_head.structure_dropped.connect(put_structure.bind(-1))
	_count_chip = ValueChip.new("×")
	_count_chip.value_picked.connect(set_repeat)
	_loop_head.add_child(_count_chip)
	var bin := IconButton.new(IconButton.ICON_BIN)
	bin.pressed.connect(_remove_loop)
	_loop_head.add_child(bin)
	_loop_buttons[IconButton.ICON_BIN] = bin
	_loop_frame = PanelContainer.new()


## The card box, its help line, and the undo button at the end of its tabs.
func _build_card_box() -> void:
	_card_box = CardBox.new()
	_card_box.visible = false
	_card_box.card_tapped.connect(hold_card)
	_card_box.cards_seen.connect(func(keys: Array[String]): cards_seen.emit(keys))
	_undo_button = IconButton.new(IconButton.ICON_UNDO)
	_undo_button.pressed.connect(undo)
	_card_box.tab_row.add_child(_undo_button)
	_card_help = Label.new()
	_card_help.text = CARD_HELP
	_card_help.autowrap_mode = TextServer.AUTOWRAP_WORD
	_card_help.add_theme_font_size_override("font_size", 14)
	_card_help.visible = false
	_top_tray.add_child(_card_help)
	_top_tray.add_child(_card_box)


## The bin on the loop's head: takes away whichever loop card is there.
func _remove_loop() -> void:
	if _book.is_until_stuck():
		set_until_stuck(false)
	else:
		set_repeat(0)


## The pieces in the open drawer, in order.
func get_pieces() -> Array[Control]:
	return _card_box.get_pieces()
