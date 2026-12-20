extends RefCounted
class_name ProgramLibrary
## The saved programs (`ADR-0044`): one file each in `user://programs/saved/<id>.json`
## (`ProgramFile`), found by id, shown by name. Names are typed, 1 to `ProgramFile.NAME_MAX`
## letters after trimming spaces, and no two programs share one, whatever their capitals.
## Names are free text, so they stay on the device: telemetry and run logs never see them.
## A removed program moves to `removed/`, never deleted.

const DIRECTORY := "user://programs"
const SAVED_FOLDER := "saved"
const REMOVED_FOLDER := "removed"
const FILE_EXTENSION := ".json"
## The default name of a new saved program: "Program 4", the first number not in use.
const DEFAULT_NAME := "Program %d"

## Why a name is refused, in the words the screen shows.
const NAME_EMPTY := "A program needs a name."
const NAME_TOO_LONG := "A name can have at most 30 letters."
const NAME_TAKEN := "There is already a program called %s."
## How a program's name reads when it is not saved, or differs from its saved copy.
const NOT_SAVED := "not saved"
const CHANGED := "changed"

var _saved: String
var _removed: String
var _safe_file := SafeFile.new()
var _ids := UuidSource.new()


func _init(directory: String = DIRECTORY) -> void:
	_saved = directory.path_join(SAVED_FOLDER)
	_removed = directory.path_join(REMOVED_FOLDER)


## The saved programs as [id, name] pairs, sorted by name without regard to capitals, then
## by id, so the order never depends on the disk. Files that do not read are left out.
func list() -> Array[Array]:
	var entries: Array[Array] = []
	var absolute := ProjectSettings.globalize_path(_saved)
	if not DirAccess.dir_exists_absolute(absolute):
		return entries
	for file_name in DirAccess.get_files_at(absolute):
		if not file_name.ends_with(FILE_EXTENSION):
			continue
		var id := file_name.trim_suffix(FILE_EXTENSION)
		var read := _read(id)
		if read != null:
			entries.append([id, read.name])
	entries.sort_custom(
		func(a: Array, b: Array) -> bool:
			var left: String = a[1].to_lower()
			var right: String = b[1].to_lower()
			return left < right if left != right else a[0] < b[0]
	)
	return entries


## The name of the saved program `id`, or "" when there is no such program.
func name_of(id: String) -> String:
	if id == "":
		return ""
	var read := _read(id)
	return "" if read == null else read.name


## The first "Program N" no saved program uses.
func default_name() -> String:
	var number := 1
	while _is_taken(DEFAULT_NAME % number, ""):
		number += 1
	return DEFAULT_NAME % number


## Why `name` cannot name a program, or "" when it can. `except_id` is the program being
## renamed, whose own name does not count as taken.
func name_problem(name: String, except_id: String = "") -> String:
	var trimmed := name.strip_edges()
	if trimmed.is_empty():
		return NAME_EMPTY
	if trimmed.length() > ProgramFile.NAME_MAX:
		return NAME_TOO_LONG
	if _is_taken(trimmed, except_id):
		return NAME_TAKEN % trimmed
	return ""


## Saves `book` as a new program named `name`. On success `book.saved_id` becomes the new
## id, so the current program now comes from it.
##
## Returns:
##     The new id, or "" when the name is refused or the file cannot be written.
func save_new(name: String, book: RuleBook) -> String:
	if name_problem(name) != "":
		return ""
	var id := _ids.next()
	var copy := book.copy()
	copy.saved_id = id
	if not _safe_file.write(_path(id), ProgramFile.encode(copy, name.strip_edges())):
		return ""
	book.saved_id = id
	return id


## Writes `book` over the saved program it came from (`book.saved_id`), keeping its name.
##
## Returns:
##     Whether it was written; false when `book` comes from no saved program that exists.
func save_over(book: RuleBook) -> bool:
	var read := _read(book.saved_id)
	if read == null:
		return false
	return _safe_file.write(_path(book.saved_id), ProgramFile.encode(book, read.name))


## The saved program `id`, or null when there is none or it does not read.
func load_program(id: String) -> RuleBook:
	var read := _read(id)
	return null if read == null else read.book


## Renames the saved program `id`.
##
## Returns:
##     "" on success, else why not, in the screen's words.
func rename(id: String, name: String) -> String:
	var read := _read(id)
	if read == null:
		return NAME_EMPTY
	var problem := name_problem(name, id)
	if problem != "":
		return problem
	if not _safe_file.write(_path(id), ProgramFile.encode(read.book, name.strip_edges())):
		return "The program could not be saved."
	return ""


## Moves the saved program `id` to the removed folder, where the owner can get it back.
##
## Returns:
##     Whether it moved.
func remove(id: String) -> bool:
	if _read(id) == null:
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_removed))
	var moved := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(_path(id)),
		ProjectSettings.globalize_path(_removed.path_join(id + FILE_EXTENSION))
	)
	if moved != OK:
		push_error("Programs: cannot move %s aside (error %d)" % [id, moved])
	return moved == OK


## The program's name as the editor's top bar and the panel show it (`ADR-0045`): "Fox",
## "Fox · changed", or `NOT_SAVED` when it comes from no saved program that exists.
func describe(book: RuleBook) -> String:
	var name := name_of(book.saved_id)
	if name == "":
		return NOT_SAVED
	return "%s · %s" % [name, CHANGED] if has_changed(book) else name


## Whether `book` differs from the saved program it came from: true when that program is gone.
func has_changed(book: RuleBook) -> bool:
	var saved := load_program(book.saved_id)
	return saved == null or not saved.same_as(book)


func _is_taken(name: String, except_id: String) -> bool:
	for entry in list():
		if entry[0] != except_id and entry[1].to_lower() == name.strip_edges().to_lower():
			return true
	return false


func _path(id: String) -> String:
	return _saved.path_join(id + FILE_EXTENSION)


## The saved file `id`, read whole, or null. An id that is not one (`ProgramFile`) reads as
## nothing, so no path outside the folder is ever opened.
func _read(id: String) -> ProgramFile:
	if id == "" or not ProgramFile.is_id(id) or not FileAccess.file_exists(_path(id)):
		return null
	var read := ProgramFile.decode(FileAccess.get_file_as_string(_path(id)))
	if read.book == null:
		print_debug("Programs: %s %s; left out" % [id, read.problem])
		return null
	# The file's name is the id, whatever a copied file says inside.
	read.book.saved_id = id
	return read
