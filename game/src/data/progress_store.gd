extends RefCounted
class_name ProgressStore
## The player's saved progress on the device (requirement R13): today only the honey jars'
## total (`ADR-0033`). The file is versioned JSON; a missing or damaged file, or a missing
## field, counts as zero, so progress can never stop the game.

const DIRECTORY := "user://progress"
const FILE_NAME := "progress.json"
const VERSION := 1

var _path: String
var _honey := 0


func _init(directory: String = DIRECTORY) -> void:
	_path = directory.path_join(FILE_NAME)
	_honey = _read_honey()


func get_honey() -> int:
	return _honey


## Adds jars to the total and saves it.
##
## Args:
##     jars: How many jars this scored walk earned (its stars).
## Returns:
##     The new total.
func add_honey(jars: int) -> int:
	_honey += maxi(jars, 0)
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
	if not (saved is Dictionary and saved.get("honey") is float):
		print_debug("Progress: %s is damaged or has no honey; counting 0" % _path)
		return 0
	return maxi(int(saved["honey"]), 0)


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_path.get_base_dir()))
	var file := FileAccess.open(_path, FileAccess.WRITE)
	if file == null:
		push_error("Progress: cannot write %s" % _path)
		return
	file.store_string(JSON.stringify({"version": VERSION, "honey": _honey}, "", true) + "\n")
	file.close()
