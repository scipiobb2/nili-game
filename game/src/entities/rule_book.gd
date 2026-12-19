extends RefCounted
class_name RuleBook
## The hero's rules in order: the player's program (experiments E2 and E3). Edited in the
## rule panel; run once per Go by `ManualPlay`, top to bottom, each as a plain `if`.

## The first line of the program as Python.
const PYTHON_HEADER := "# Go runs these once, top to bottom."
const PYTHON_REPEAT_HEADER := "# Go runs this loop once."
## A switched-on rule with an empty half, in the program's code (`ADR-0041`).
const UNFINISHED_NOTE := "# rule %d: not finished"
## The program's code when nothing can run: every switch off, or none finished.
const NO_RULES_ON_NOTE := "# (no rules on: the hero waits for you)"
const NO_RULE_CAN_RUN_NOTE := "# (no rule can run yet: the hero waits for you)"

## The smallest and largest count the Repeat card offers (`ADR-0021`).
const REPEAT_MIN := 2
const REPEAT_MAX := 20

var _rules: Array[Rule] = []
## The Repeat ×N card around the whole program: N, or 0 when the program has no Repeat.
var _repeat := 0
## The "repeat until stuck" card around the whole program (`ADR-0024`). One loop card at a
## time: setting either takes the other away.
var _until_stuck := false


## The three rules of experiment E3: chalk it, take it, turn back. Run as plain `if`s this
## order no longer seals a dead branch (`ADR-0014`); finding a rule order that does is the
## first puzzle (`design/curriculum.md`). All start switched off, so a new game plays by
## hand (E1).
static func starter() -> RuleBook:
	var book := RuleBook.new()
	book._rules = [
		Rule.new(Rule.CONDITION_LEADS_NOWHERE, Rule.ACTION_CHALK_HERE, false),
		Rule.new(Rule.CONDITION_ONE_WAY_ON, Rule.ACTION_TAKE_THAT_WAY, false),
		Rule.new(Rule.CONDITION_DEAD_END, Rule.ACTION_TURN_BACK, false),
	]
	return book


## The rules in order. The list is a copy; the rules themselves are shared, so the panel
## can switch them.
func get_rules() -> Array[Rule]:
	return _rules.duplicate()


## The rules a Go runs: switched on and finished (`ADR-0041`).
func get_enabled_rules() -> Array[Rule]:
	var enabled: Array[Rule] = []
	for rule in _rules:
		if rule.runs():
			enabled.append(rule)
	return enabled


func has_enabled_rules() -> bool:
	return not get_enabled_rules().is_empty()


## Whether any rule's switch is on, whether or not it can run.
func has_switched_on_rules() -> bool:
	for rule in _rules:
		if rule.enabled:
			return true
	return false


## The number (from 1) of the first switched-on rule that cannot run because a half is
## empty, or 0 for none (`ADR-0041`).
func first_unfinished() -> int:
	for index in _rules.size():
		if _rules[index].enabled and not _rules[index].is_finished():
			return index + 1
	return 0


func add(rule: Rule) -> void:
	_rules.append(rule)


func remove_at(index: int) -> void:
	_rules.remove_at(index)


## Moves a rule up (-1) or down (+1); nothing happens past either end.
func move(index: int, step: int) -> void:
	var target := index + step
	if index < 0 or index >= _rules.size() or target < 0 or target >= _rules.size():
		return
	var rule := _rules[index]
	_rules[index] = _rules[target]
	_rules[target] = rule


## Moves the rule at `from_index` so it ends at `to_index`, the others closing up behind
## it (a rule dragged onto another, `ADR-0023`). Out-of-range indexes change nothing.
func move_to(from_index: int, to_index: int) -> void:
	if from_index < 0 or from_index >= _rules.size() or to_index < 0 or to_index >= _rules.size():
		return
	var rule := _rules[from_index]
	_rules.remove_at(from_index)
	_rules.insert(to_index, rule)


