extends RefCounted
class_name RuleBook
## The hero's rules in order: the player's program (experiments E2 and E3). Edited in the
## rule panel; run once per Go by `ManualPlay`, top to bottom, each as a plain `if`.

## The first line of the program as Python.
const PYTHON_HEADER := "# Go runs these once, top to bottom."

var _rules: Array[Rule] = []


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


func get_enabled_rules() -> Array[Rule]:
	var enabled: Array[Rule] = []
	for rule in _rules:
		if rule.enabled:
			enabled.append(rule)
	return enabled


func has_enabled_rules() -> bool:
	return not get_enabled_rules().is_empty()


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


func size() -> int:
	return _rules.size()


## The switched-on rules as Python, the way Go runs them.
##
## Args:
##     notes: Optional comments to end a rule's `if` line with, by rule number from 1,
##         such as {3: "no"} for "# no" (the pointer of `ADR-0015`).
## Returns:
##     The program, one rule per two lines, under a header comment.
func to_python(notes: Dictionary = {}) -> String:
	var lines: Array[String] = [PYTHON_HEADER]
	if not has_enabled_rules():
		lines.append("# (no rules on: the hero waits for you)")
	for index in _rules.size():
		var rule := _rules[index]
		if not rule.enabled:
			continue
		var text := rule.to_python()
		if notes.has(index + 1):
			var parts := text.split("\n")
			text = "%s  # %s\n%s" % [parts[0], notes[index + 1], parts[1]]
		lines.append(text)
	return "\n".join(lines)
