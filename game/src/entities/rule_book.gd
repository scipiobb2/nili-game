extends RefCounted
class_name RuleBook
## The hero's program (experiments E2 and E3): blocks of rules, one after another
## (`ADR-0043`). Each block runs once, N times, or until stuck (`RuleBlock`). Rules are
## numbered from 1 down the whole program, across blocks, so keys 1 to 9, the run events and
## the Code view keep one number per rule (`ADR-0044`). Index arguments count from 0 the
## same way. There is always at least one block.

## The first line of a one-block program as Python.
const PYTHON_HEADER := "# Go runs these once, top to bottom."
const PYTHON_REPEAT_HEADER := "# Go runs this loop once."
## The first line of a program of two or more blocks, and each block's comment.
const PYTHON_BLOCKS_HEADER := "# Go runs these blocks in order, top to bottom."
const BLOCK_NOTE := "# block %d: %s"
const EMPTY_BLOCK_WORD := "empty"
## A switched-on rule with an empty half, in the program's code (`ADR-0041`).
const UNFINISHED_NOTE := "# rule %d: not finished"
## The program's code when nothing can run: every switch off, or none finished.
const NO_RULES_ON_NOTE := "# (no rules on: the hero waits for you)"
const NO_RULE_CAN_RUN_NOTE := "# (no rule can run yet: the hero waits for you)"
const INDENT := "    "

## The smallest and largest count "Repeat N times" offers (`ADR-0021`).
const REPEAT_MIN := RuleBlock.REPEAT_MIN
const REPEAT_MAX := RuleBlock.REPEAT_MAX

var _blocks: Array[RuleBlock] = [RuleBlock.new()]
## The id of the saved program this one came from, or "" (`ADR-0044` point 15). It travels
## with the program through undo, so undoing a load puts back where the program came from.
var saved_id := ""


## The three rules of experiment E3: chalk it, take it, turn back. Run as plain `if`s this
## order no longer seals a dead branch (`ADR-0014`); finding a rule order that does is the
## first puzzle (`design/curriculum.md`). All start switched off, so a new game plays by
## hand (E1).
static func starter() -> RuleBook:
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE, false))
	book.add(Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY, false))
	book.add(Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK, false))
	return book


## The rules in order, across every block. The list is a copy; the rules themselves are
## shared, so the panel can switch them.
func get_rules() -> Array[Rule]:
	var rules: Array[Rule] = []
	for block in _blocks:
		rules.append_array(block.rules)
	return rules


## The blocks in order. The list is a copy; the blocks are shared, so read them, and change
## them only through this book.
func get_blocks() -> Array[RuleBlock]:
	return _blocks.duplicate()


func block_count() -> int:
	return _blocks.size()


## The block (from 0) that holds rule `index`, or -1 when there is no such rule.
func block_of(index: int) -> int:
	var first := 0
	for block_index in _blocks.size():
		var size := _blocks[block_index].rules.size()
		if index >= first and index < first + size:
			return block_index
		first += size
	return -1


## The index of block `block_index`'s first rule in the whole program; for an empty block,
## where its first rule would go.
func first_index_of_block(block_index: int) -> int:
	var first := 0
	for earlier in mini(block_index, _blocks.size()):
		first += _blocks[earlier].rules.size()
	return first


## The rules a Go runs: switched on and finished (`ADR-0041`).
func get_enabled_rules() -> Array[Rule]:
	var enabled: Array[Rule] = []
	for rule in get_rules():
		if rule.runs():
			enabled.append(rule)
	return enabled


func has_enabled_rules() -> bool:
	return not get_enabled_rules().is_empty()


## Whether any rule's switch is on, whether or not it can run.
func has_switched_on_rules() -> bool:
	for rule in get_rules():
		if rule.enabled:
			return true
	return false


## The number (from 1) of the first switched-on rule that cannot run because a half is
## empty, or 0 for none (`ADR-0041`).
func first_unfinished() -> int:
	var rules := get_rules()
	for index in rules.size():
		if rules[index].enabled and not rules[index].is_finished():
			return index + 1
	return 0


## Adds `rule` at the end of the last block.
func add(rule: Rule) -> void:
	_blocks[-1].rules.append(rule)


## Adds `rule` at the end of block `block_index`.
func add_to_block(block_index: int, rule: Rule) -> void:
	if block_index < 0 or block_index >= _blocks.size():
		return
	_blocks[block_index].rules.append(rule)


