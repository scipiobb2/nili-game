extends RefCounted
class_name ProgramStore
## The player's program kept on the device between launches (the owner, 2026-12-19: "I
## keep redoing the rules"): saved on every change, loaded at start. Versioned JSON in
## `user://programs/current.json`. A missing, damaged or unknown file loads nothing, so the
## game starts with the starter rules and never stops over a bad file. A save goes to a
## temporary file first and then replaces the old one. Named programs to save and load
## come with the editor screen (block 4.21d).

const DIRECTORY := "user://programs"
const FILE_NAME := "current.json"
const TEMPORARY_SUFFIX := ".new"
## Version 1: rules as [condition, action, switched on, otherwise], a Repeat count, and
## whether "repeat until stuck" is on. Repeat blocks (`ADR-0043`) will need version 2.
const VERSION := 1

var _path: String


func _init(directory: String = DIRECTORY) -> void:
	_path = directory.path_join(FILE_NAME)


## Saves `book` as it is now.
func save(book: RuleBook) -> void:
	var rules := []
	for rule in book.get_rules():
		rules.append([rule.condition, rule.action, rule.enabled, rule.otherwise])
	var fields := {
		"version": VERSION,
		"rules": rules,
		"repeat": book.get_repeat(),
		"until_stuck": book.is_until_stuck(),
	}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_path.get_base_dir()))
	var temporary := _path + TEMPORARY_SUFFIX
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_error("Program: cannot write %s" % temporary)
		return
	file.store_string(JSON.stringify(fields, "", true) + "\n")
	file.close()
	var error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path)
	)
	if error != OK:
		push_error("Program: cannot replace %s (error %d)" % [_path, error])


## Loads the saved program into `book`, in place (the game, the panel and the hero share
## it). Nothing changes when there is no file or it cannot be read whole.
##
## Returns:
##     Whether a saved program was loaded.
func load_into(book: RuleBook) -> bool:
	var loaded := _read()
	if loaded == null:
		return false
	book.restore(loaded)
	return true


## The saved program, or null for a missing, damaged or unknown file, or one naming a card
## this build does not have.
func _read() -> RuleBook:
	if not FileAccess.file_exists(_path):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(_path)) != OK or not json.data is Dictionary:
		print_debug("Program: %s is damaged; using the starter rules" % _path)
		return null
	var saved: Dictionary = json.data
	if saved.get("version") != float(VERSION) or not saved.get("rules") is Array:
		print_debug("Program: %s has another version; using the starter rules" % _path)
		return null
	var book := RuleBook.new()
	for spec in saved["rules"]:
		if not _is_rule(spec):
			print_debug("Program: %s names an unknown card; using the starter rules" % _path)
			return null
		var rule := Rule.new(spec[0], spec[1], spec[2])
		rule.otherwise = spec[3]
		book.add(rule)
	var repeat = saved.get("repeat", 0)
	if repeat is float and repeat == floorf(repeat) and repeat > 0:
		book.set_repeat(int(repeat))
	if saved.get("until_stuck", false) == true:
		book.set_until_stuck(true)
	return book


## Whether `spec` is [condition, action, switched on, otherwise] with known names.
func _is_rule(spec) -> bool:
	if not (spec is Array and spec.size() == 4):
		return false
	var condition_ok: bool = spec[0] == Rule.EMPTY or Rule.CONDITIONS.has(spec[0])
	var action_ok: bool = spec[1] == Rule.EMPTY or Rule.ACTIONS.has(spec[1])
	return condition_ok and action_ok and spec[2] is bool and spec[3] is bool
