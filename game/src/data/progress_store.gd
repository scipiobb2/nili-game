extends RefCounted
class_name ProgressStore
## The player's saved progress on the device (requirement R13): today only the honey jars'
## total (`ADR-0033`). The file is versioned JSON. A missing or damaged file, a missing or
## wrong field, or another version counts as zero, so progress can never stop the game.
## A save goes to a temporary file first and then replaces the old one, so a crash mid-save
## keeps the earlier total.

const DIRECTORY := "user://progress"
const FILE_NAME := "progress.json"
const TEMPORARY_SUFFIX := ".new"
const VERSION := 1

var _path: String
var _honey := 0


func _init(directory: String = DIRECTORY) -> void:
	_path = directory.path_join(FILE_NAME)
	_honey = _read_honey()


func get_honey() -> int:
	return _honey


## Adds jars to the total and saves it. It reads the file again first, so another open game
## that saved in between is not overwritten.
##
## Args:
##     jars: How many jars this scored walk earned (its stars).
## Returns:
##     The new total.
func add_honey(jars: int) -> int:
	_honey = _read_honey() + maxi(jars, 0)
	_write()
	return _honey


## Clears the saved progress, for the in-game "reset progress" (requirements).
func reset() -> void:
	_honey = 0
	_write()


func _read_honey() -> int:
	if not FileAccess.file_exists(_path):
		return 0
	# A JSON instance reports a parse error as a code; the static parser logs an engine error.
	var json := JSON.new()
	var parsed := json.parse(FileAccess.get_file_as_string(_path)) == OK
	var saved = json.data if parsed else null
	if not (
		saved is Dictionary and _is_whole(saved.get("version")) and _is_whole(saved.get("honey"))
	):
		print_debug("Progress: %s is damaged or has no whole honey; counting 0" % _path)
		return 0
	if int(saved["version"]) != VERSION:
		print_debug(
			"Progress: %s has version %s, not %d; counting 0" % [_path, saved["version"], VERSION]
		)
		return 0
	return int(saved["honey"])


## Whether `value` read from JSON is a whole number of zero or more.
func _is_whole(value) -> bool:
	return value is float and value >= 0.0 and value == floorf(value)


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_path.get_base_dir()))
	var temporary := _path + TEMPORARY_SUFFIX
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_error("Progress: cannot write %s" % temporary)
		return
	file.store_string(JSON.stringify({"version": VERSION, "honey": _honey}, "", true) + "\n")
	file.close()
	var error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path)
	)
	if error != OK:
		push_error("Progress: cannot replace %s (error %d)" % [_path, error])