func remove_at(index: int) -> void:
	var place := _place_of(index)
	if place.x < 0:
		return
	_blocks[place.x].rules.remove_at(place.y)


## Moves a rule up (-1) or down (+1). At a block's edge it crosses into the next block
## instead (`ADR-0044`): the first rule of block 2 moved up ends block 1. Nothing happens
## past either end of the program.
func move(index: int, step: int) -> void:
	var place := _place_of(index)
	if place.x < 0 or absi(step) != 1:
		return
	var rules := _blocks[place.x].rules
	var target := place.y + step
	if target >= 0 and target < rules.size():
		var rule := rules[place.y]
		rules[place.y] = rules[target]
		rules[target] = rule
		return
	var next_block := place.x + step
	if next_block < 0 or next_block >= _blocks.size():
		return
	var moving := rules[place.y]
	rules.remove_at(place.y)
	if step < 0:
		_blocks[next_block].rules.append(moving)
	else:
		_blocks[next_block].rules.insert(0, moving)


## Moves the rule at `from_index` so it ends at `to_index`, the others closing up behind
## it (a rule dragged onto another, `ADR-0023`). It lands in the block of the rule it was
## dropped on. Out-of-range indexes change nothing.
func move_to(from_index: int, to_index: int) -> void:
	var from_place := _place_of(from_index)
	var to_place := _place_of(to_index)
	if from_place.x < 0 or to_place.x < 0 or from_index == to_index:
		return
	var moving := _blocks[from_place.x].rules[from_place.y]
	var target := _blocks[to_place.x].rules[to_place.y]
	_blocks[from_place.x].rules.remove_at(from_place.y)
	var landing := _blocks[to_place.x].rules
	var at := landing.find(target)
	landing.insert(at + 1 if from_index < to_index else at, moving)


## Moves rule `index` to the end of block `block_index` ("Move to block", `ADR-0044`).
func move_to_block(index: int, block_index: int) -> void:
	var place := _place_of(index)
	if place.x < 0 or block_index < 0 or block_index >= _blocks.size():
		return
	var moving := _blocks[place.x].rules[place.y]
	_blocks[place.x].rules.remove_at(place.y)
	_blocks[block_index].rules.append(moving)


## Adds an empty block at the end that runs once, and returns its index.
func add_block() -> int:
	_blocks.append(RuleBlock.new())
	return _blocks.size() - 1


## Removes block `block_index` with its rules (`ADR-0044`). The last block left is emptied
## and runs once instead, so the program always has a block.
func remove_block(block_index: int) -> void:
	if block_index < 0 or block_index >= _blocks.size():
		return
	if _blocks.size() == 1:
		_blocks[0] = RuleBlock.new()
		return
	_blocks.remove_at(block_index)


## Moves block `block_index` up (-1) or down (+1) with its rules.
func move_block(block_index: int, step: int) -> void:
	var target := block_index + step
	if block_index < 0 or block_index >= _blocks.size() or target < 0 or target >= _blocks.size():
		return
	var block := _blocks[block_index]
	_blocks[block_index] = _blocks[target]
	_blocks[target] = block


## Sets how block `block_index` runs (`RuleBlock.set_runs`).
func set_block_runs(block_index: int, how: String, times: int = 0) -> void:
	if block_index < 0 or block_index >= _blocks.size():
		return
	_blocks[block_index].set_runs(how, times)


## Puts the Repeat card round the first block with count `count`, clamped to the card's
## range; 0 takes the card away. Kept for the column's loop bracket, which edits a program
## of one block (`ADR-0021`).
func set_repeat(count: int) -> void:
	_blocks[0].set_runs(RuleBlock.RUNS_TIMES, count)


## Puts "repeat until stuck" round the first block, or takes it away.
func set_until_stuck(on: bool) -> void:
	if on:
		_blocks[0].set_runs(RuleBlock.RUNS_UNTIL_STUCK)
	elif _blocks[0].runs == RuleBlock.RUNS_UNTIL_STUCK:
		_blocks[0].set_runs(RuleBlock.RUNS_ONCE)


## Whether the first block repeats until stuck.
func is_until_stuck() -> bool:
	return _blocks[0].runs == RuleBlock.RUNS_UNTIL_STUCK


## The first block's N, or 0 when it does not repeat N times.
func get_repeat() -> int:
	return _blocks[0].count


