extends RefCounted
class_name ProgressStore
## The player's saved progress on the device (requirement R13): the honey jars' total
## (`ADR-0033`), and since version 2 the cards the owner has seen in the card box, for the
## "new" badges (`ADR-0041` section 5). The file is versioned JSON. A missing or damaged
## file, a missing or wrong field, or an unknown version counts as zero honey, so progress
## can never stop the game. Version 1 (honey only) is read and kept. When the file has no
## list of seen cards (a first launch, or version 1), every card that exists now counts as
## seen, so only cards added by a later build get the badge. A save goes to a temporary file
## first and then replaces the old one, so a crash mid-save keeps the earlier total.

const DIRECTORY := "user://progress"
const FILE_NAME := "progress.json"
const TEMPORARY_SUFFIX := ".new"
const VERSION := 2
## The version before the seen cards were kept: honey only, read and moved on.
const VERSION_HONEY_ONLY := 1

var _path: String
var _honey := 0
var _seen_cards: Array[String] = []
## What the last read found: no file, a file this build reads, or one it cannot (damaged,
## or another version). A file this build cannot read is never replaced at startup
## (push review, 2026-12-19): a newer build's save survives opening an older one.
var _file_state := FILE_MISSING
const FILE_MISSING := "missing"
const FILE_READABLE := "readable"
const FILE_UNREADABLE := "unreadable"


## Args:
##     directory: Where the file lives.
##     known_cards: Every card key that exists in this build; they count as seen when the
##         file has no list yet.
func _init(directory: String = DIRECTORY, known_cards: Array[String] = []) -> void:
	_path = directory.path_join(FILE_NAME)
	var saved := _read()
	_honey = _honey_of(saved)
	if saved.has("seen_cards"):
		_seen_cards = saved["seen_cards"]
		return
	_seen_cards = known_cards.duplicate()
	_seen_cards.sort()
	# Only a first launch or a version-1 file is written at once; an unreadable one waits.
	if not known_cards.is_empty() and _file_state != FILE_UNREADABLE:
		_write()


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
	var saved := _read()
	_honey = _honey_of(saved) + maxi(jars, 0)
	_merge_seen(saved)
	_write()
	return _honey


## The cards of `keys` the owner has not seen yet, in their order (`ADR-0041` section 5).
func unseen_cards(keys: Array[String]) -> Array[String]:
	var unseen: Array[String] = []
	for key in keys:
		if not _seen_cards.has(key):
			unseen.append(key)
	return unseen


## Records that the owner has seen `keys` and saves. It reads the file again first, so
## another open game's honey is not overwritten.
func mark_cards_seen(keys: Array[String]) -> void:
	var saved := _read()
	_honey = _honey_of(saved)
	_merge_seen(saved)
	for key in keys:
		if not _seen_cards.has(key):
			_seen_cards.append(key)
	_seen_cards.sort()
	_write()


## Adds the seen cards another open game saved since this one read them, so neither game's
## save drops the other's (push review, 2026-12-19). A reset replaces the list instead.
func _merge_seen(saved: Dictionary) -> void:
	if not saved.has("seen_cards"):
		return
	for key in saved["seen_cards"]:
		if not _seen_cards.has(key):
			_seen_cards.append(key)
	_seen_cards.sort()


## Clears the saved progress, for the in-game "reset progress" (requirements): the honey and
## the seen cards.
func reset() -> void:
	_honey = 0
	_seen_cards.clear()
	_write()


## The saved file's fields: "version", "honey", and since version 2 "seen_cards" (a list of
## names). Empty when the file is missing, damaged or of an unknown version.
func _read() -> Dictionary:
	if not FileAccess.file_exists(_path):
		_file_state = FILE_MISSING
		return {}
	_file_state = FILE_UNREADABLE
	# A JSON instance reports a parse error as a code; the static parser logs an engine error.
	var json := JSON.new()
	var parsed := json.parse(FileAccess.get_file_as_string(_path)) == OK
	var saved = json.data if parsed else null
	if not (saved is Dictionary and _is_whole(saved.get("version"))):
		print_debug("Progress: %s is damaged; counting 0" % _path)
		return {}
	var version := int(saved["version"])
	if version not in [VERSION, VERSION_HONEY_ONLY]:
		print_debug("Progress: %s has version %d, not %d; counting 0" % [_path, version, VERSION])
		return {}
	_file_state = FILE_READABLE
	var fields := {"version": version, "honey": saved.get("honey")}
	if version == VERSION and saved.get("seen_cards") is Array:
		var seen: Array[String] = []
		for key in saved["seen_cards"]:
			if key is String:
				seen.append(key)
		fields["seen_cards"] = seen
	return fields


func _honey_of(saved: Dictionary) -> int:
	if saved.is_empty():
		return 0
	if not _is_whole(saved.get("honey")):
		print_debug("Progress: %s has no whole honey; counting 0" % _path)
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
	var fields := {"version": VERSION, "honey": _honey, "seen_cards": _seen_cards}
	file.store_string(JSON.stringify(fields, "", true) + "\n")
	file.close()
	var error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path)
	)
	if error != OK:
		push_error("Progress: cannot replace %s (error %d)" % [_path, error])
