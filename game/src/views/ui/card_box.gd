extends VBoxContainer
class_name CardBox
## The card box of the rule editor (`ADR-0041`, `design/rule-editor.md` section 1): a row
## of three tabs, When, Do and Repeat & join, each opening a drawer of its cards in
## sections. In Column the drawer floats beside the panel over the maze and stays open
## until closed; in Workshop it sits beside the rules and is always open. Cards are
## dragged out, or tapped and then placed: the panel decides where.

## A card was tapped: its role (`Card.ROLE_*`) and key.
signal card_tapped(role: String, key: String)
## The drawer opened or closed; `role` is "" when closed.
signal drawer_changed(role: String)

## Narrow enough that the tabs and the drawer fit beside the rules in Workshop; a long
## word wraps to a second line.
const TAB_SIZE := Vector2(76, 52)
const DRAWER_WIDTH := 300.0
## The drawer's frame and margins round its list, top and bottom together.
const DRAWER_PADDING := 24.0
const SECTION_FONT_SIZE := 15
const TAB_FONT_SIZE := 15

var _catalogue := CardCatalogue.new()
var _tabs := {}
## The drawer: a panel of sections; floats in Column (`top_level`), sits in place in
## Workshop.
var _drawer: PanelContainer
var _drawer_list: VBoxContainer
var _open_role := ""
var _floating := true
var _view := RuleCard.VIEW_PICTURES
## The pieces now in the drawer, by key.
var _pieces := {}
var _held_key := ""
## The row of tabs; the undo button sits at its end.
var tab_row: HBoxContainer


func _init() -> void:
	tab_row = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 4)
	var group := ButtonGroup.new()
	group.allow_unpress = true
	for role in Card.ROLES:
		var tab := Button.new()
		tab.text = CardCatalogue.ROLE_WORDS[role]
		tab.toggle_mode = true
		tab.button_group = group
		tab.focus_mode = Control.FOCUS_NONE
		tab.custom_minimum_size = TAB_SIZE
		tab.add_theme_font_size_override("font_size", TAB_FONT_SIZE)
		tab.autowrap_mode = TextServer.AUTOWRAP_WORD
		tab.pressed.connect(_on_tab_pressed.bind(role))
		tab_row.add_child(tab)
		_tabs[role] = tab
	add_child(tab_row)
	_drawer = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.22, 0.22, 0.26)
	style.set_border_width_all(3)
	style.border_color = RuleCard.PAPER
	style.set_content_margin_all(8)
	_drawer.add_theme_stylebox_override("panel", style)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_drawer_list = VBoxContainer.new()
	_drawer_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_drawer_list)
	_drawer.add_child(scroll)
	_drawer.visible = false
	_drawer.top_level = true
	add_child(_drawer)


## In Column the drawer floats beside the panel (`floating`); in Workshop it sits in this
## box under the tabs and is always open.
func set_floating(floating: bool) -> void:
	_floating = floating
	_drawer.top_level = floating
	# In place, the box and its drawer take the height beside the rules.
	var vertical := Control.SIZE_EXPAND_FILL if not floating else Control.SIZE_SHRINK_BEGIN
	_drawer.size_flags_vertical = vertical
	size_flags_vertical = vertical
	if not floating and _open_role == "":
		open(Card.ROLE_WHEN)
	_place_drawer()


func is_floating() -> bool:
	return _floating


## Opens the drawer of `role`, or closes it with "".
func open(role: String) -> void:
	if role == "" and not _floating:
		return
	_open_role = role
	for key in _tabs:
		_tabs[key].set_pressed_no_signal(key == role)
	_fill()
	_drawer.visible = role != ""
	_place_drawer()
	# The new cards have their sizes only after a frame.
	_place_drawer.call_deferred()
	drawer_changed.emit(role)


func close() -> void:
	open("")


func get_open_role() -> String:
	return _open_role


func is_drawer_open() -> bool:
	return _drawer.visible


func get_drawer() -> Control:
	return _drawer


func get_tab(role: String) -> Button:
	return _tabs[role]


func set_view(view: String) -> void:
	_view = view
	for piece in _pieces.values():
		piece.set_view(view)


## Marks the tapped card with the heavy frame and fades the others; "" clears it.
func set_held(key: String) -> void:
	_held_key = key
	for piece_key in _pieces:
		var piece: Control = _pieces[piece_key]
		var chosen: bool = piece_key == key
		piece.set_pointed(chosen)
		piece.modulate.a = 1.0 if key == "" or chosen else 0.35


## The pieces in the open drawer, in order.
func get_pieces() -> Array[Control]:
	var pieces: Array[Control] = []
	for piece in _pieces.values():
		pieces.append(piece)
	return pieces


func get_piece(key: String) -> Control:
	return _pieces.get(key)


func _on_tab_pressed(role: String) -> void:
	open("" if _open_role == role and _floating else role)


## Rebuilds the open drawer: a heading per section, then its cards in a wrapping row.
func _fill() -> void:
	for child in _drawer_list.get_children():
		_drawer_list.remove_child(child)
		child.queue_free()
	_pieces.clear()
	if _open_role == "":
		return
	for section in _catalogue.sections_for(_open_role):
		var heading := Label.new()
		heading.text = CardCatalogue.SECTION_WORDS[section]
		heading.add_theme_font_size_override("font_size", SECTION_FONT_SIZE)
		_drawer_list.add_child(heading)
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", 8)
		row.add_theme_constant_override("v_separation", 8)
		for card in _catalogue.for_role(_open_role):
			if card.section != section:
				continue
			var piece := _make_piece(card)
			row.add_child(piece)
			_pieces[card.key] = piece
		_drawer_list.add_child(row)
	set_view(_view)
	set_held(_held_key)


func _make_piece(card: Card) -> Control:
	var piece: Control
	match card.role:
		Card.ROLE_WHEN:
			piece = RulePiece.new(RulePiece.KIND_CONDITION, card.key)
		Card.ROLE_DO:
			piece = RulePiece.new(RulePiece.KIND_ACTION, card.key)
		_:
			piece = StructurePiece.new(card.key)
	piece.tapped.connect(func(): card_tapped.emit(card.role, card.key))
	return piece


## Floating, the drawer stands to the left of the panel, top to bottom of it.
func _place_drawer() -> void:
	if not _floating or not is_inside_tree():
		return
	var panel := get_parent_control()
	while panel != null and not panel is PanelContainer:
		panel = panel.get_parent_control()
	if panel == null:
		return
	var rect := panel.get_global_rect()
	_drawer.global_position = Vector2(rect.position.x - DRAWER_WIDTH - 8, rect.position.y)
	# As tall as its cards, never taller than the panel: it covers no more of the maze than
	# it needs, and scrolls when the cards do not fit.
	var content := _drawer_list.get_combined_minimum_size().y + DRAWER_PADDING
	_drawer.size = Vector2(DRAWER_WIDTH, minf(content, rect.size.y))


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_ENTER_TREE:
		_place_drawer.call_deferred()
