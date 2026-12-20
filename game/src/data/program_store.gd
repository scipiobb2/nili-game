extends RefCounted
class_name ProgramStore
## The player's current program kept on the device between launches (the owner, 2026-12-19:
## "I keep redoing the rules"): saved on every change, loaded at start, in
## `user://programs/current.json` (`ProgramFile`, version 2; version 1 still reads). The
## program carries the id of the saved program it came from (`RuleBook.saved_id`); the saved
## programs themselves are `ProgramLibrary`'s.
##
## What it never does (push review, 2026-12-19): load a file that is not a whole valid
## program (the starter rules stay); write over a file it cannot read (that file is first
## set aside as `current.unreadable.json`, so a newer build's save survives); leave a
## half-written file (`SafeFile`).

const DIRECTORY := "user://programs"
const FILE_NAME := "current.json"
## Where a file this build cannot read is kept before the first save replaces it.
const SET_ASIDE_NAME := "current.unreadable.json"

var _directory: String
var _path: String
var _safe_file := SafeFile.new()


func _init(directory: String = DIRECTORY) -> void:
	_directory = directory
	_path = directory.path_join(FILE_NAME)


## Saves `book` as it is now. A file this build cannot read is set aside first. The name in
## the file is empty: a program's name is read from its saved file, by id (`ADR-0044`).
##
## Returns:
##     Whether the program was saved; on failure the old file is left as it was.
func save(book: RuleBook) -> bool:
	if not _set_aside_unreadable():
		push_error("Program: %s cannot be set aside; not saving over it" % _path)
		return false
	return _safe_file.write(_path, ProgramFile.encode(book, ""))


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
##
## Returns:
##     Whether the way is clear: no unreadable file, or it was moved.
func _set_aside_unreadable() -> bool:
	if not FileAccess.file_exists(_path) or _read() != null:
		return true
	var aside := _directory.path_join(SET_ASIDE_NAME)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(aside))
	var moved := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(_path), ProjectSettings.globalize_path(aside)
	)
	if moved != OK:
		push_error("Program: cannot set %s aside (error %d)" % [_path, moved])
	return moved == OK


## The saved program, or null for a missing file or one that is not a whole valid program.
func _read() -> RuleBook:
	if not FileAccess.file_exists(_path):
		return null
	var read := ProgramFile.decode(FileAccess.get_file_as_string(_path))
	if read.book == null:
		print_debug("Program: %s %s; using the starter rules" % [_path, read.problem])
	return read.book
