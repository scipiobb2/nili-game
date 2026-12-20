extends RefCounted
class_name ProgramEditor
## What the editor screen does to the program (`design/rule-editor.md`, The editor screen;
## `ADR-0043`, `ADR-0044`), apart from how it is drawn: what is selected, which card is being
## looked at, and every edit, each undoable. The screen only draws this state and passes on
## taps and drops, so tests check the behaviour without a window.
##
## At most one thing is selected: a rule's When half, its Do half, a whole rule, a block's
## head, or a block's "+ new rule" slot. A tap on a card first shows it; a second tap puts
## it in. A drop puts it in at once.

## Emitted after every edit that changed the program, undo and a load included.
signal program_changed
## Emitted when another program replaces this one as a whole: a load or an undo.
signal program_replaced

const SELECT_NONE := "none"
const SELECT_WHEN := "when"
const SELECT_DO := "do"
const SELECT_RULE := "rule"
const SELECT_BLOCK := "block"
const SELECT_SLOT := "slot"

## Notes the screen shows after an edit.
const BLOCK_REMOVED_NOTE := "Block %d and its %d rules are gone. Undo brings them back."
const BLOCK_EMPTIED_NOTE := "The last block is emptied instead of removed. Undo brings it back."
const FIRST_IN_BLOCK_NOTE := "The first rule of a block has nothing above it to join."
const LOADED_NOTE := "Loaded. Undo brings back the program you had."

var _book: RuleBook
var _history: EditHistory
var _catalogue: CardCatalogue
## The selection: its kind, and the rule index (When, Do, rule) or block index (block,
## slot) it is on; -1 with nothing selected.
var _kind := SELECT_NONE
var _index := -1
## The card shown in the explanation box, or "" when the box is closed.
var _looking_at := ""
var _note := ""
## True while a Go plays back: every edit is refused (`RulePanel.set_locked`).
var _locked := false


func _init(book: RuleBook, history: EditHistory, catalogue: CardCatalogue) -> void:
	_book = book
	_history = history
	_catalogue = catalogue


func get_book() -> RuleBook:
	return _book


func get_selection_kind() -> String:
	return _kind


func get_selection_index() -> int:
	return _index


func is_selected(kind: String, index: int) -> bool:
	return _kind == kind and _index == index


func get_looking_at() -> String:
	return _looking_at


## The last note for the screen, such as what removing a block did; "" for none.
func get_note() -> String:
	return _note


func set_locked(locked: bool) -> void:
	_locked = locked


func is_locked() -> bool:
	return _locked


## The role of the cards the choices show: When for a When half or a slot, Do for a Do
## half, "" for anything else (`ADR-0044`: only what fits).
func choice_role() -> String:
	match _kind:
		SELECT_WHEN, SELECT_SLOT:
			return Card.ROLE_WHEN
		SELECT_DO:
			return Card.ROLE_DO
	return ""


## The cards that fit the selection, in drawer order.
func choices() -> Array[Card]:
	var role := choice_role()
	if role == "":
		return []
	return _catalogue.for_role(role)


## Selects `kind` at `index`; selecting what is already selected lets it go. Any selection
## closes the explanation box.
func select(kind: String, index: int) -> void:
	_note = ""
	_looking_at = ""
	if kind == SELECT_NONE or is_selected(kind, index):
		_kind = SELECT_NONE
		_index = -1
		return
	_kind = kind
	_index = index


func let_go() -> void:
	select(SELECT_NONE, -1)


## Esc's editor jobs, one per press: close the explanation box, else let go of the
## selection (`design/rule-editor.md`, Esc on the editor screen).
##
## Returns:
##     Whether Esc did something here.
func escape() -> bool:
	if _looking_at != "":
		_looking_at = ""
		return true
	if _kind != SELECT_NONE:
		let_go()
		return true
	return false


## A tap on card `key` among the choices: the first shows it, a second on the same card
## puts it in (`ADR-0044` point 1).
##
## Returns:
##     Whether the card went in.
func tap_card(key: String) -> bool:
	if _looking_at == key:
		return put_in()
	if not _catalogue.has(key) or not _fits(key):
		return false
	_looking_at = key
	return false


## Puts the card being looked at into the selection ("Put it in").
func put_in() -> bool:
	if _looking_at == "":
		return false
	var key := _looking_at
	_looking_at = ""
	if _kind == SELECT_SLOT:
		return drop_on_slot(key, _index)
	return _place(key, _index)


## A card dropped on rule `index`: the card's role picks the half (`ADR-0023`).
func drop_on_rule(key: String, index: int) -> bool:
	_looking_at = ""
	return _place(key, index)


## A card dropped on block `block_index`'s "+ new rule" slot: it starts a rule there,
## switched on, the other half "?" and selected next.
func drop_on_slot(key: String, block_index: int) -> bool:
	_looking_at = ""
	if not _catalogue.has(key):
		return false
	var card := _catalogue.card(key)
	if card.role == Card.ROLE_STRUCTURE or block_index < 0 or block_index >= _book.block_count():
		return false
	var rule := (
		Rule.new(key, Rule.EMPTY) if card.role == Card.ROLE_WHEN else Rule.new(Rule.EMPTY, key)
	)
	var changed := _edit(func(): _book.add_to_block(block_index, rule))
	if changed:
		var index := _index_of(rule)
		select(SELECT_DO if card.role == Card.ROLE_WHEN else SELECT_WHEN, index)
	return changed


## Switches rule `index` on or off.
func toggle(index: int) -> bool:
	if index < 0 or index >= _book.size():
		return false
	var rule := _book.get_rules()[index]
	return _edit(func(): rule.enabled = not rule.enabled)


