extends RefCounted
class_name ProgramStore
## The player's program kept on the device between launches (the owner, 2026-12-19: "I
## keep redoing the rules"): saved on every change, loaded at start. Versioned JSON in
## `user://programs/current.json`. Named programs to save and load come with the editor
## screen (block 4.21d).
##
## What it never does (push review, 2026-12-19): load a file that is not a whole valid
## program (the starter rules stay); write over a file it cannot read (that file is first
## set aside as `current.unreadable.json`, so a newer build's save survives); leave a
## half-written file (a save goes to a temporary file of its own, is checked, and only then
## replaces the old one).

const DIRECTORY := "user://programs"
const FILE_NAME := "current.json"
## Where a file this build cannot read is kept before the first save replaces it.
const SET_ASIDE_NAME := "current.unreadable.json"
## Version 1: rules as [condition, action, switched on, otherwise], a Repeat count (0 for
## none, else `RuleBook.REPEAT_MIN` to `REPEAT_MAX`), and whether "repeat until stuck" is
## on. Repeat blocks (`ADR-0043`) will need version 2.
const VERSION := 1
## The fields of a version-1 file; tests pin them so a rename cannot slip through.
const FIELDS: Array[String] = ["version", "rules", "repeat", "until_stuck"]

var _directory: String
var _path: String
var _ids := UuidSource.new()


func _init(directory: String = DIRECTORY) -> void:
	_directory = directory
	_path = directory.path_join(FILE_NAME)


## Saves `book` as it is now. A file this build cannot read is set aside first.
##
## Returns:
##     Whether the program was saved; on failure the old file is left as it was.
func save(book: RuleBook) -> bool:
	_set_aside_unreadable()
	var rules: Array[Array] = []
	for rule in book.get_rules():
		rules.append([rule.condition, rule.action, rule.enabled, rule.otherwise])
	var fields := {
		"version": VERSION,
		"rules": rules,
		"repeat": book.get_repeat(),
		"until_stuck": book.is_until_stuck(),
	}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_directory))
	# A temporary file of its own, so two open games never write into the same one.
	var temporary := "%s.%s.new" % [_path, _ids.next()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_error("Program: cannot write %s" % temporary)
		return false
	var written := file.store_string(JSON.stringify(fields, "", true) + "\n")
	file.flush()
	var error := file.get_error()
	file.close()
	if not written or error != OK:
		push_error("Program: writing %s failed (error %d); the old file stays" % [temporary, error])
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		return false
	var renamed := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path)
	)
	if renamed != OK:
		push_error("Program: cannot replace %s (error %d)" % [_path, renamed])
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		return false
	return true


## Loads the saved program into `book`, in place (the game, the panel and the hero share
## it). Nothing changes when there is no file or it is not a whole valid program.
##
## Returns:
##     Whether a saved program was loaded.
func load_into(book: RuleBook) -> bool:
	var loaded := _read()
	if loaded == null:
		return false
	book.restore(loaded)
	return true


## Moves a file this build cannot read out of the way, so the next save does not destroy
## it. An older set-aside file is replaced by the newer one.
func _set_aside_unreadable() -> void:
	if not FileAccess.file_exists(_path) or _read() != null:
		return
	var aside := _directory.path_join(SET_ASIDE_NAME)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(aside))
	var moved := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(_path), ProjectSettings.globalize_path(aside)
	)
	if moved != OK:
		push_error("Program: cannot set %s aside (error %d)" % [_path, moved])


## The saved program, or null for a missing file or one that is not a whole valid program.
func _read() -> RuleBook:
	if not FileAccess.file_exists(_path):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(_path)) != OK or not json.data is Dictionary:
		print_debug("Program: %s is damaged; using the starter rules" % _path)
		return null
	var saved: Dictionary = json.data
	var problem := _problem(saved)
	if problem != "":
		print_debug("Program: %s %s; using the starter rules" % [_path, problem])
		return null
	var book := RuleBook.new()
	for spec: Array in saved["rules"]:
		var rule := Rule.new(spec[0], spec[1], spec[2])
		rule.otherwise = spec[3]
		book.add(rule)
	if int(saved["repeat"]) > 0:
		book.set_repeat(int(saved["repeat"]))
	if saved["until_stuck"]:
		book.set_until_stuck(true)
	return book


## What makes `saved` not a whole valid version-1 program, or "" when nothing does: every
## field present with its type, known card names, a count in range, at most one loop.
func _problem(saved: Dictionary) -> String:
	for field in FIELDS:
		if not saved.has(field):
			return "has no %s" % field
	if saved.size() != FIELDS.size():
		return "has fields this version does not know"
	if not (saved["version"] is float and saved["version"] == float(VERSION)):
		return "has another version"
	if not saved["rules"] is Array:
		return "has no list of rules"
	for spec: Variant in saved["rules"]:
		if not _is_rule(spec):
			return "has a rule this build cannot read"
	var repeat: Variant = saved["repeat"]
	if not (repeat is float and repeat == floorf(repeat)):
		return "has a count that is not a whole number"
	var count := int(repeat)
	if count != 0 and (count < RuleBook.REPEAT_MIN or count > RuleBook.REPEAT_MAX):
		return "has a count out of range"
	if not saved["until_stuck"] is bool:
		return "has an until-stuck switch that is not yes or no"
	if count > 0 and saved["until_stuck"]:
		return "has two loops at once"
	return ""


## Whether `spec` is [condition, action, switched on, otherwise] with known names.
func _is_rule(spec: Variant) -> bool:
	if not (spec is Array and spec.size() == 4):
		return false
	var condition_ok: bool = (
		spec[0] is String and (spec[0] == Rule.EMPTY or Rule.CONDITIONS.has(spec[0]))
	)
	var action_ok: bool = spec[1] is String and (spec[1] == Rule.EMPTY or Rule.ACTIONS.has(spec[1]))
	return condition_ok and action_ok and spec[2] is bool and spec[3] is bool
