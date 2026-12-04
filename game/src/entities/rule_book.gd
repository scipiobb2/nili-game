extends RefCounted
class_name RuleBook
## The hero's rules in order: the player's program (experiments E2 and E3). Edited in the
## rule panel; run by `RuleRunner` each step, top to bottom, where a move ends the step.

var _rules: Array[Rule] = []


## The three rules of experiment E3, in the order that seals dead branches: chalk first,
## then walk, then turn back. All start switched off, so a new game plays by hand (E1).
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


func size() -> int:
	return _rules.size()


## The switched-on rules as Simulated Python, the way the hero runs them.
func to_python() -> String:
	var lines: Array[String] = ["# Each step, top to bottom. A move ends the step."]
	var enabled := get_enabled_rules()
	if enabled.is_empty():
		lines.append("# (no rules on: the hero waits for you)")
	for rule in enabled:
		lines.append(rule.to_python())
	return "\n".join(lines)
