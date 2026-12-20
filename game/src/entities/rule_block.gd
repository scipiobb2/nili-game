extends RefCounted
class_name RuleBlock
## One block of the player's program (`ADR-0043`): rules in order, run once, N times, or
## again and again until a pass changes nothing. A Go runs the blocks top to bottom
## (`ADR-0044`). The block owns its rules; `RuleBook` numbers them across all blocks.

const RUNS_ONCE := "once"
## Repeat N times (`ADR-0021`), N from `REPEAT_MIN` to `REPEAT_MAX`.
const RUNS_TIMES := "times"
## Repeat until stuck (`ADR-0024`), at most the round limit (`config/program.tres`).
const RUNS_UNTIL_STUCK := "until_stuck"
const RUNS: Array[String] = [RUNS_ONCE, RUNS_TIMES, RUNS_UNTIL_STUCK]

## The smallest and largest count "Repeat N times" offers (`ADR-0021`).
const REPEAT_MIN := 2
const REPEAT_MAX := 20

## How the block runs: one of `RUNS`.
var runs := RUNS_ONCE
## N for `RUNS_TIMES`, else 0.
var count := 0
var rules: Array[Rule] = []


## Sets how the block runs. A count outside the range is clamped; a count of 0 or less
## with `RUNS_TIMES` makes the block run once, as taking the Repeat card away did.
##
## Args:
##     how: One of `RUNS`.
##     times: N for `RUNS_TIMES`; ignored otherwise.
func set_runs(how: String, times: int = 0) -> void:
	assert(RUNS.has(how), "Unknown way to run %s" % how)
	if how == RUNS_TIMES and times <= 0:
		how = RUNS_ONCE
	runs = how
	count = clampi(times, REPEAT_MIN, REPEAT_MAX) if how == RUNS_TIMES else 0


func is_loop() -> bool:
	return runs != RUNS_ONCE


## How many passes the block may run: 1, N, or the round limit for "until stuck".
func most_passes(round_limit: int) -> int:
	match runs:
		RUNS_TIMES:
			return count
		RUNS_UNTIL_STUCK:
			return round_limit
	return 1


## The loop's line of Python, or "" for a block that runs once.
func python_head() -> String:
	match runs:
		RUNS_TIMES:
			return "for _ in range(%d):" % count
		RUNS_UNTIL_STUCK:
			return "while not hero.stuck():"
	return ""


## How the block runs in words, as its head and its code comment say it: "once",
## "repeat 4 times", "repeat until stuck".
func describe() -> String:
	match runs:
		RUNS_TIMES:
			return "repeat %d times" % count
		RUNS_UNTIL_STUCK:
			return "repeat until stuck"
	return "once"


## A copy that shares no rule with this block, for undo.
func duplicate_block() -> RuleBlock:
	var copy := RuleBlock.new()
	copy.runs = runs
	copy.count = count
	for rule in rules:
		copy.rules.append(rule.duplicate_rule())
	return copy


## Whether `other` runs the same way with the same rules, switches and chains.
func same_as(other: RuleBlock) -> bool:
	if runs != other.runs or count != other.count or rules.size() != other.rules.size():
		return false
	for index in rules.size():
		var mine := rules[index]
		var theirs := other.rules[index]
		if (
			mine.condition != theirs.condition
			or mine.action != theirs.action
			or mine.enabled != theirs.enabled
			or mine.otherwise != theirs.otherwise
		):
			return false
	return true