## Whether rule `index` joins the chain of the rules above it (`ADR-0025`): its
## "otherwise" switch is on and a rule that runs comes before it in the same block
## (`ADR-0043`). The first rule that runs in a block always starts a chain, so no block
## begins with `elif`.
func continues_chain(index: int) -> bool:
	var place := _place_of(index)
	if place.x < 0:
		return false
	var rules := _blocks[place.x].rules
	if not rules[place.y].otherwise or not rules[place.y].runs():
		return false
	for earlier in place.y:
		if rules[earlier].runs():
			return true
	return false


## How many rules the whole program has.
func size() -> int:
	return get_rules().size()


## A copy that shares nothing with this book, for the editor's undo (`ADR-0041`).
func copy() -> RuleBook:
	var book := RuleBook.new()
	book.restore(self)
	return book


## Makes this book the same as `other`, in place: the game, the panel and the hero all hold
## this one book, so undo must change it rather than replace it.
func restore(other: RuleBook) -> void:
	_blocks.clear()
	for block in other._blocks:
		_blocks.append(block.duplicate_block())
	saved_id = other.saved_id


## Whether this book holds the same program as `other`: blocks, rules, switches, chains,
## and where it came from.
func same_as(other: RuleBook) -> bool:
	if _blocks.size() != other._blocks.size() or saved_id != other.saved_id:
		return false
	for index in _blocks.size():
		if not _blocks[index].same_as(other._blocks[index]):
			return false
	return true


## The program as Python, the way Go runs it. A switched-on rule with an empty half is a
## comment, `# rule 3: not finished` (`ADR-0041`). A program of one block reads as it did
## before blocks; two or more blocks each open with a comment (`ADR-0044`).
##
## Args:
##     notes: Optional comments to end a rule's `if` line with, by rule number from 1,
##         such as {3: "no"} for "# no" (the pointer of `ADR-0015`).
##     loop_notes: Optional comments for a loop's line, by block number from 1, such as
##         {1: "left: 2"}.
## Returns:
##     The program under a header comment.
func to_python(notes: Dictionary = {}, loop_notes: Dictionary = {}) -> String:
	var lines: Array[String] = []
	if _blocks.size() == 1:
		lines.append(PYTHON_REPEAT_HEADER if _blocks[0].is_loop() else PYTHON_HEADER)
	else:
		lines.append(PYTHON_BLOCKS_HEADER)
	if not has_enabled_rules():
		# Switches on but nothing finished is not "no rules on" (push review, 2026-12-19).
		lines.append(NO_RULE_CAN_RUN_NOTE if has_switched_on_rules() else NO_RULES_ON_NOTE)
	var first := 0
	for block_index in _blocks.size():
		lines.append_array(_block_python(block_index, first, notes, loop_notes))
		first += _blocks[block_index].rules.size()
	return "\n".join(lines)


## One block's lines: its comment (two or more blocks only), its loop line, its rules.
func _block_python(
	block_index: int, first: int, notes: Dictionary, loop_notes: Dictionary
) -> Array[String]:
	var block := _blocks[block_index]
	var lines: Array[String] = []
	var number := block_index + 1
	if _blocks.size() > 1:
		var word := EMPTY_BLOCK_WORD if block.rules.is_empty() else block.describe()
		lines.append(BLOCK_NOTE % [number, word])
	var indent := ""
	if block.is_loop():
		var note: String = loop_notes.get(number, "")
		lines.append(block.python_head() + ("" if note == "" else "  # " + note))
		indent = INDENT
	var runs_any := false
	for offset in block.rules.size():
		var rule := block.rules[offset]
		var index := first + offset
		if not rule.enabled:
			continue
		if not rule.is_finished():
			lines.append(indent + UNFINISHED_NOTE % (index + 1))
			continue
		runs_any = true
		var parts := rule.to_python(continues_chain(index)).split("\n")
		if notes.has(index + 1):
			parts[0] = "%s  # %s" % [parts[0], notes[index + 1]]
		for part in parts:
			lines.append(indent + part)
	if block.is_loop() and not runs_any:
		lines.append(indent + "pass")
	return lines


## Where rule `index` sits: (block, position in the block), or (-1, -1) for no such rule.
func _place_of(index: int) -> Vector2i:
	if index < 0:
		return Vector2i(-1, -1)
	var first := 0
	for block_index in _blocks.size():
		var size := _blocks[block_index].rules.size()
		if index < first + size:
			return Vector2i(block_index, index - first)
		first += size
	return Vector2i(-1, -1)
