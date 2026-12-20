extends RefCounted
class_name ProgramFile
## The program's file format, shared by the current program (`ProgramStore`) and the saved
## programs (`ProgramLibrary`). Writes version 2 (`ADR-0044`): a name and blocks of rules.
## Reads version 1 as one block. A file that is not a whole valid program reads as nothing,
## never as part of one.
##
## Version 2: {"version": 2, "name": <text, may be empty>, "saved_id": <the saved program's
## id, or empty>, "blocks": [{"runs": "once" |
## "times" | "until_stuck", "count": 0 or 2 to 20, "rules": [[condition, action, switched
## on, otherwise], ...]}, ...]}, at least one block.

const VERSION := 2
const VERSION_1 := 1
## The fields of each version; tests pin them so a rename cannot slip through.
const FIELDS: Array[String] = ["version", "name", "saved_id", "blocks"]
const BLOCK_FIELDS: Array[String] = ["runs", "count", "rules"]
const VERSION_1_FIELDS: Array[String] = ["version", "rules", "repeat", "until_stuck"]
## The longest name a program may have, after trimming spaces (`ADR-0044`).
const NAME_MAX := 30

## The program read, and its name ("" for none). Null book: nothing was read.
var book: RuleBook
var name := ""
## Why the text was not read, or "" when it was.
var problem := ""


## The text of a version-2 file for `program`, named `program_name`.
static func encode(program: RuleBook, program_name: String) -> String:
	var blocks: Array[Dictionary] = []
	for block in program.get_blocks():
		var rules: Array[Array] = []
		for rule in block.rules:
			rules.append([rule.condition, rule.action, rule.enabled, rule.otherwise])
		blocks.append({"runs": block.runs, "count": block.count, "rules": rules})
	var fields := {
		"version": VERSION, "name": program_name, "saved_id": program.saved_id, "blocks": blocks
	}
	return JSON.stringify(fields, "", true) + "\n"


## Reads `text` as a program file of version 1 or 2.
##
## Returns:
##     A `ProgramFile` whose `book` is the program, or null with `problem` saying why.
static func decode(text: String) -> ProgramFile:
	var result := ProgramFile.new()
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		result.problem = "is damaged"
		return result
	var saved: Dictionary = json.data
	if saved.get("version") is float and saved["version"] == float(VERSION_1):
		result._read_version_1(saved)
	else:
		result._read_version_2(saved)
	return result


func _read_version_2(saved: Dictionary) -> void:
	problem = _fields_problem(saved, FIELDS)
	if problem != "":
		return
	if not (saved["version"] is float and saved["version"] == float(VERSION)):
		problem = "has another version"
		return
	if not saved["name"] is String or saved["name"].strip_edges().length() > NAME_MAX:
		problem = "has a name that is not text of at most %d letters" % NAME_MAX
		return
	if not saved["saved_id"] is String or not is_id(saved["saved_id"]):
		problem = "has a saved id that is not an id"
		return
	if not saved["blocks"] is Array or saved["blocks"].is_empty():
		problem = "has no list of blocks"
		return
	var read := RuleBook.new()
	for index in saved["blocks"].size():
		var spec: Variant = saved["blocks"][index]
		if not spec is Dictionary:
			problem = "has a block that is not a block"
			return
		problem = _block_problem(spec)
		if problem != "":
			return
		var block_index := 0 if index == 0 else read.add_block()
		read.set_block_runs(block_index, spec["runs"], int(spec["count"]))
		for rule_spec: Array in spec["rules"]:
			read.add_to_block(block_index, _rule(rule_spec))
	read.saved_id = saved["saved_id"]
	book = read
	name = saved["name"].strip_edges()


func _read_version_1(saved: Dictionary) -> void:
	problem = _fields_problem(saved, VERSION_1_FIELDS)
	if problem != "":
		return
	if not saved["rules"] is Array:
		problem = "has no list of rules"
		return
	for spec: Variant in saved["rules"]:
		if not _is_rule(spec):
			problem = "has a rule this build cannot read"
			return
	var repeat: Variant = saved["repeat"]
	if not (repeat is float and repeat == floorf(repeat)):
		problem = "has a count that is not a whole number"
		return
	var count := int(repeat)
	if count != 0 and (count < RuleBlock.REPEAT_MIN or count > RuleBlock.REPEAT_MAX):
		problem = "has a count out of range"
		return
	if not saved["until_stuck"] is bool:
		problem = "has an until-stuck switch that is not yes or no"
		return
	if count > 0 and saved["until_stuck"]:
		problem = "has two loops at once"
		return
	var read := RuleBook.new()
	for spec: Array in saved["rules"]:
		read.add(_rule(spec))
	if count > 0:
		read.set_block_runs(0, RuleBlock.RUNS_TIMES, count)
	elif saved["until_stuck"]:
		read.set_block_runs(0, RuleBlock.RUNS_UNTIL_STUCK)
	book = read


## What is wrong with one block of a version-2 file, or "".
func _block_problem(spec: Dictionary) -> String:
	var missing := _fields_problem(spec, BLOCK_FIELDS)
	if missing != "":
		return "has a block that " + missing.trim_prefix("has ")
	if not (spec["runs"] is String and RuleBlock.RUNS.has(spec["runs"])):
		return "has a block that runs in an unknown way"
	var count: Variant = spec["count"]
	if not (count is float and count == floorf(count)):
		return "has a count that is not a whole number"
	var times: bool = spec["runs"] == RuleBlock.RUNS_TIMES
	if times and (int(count) < RuleBlock.REPEAT_MIN or int(count) > RuleBlock.REPEAT_MAX):
		return "has a count out of range"
	if not times and int(count) != 0:
		return "has a count on a block that does not repeat N times"
	if not spec["rules"] is Array:
		return "has a block with no list of rules"
	for rule_spec: Variant in spec["rules"]:
		if not _is_rule(rule_spec):
			return "has a rule this build cannot read"
	return ""


## "" when `saved` has exactly `fields`, else what is wrong.
static func _fields_problem(saved: Dictionary, fields: Array[String]) -> String:
	for field in fields:
		if not saved.has(field):
			return "has no %s" % field
	if saved.size() != fields.size():
		return "has fields this version does not know"
	return ""


## Whether `text` can be a saved program's id: empty, or letters, digits and "-" only, so an
## id never names a path outside the programs folder.
static func is_id(text: String) -> bool:
	for letter in text:
		if not (
			letter == "-" or (letter >= "a" and letter <= "z") or (letter >= "0" and letter <= "9")
		):
			return false
	return text.length() <= 64


static func _rule(spec: Array) -> Rule:
	var rule := Rule.new(spec[0], spec[1], spec[2])
	rule.otherwise = spec[3]
	return rule


## Whether `spec` is [condition, action, switched on, otherwise] with known names.
static func _is_rule(spec: Variant) -> bool:
	if not (spec is Array and spec.size() == 4):
		return false
	var condition_ok: bool = (
		spec[0] is String and (spec[0] == Rule.EMPTY or Rule.CONDITIONS.has(spec[0]))
	)
	var action_ok: bool = spec[1] is String and (spec[1] == Rule.EMPTY or Rule.ACTIONS.has(spec[1]))
	return condition_ok and action_ok and spec[2] is bool and spec[3] is bool
