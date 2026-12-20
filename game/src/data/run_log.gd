extends RefCounted
class_name RunLog
## One file per run on this device (block 4.29): the maze, the program and every core event
## of an attempt, so the owner can name a run by its short id and look at it, or replay it.
## Files are `user://runs/run-<id>.jsonl`, one JSON object a line: a "run" header, a
## "program" line each time the rules change, then the run's events (`RunEvent`). Local
## only: it is not telemetry and is never sent (`ADR-0003`); it holds no free text, only
## names from fixed lists, numbers and the program as the Code view prints it.

const DIRECTORY := "user://runs"
## How many characters of a random UUID make the short id the maze lab shows.
const SHORT_ID_LENGTH := 8

var _directory: String
var _ids
var _run_id := ""
var _path := ""


## Args:
##     directory: Where the files go.
##     ids: A source of random ids with `next()` (`UuidSource`, or a fake in tests).
func _init(directory: String = DIRECTORY, ids = null) -> void:
	_directory = directory
	_ids = ids if ids != null else UuidSource.new()


## Starts a new run's file with its header and returns its short id.
##
## Args:
##     header: What identifies the maze: level, seed, size, difficulty.
## Returns:
##     The run's short id, such as "3f2b8c1e".
func start(header: Dictionary) -> String:
	_run_id = str(_ids.next()).substr(0, SHORT_ID_LENGTH)
	_path = _directory.path_join("run-%s.jsonl" % _run_id)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_directory))
	var line := header.duplicate()
	line["kind"] = "run"
	line["run_id"] = _run_id
	_append(JSON.stringify(line, "", true), FileAccess.WRITE)
	return _run_id


func get_run_id() -> String:
	return _run_id


func get_path() -> String:
	return _path


## Writes the program as it is now.
func record_program(book: RuleBook) -> void:
	if _run_id == "":
		return
	_append(JSON.stringify({"kind": "program", "code": book.to_python()}, "", true))


## Writes the run's events.
func record(events: Array[RunEvent]) -> void:
	if _run_id == "":
		return
	for event in events:
		_append(event.to_json())


func _append(line: String, mode := FileAccess.READ_WRITE) -> void:
	var file := FileAccess.open(_path, mode)
	if file == null:
		# A log that cannot be written never stops the game (core-rule 10).
		print_debug("Run log: cannot write %s" % _path)
		return
	file.seek_end()
	file.store_line(line)
	file.close()