## Joins rule `index` to the rule above it ("otherwise"), or unjoins it. The first rule
## of a block cannot be joined: the note says why.
func set_otherwise(index: int, on: bool) -> bool:
	if index < 0 or index >= _book.size():
		return false
	if on and index == _book.first_index_of_block(_book.block_of(index)):
		_note = FIRST_IN_BLOCK_NOTE
		return false
	var rule := _book.get_rules()[index]
	return _edit(func(): rule.otherwise = on)


## Moves rule `index` up (-1) or down (+1), across block edges; the selection follows it.
func move_rule(index: int, step: int) -> bool:
	return _moving(index, func(): _book.move(index, step))


## Moves rule `from_index` to end at `to_index` (a rule dragged onto another).
func drag_rule(from_index: int, to_index: int) -> bool:
	return _moving(from_index, func(): _book.move_to(from_index, to_index))


## Moves rule `index` to the end of block `block_index`.
func move_rule_to_block(index: int, block_index: int) -> bool:
	return _moving(index, func(): _book.move_to_block(index, block_index))


func remove_rule(index: int) -> bool:
	if index < 0 or index >= _book.size():
		return false
	var changed := _edit(func(): _book.remove_at(index))
	if changed:
		let_go()
	return changed


## Adds an empty block at the end that runs once, and selects its head.
func add_block() -> bool:
	var changed := _edit(func(): _book.add_block())
	if changed:
		select(SELECT_BLOCK, _book.block_count() - 1)
	return changed


## Removes block `block_index` with its rules; the last block is emptied instead. The note
## says what went, and that undo brings it back (`ADR-0044` point 7).
func remove_block(block_index: int) -> bool:
	if block_index < 0 or block_index >= _book.block_count():
		return false
	var only := _book.block_count() == 1
	var rules := _book.get_blocks()[block_index].rules.size()
	var changed := _edit(func(): _book.remove_block(block_index))
	if changed:
		let_go()
		_note = BLOCK_EMPTIED_NOTE if only else BLOCK_REMOVED_NOTE % [block_index + 1, rules]
	return changed


## Moves block `block_index` up (-1) or down (+1); the selection follows it.
func move_block(block_index: int, step: int) -> bool:
	var target := block_index + step
	var changed := _edit(func(): _book.move_block(block_index, step))
	if changed and is_selected(SELECT_BLOCK, block_index):
		_index = target
	return changed


## Sets how block `block_index` runs; "Repeat N times" starts at 2 (section 4).
func set_block_runs(block_index: int, how: String, times: int = RuleBlock.REPEAT_MIN) -> bool:
	if block_index < 0 or block_index >= _book.block_count():
		return false
	return _edit(func(): _book.set_block_runs(block_index, how, times))


## Replaces the program with `loaded` (a saved program); undo brings the old one back.
func load_program(loaded: RuleBook) -> bool:
	var changed := _edit(func(): _book.restore(loaded))
	if changed:
		let_go()
		_note = LOADED_NOTE
		program_replaced.emit()
	return changed


## Records that the program now comes from saved program `id` ("" for none, after its file
## was removed). Not a program edit, so not undone; announced, so the current file keeps it.
func mark_saved(id: String) -> void:
	_book.saved_id = id
	program_changed.emit()


## Takes back the last edit. Nothing happens during a Go or with nothing to undo.
func undo() -> bool:
	if _locked or not _history.can_undo():
		return false
	_book.restore(_history.undo())
	let_go()
	program_replaced.emit()
	program_changed.emit()
	return true


func can_undo() -> bool:
	return _history.can_undo()


## Puts card `key` into rule `index`'s half of its role. After it goes in, the rule's
## other half is selected when it is empty, else the selection is let go.
func _place(key: String, index: int) -> bool:
	if index < 0 or index >= _book.size() or not _catalogue.has(key):
		return false
	var card := _catalogue.card(key)
	if card.role == Card.ROLE_STRUCTURE:
		return false
	var rule := _book.get_rules()[index]
	var changed := _edit(
		func():
			if card.role == Card.ROLE_WHEN:
				rule.condition = key
			else:
				rule.action = key
	)
	if rule.condition == Rule.EMPTY:
		select(SELECT_WHEN, index)
	elif rule.action == Rule.EMPTY:
		select(SELECT_DO, index)
	else:
		_kind = SELECT_NONE
		_index = -1
	return changed


## Whether card `key` fits the selection now.
func _fits(key: String) -> bool:
	var role := choice_role()
	return role != "" and _catalogue.card(key).role == role


## A move of rule `index`; the selection follows the rule when it was selected.
func _moving(index: int, change: Callable) -> bool:
	if index < 0 or index >= _book.size():
		return false
	# The selected rule, whichever rule moves: a move of another rule can shift its number
	# (push review 2026-12-20).
	var selected: Rule = null
	if _kind in [SELECT_RULE, SELECT_WHEN, SELECT_DO] and _index >= 0 and _index < _book.size():
		selected = _book.get_rules()[_index]
	var changed := _edit(change)
	# Even when nothing changed in value (two identical rules swapped), the objects moved.
	if selected != null:
		_index = _index_of(selected)
	return changed


func _index_of(rule: Rule) -> int:
	return _book.get_rules().find(rule)


## Every edit comes through here: refused during a Go, kept for undo when it changed
## something, announced when it did.
func _edit(change: Callable) -> bool:
	if _locked:
		return false
	_note = ""
	var before := _book.copy()
	change.call()
	if before.same_as(_book):
		return false
	_history.remember(before)
	program_changed.emit()
	return true