## Puts the Repeat card around the program with count `count`, clamped to the card's range;
## 0 takes the card away.
func set_repeat(count: int) -> void:
	_repeat = 0 if count <= 0 else clampi(count, REPEAT_MIN, REPEAT_MAX)
	if _repeat > 0:
		_until_stuck = false


## Puts the "repeat until stuck" card round the program, or takes it away.
func set_until_stuck(on: bool) -> void:
	_until_stuck = on
	if on:
		_repeat = 0


func is_until_stuck() -> bool:
	return _until_stuck


## The Repeat card's N, or 0 when there is none.
func get_repeat() -> int:
	return _repeat


## How many passes one Go runs: N with a Repeat card, else 1.
func passes_per_go() -> int:
	return maxi(_repeat, 1)


## Whether rule `index` joins the chain of the rules above it (`ADR-0025`): its
## "otherwise" switch is on and a switched-on rule comes before it. The first switched-on
## rule always starts a chain, so the program never begins with `elif`.
func continues_chain(index: int) -> bool:
	if index <= 0 or index >= _rules.size():
		return false
	if not _rules[index].otherwise or not _rules[index].runs():
		return false
	for earlier in index:
		if _rules[earlier].runs():
			return true
	return false


func size() -> int:
	return _rules.size()


## A copy that shares nothing with this book, for the editor's undo (`ADR-0041`).
func copy() -> RuleBook:
	var book := RuleBook.new()
	book.restore(self)
	return book


## Makes this book the same as `other`, in place: the game, the panel and the hero all hold
## this one book, so undo must change it rather than replace it.
func restore(other: RuleBook) -> void:
	_rules.clear()
	for rule in other._rules:
		_rules.append(rule.duplicate_rule())
	_repeat = other._repeat
	_until_stuck = other._until_stuck


## Whether this book holds the same program as `other`: rules, switches, chains and loop.
func same_as(other: RuleBook) -> bool:
	if _rules.size() != other._rules.size():
		return false
	if _repeat != other._repeat or _until_stuck != other._until_stuck:
		return false
	for index in _rules.size():
		var mine := _rules[index]
		var theirs := other._rules[index]
		if (
			mine.condition != theirs.condition
			or mine.action != theirs.action
			or mine.enabled != theirs.enabled
			or mine.otherwise != theirs.otherwise
		):
			return false
	return true


## The switched-on rules as Python, the way Go runs them. A switched-on rule with an empty
## half is a comment, `# rule 3: not finished` (`ADR-0041`).
##
## Args:
##     notes: Optional comments to end a rule's `if` line with, by rule number from 1,
##         such as {3: "no"} for "# no" (the pointer of `ADR-0015`).
##     loop_note: An optional comment for the Repeat card's `for` line, such as "left: 2".
## Returns:
##     The program, one rule per two lines, under a header comment.
func to_python(notes: Dictionary = {}, loop_note: String = "") -> String:
	var looped := _repeat > 0 or _until_stuck
	var lines: Array[String] = [PYTHON_REPEAT_HEADER if looped else PYTHON_HEADER]
	if not has_enabled_rules():
		# Switches on but nothing finished is not "no rules on" (push review, 2026-12-19).
		lines.append(NO_RULE_CAN_RUN_NOTE if has_switched_on_rules() else NO_RULES_ON_NOTE)
	var indent := ""
	if looped:
		var head := "for _ in range(%d):" % _repeat if _repeat > 0 else "while not hero.stuck():"
		lines.append(head + ("" if loop_note == "" else "  # " + loop_note))
		indent = "    "
	for index in _rules.size():
		var rule := _rules[index]
		if not rule.enabled:
			continue
		if not rule.is_finished():
			lines.append(indent + UNFINISHED_NOTE % (index + 1))
			continue
		var parts := rule.to_python(continues_chain(index)).split("\n")
		if notes.has(index + 1):
			parts[0] = "%s  # %s" % [parts[0], notes[index + 1]]
		for part in parts:
			lines.append(indent + part)
	if looped and not has_enabled_rules():
		lines.append(indent + "pass")
	return "\n".join(lines)
