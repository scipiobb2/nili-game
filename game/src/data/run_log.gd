extends RefCounted
class_name RunLog
## One file per run on this device (block 4.29): the maze, the program and every core event
## of an attempt, so the owner can name a run by its short id and look at it, or replay it.
## Files are `user://runs/run-<id>.jsonl`, one JSON object a line: a "run" header, a
## "program" line each time the rules change, then the run's events (`RunEvent`). Local
## only: it is not telemetry and is never sent (`ADR-0003`); it holds no free text, only
## names from fixed lists, numbers and the program as the Code view prints it.
##
## Bounds (push review, 2026-12-19): an id never reuses an existing file; only the newest
## `keep` files stay; a file stops at `max_lines` with a last "cut" line; a log that cannot
## be written says so (`start` returns "") and the game plays on (core-rule 10).

const DIRECTORY := "user://runs"
const FILE_PREFIX := "run-"
const FILE_SUFFIX := ".jsonl"
## How many characters of a random UUID make the short id the maze lab shows.
const SHORT_ID_LENGTH := 8
## How many fresh ids to try before giving up when an id's file already exists.
const ID_TRIES := 5

var _directory: String
var _ids: UuidSource
var _keep: int
var _max_lines: int
var _run_id := ""
var _path := ""
var _lines := 0


## Args:
##     directory: Where the files go.
##     keep: How many run files to keep; older ones are removed when a run starts.
##     max_lines: The most lines one run's file may hold.
##     ids: A source of random ids (`UuidSource`, or a subclass in tests).
func _init(
	directory: String = DIRECTORY, keep: int = 200, max_lines: int = 20000, ids: UuidSource = null
) -> void:
	_directory = directory
	_keep = keep
	_max_lines = max_lines
	_ids = ids if ids != null else UuidSource.new()


## Starts a new run's file with its header.
##
## Args:
##     header: What identifies the maze: level, seed, size, difficulty, generator version.
## Returns:
##     The run's short id, such as "3f2b8c1e", or "" when no log could be started.
func start(header: Dictionary) -> String:
	_run_id = ""
	_path = ""
	_lines = 0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_directory))
	_prune()
	for attempt in ID_TRIES:
		var id := _ids.next().substr(0, SHORT_ID_LENGTH)
		var path := _directory.path_join(FILE_PREFIX + id + FILE_SUFFIX)
		if FileAccess.file_exists(path):
			continue
		var line := header.duplicate()
		line["kind"] = "run"
		line["run_id"] = id
		_path = path
		if not _append(JSON.stringify(line, "", true), FileAccess.WRITE):
			_path = ""
			return ""
		_run_id = id
		return id
	print_debug("Run log: no free id after %d tries; this run has no log" % ID_TRIES)
	return ""


func get_run_id() -> String:
	return _run_id


func get_path() -> String:
	return _path


## Writes the program as it is now.
func record_program(book: RuleBook) -> void:
	_write(JSON.stringify({"kind": "program", "code": book.to_python()}, "", true))


## Writes the run's events.
func record(events: Array[RunEvent]) -> void:
	for event in events:
		_write(event.to_json())


## One line, unless no run is logging or the file is full; the last line a full file
## takes says it was cut.
func _write(line: String) -> void:
	if _run_id == "" or _lines >= _max_lines:
		return
	if _lines == _max_lines - 1:
		line = JSON.stringify({"kind": "cut", "after_lines": _max_lines - 1}, "", true)
	if not _append(line):
		_run_id = ""


## Removes the oldest run files so that, with the new one, at most `keep` stay. Ids are
## random, so age is the file's modified time.
func _prune() -> void:
	var folder := ProjectSettings.globalize_path(_directory)
	var runs: Array[String] = []
	for name in DirAccess.get_files_at(folder):
		if name.begins_with(FILE_PREFIX) and name.ends_with(FILE_SUFFIX):
			runs.append(folder.path_join(name))
	if runs.size() < _keep:
		return
	runs.sort_custom(
		func(a: String, b: String):
			return FileAccess.get_modified_time(a) < FileAccess.get_modified_time(b)
	)
	for index in runs.size() - _keep + 1:
		DirAccess.remove_absolute(runs[index])


## Appends one line; false when the file cannot be written.
func _append(line: String, mode := FileAccess.READ_WRITE) -> bool:
	var file := FileAccess.open(_path, mode)
	if file == null:
		print_debug("Run log: cannot write %s" % _path)
		return false
	file.seek_end()
	var stored := file.store_line(line)
	file.close()
	if stored:
		_lines += 1
	return stored
