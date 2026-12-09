extends RefCounted
class_name HeroLibrarySource
## Reads the hero's library files (`ADR-0031`), so the Code view shows each level's real
## Python exactly as it is in `game/hero_library/`. A test runs the same files.

const DIRECTORY := "res://hero_library"
const LEVEL_CHILD := "child"
const LEVEL_FULL := "full"
const LEVELS: Array[String] = [LEVEL_CHILD, LEVEL_FULL]
## Shown in place of a file that cannot be read, so the page never looks empty by mistake.
const MISSING_TEXT := "# The hero's library could not be read."

var _directory: String


func _init(directory: String = DIRECTORY) -> void:
	_directory = directory


## The text of one level's file.
##
## Args:
##     level: One of `LEVELS`.
## Returns:
##     The file as it is, or `MISSING_TEXT` after reporting the error.
func read(level: String) -> String:
	var path := "%s/%s.py" % [_directory, level]
	if not LEVELS.has(level) or not FileAccess.file_exists(path):
		push_error("Hero library: cannot read %s" % path)
		return MISSING_TEXT
	return FileAccess.get_file_as_string(path)
