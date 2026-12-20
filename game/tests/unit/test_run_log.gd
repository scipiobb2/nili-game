extends GutTest
## The run log's bounds (push review, 2026-12-19): no id reuses a file, only the newest
## files stay, a file stops at its line limit, and a log that cannot start says so.

const DIRECTORY := "user://test_run_log"


class FixedIds:
	extends UuidSource
	var queue: Array[String] = []

	func next() -> String:
		return queue.pop_front()


func before_each():
	var absolute := ProjectSettings.globalize_path(DIRECTORY)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute(absolute.path_join(file))


func _files() -> Array:
	var names := Array(DirAccess.get_files_at(ProjectSettings.globalize_path(DIRECTORY)))
	names.sort()
	return names


func test_an_id_whose_file_exists_is_skipped_for_a_fresh_one():
	var ids := FixedIds.new()
	ids.queue = ["aaaaaaaa-1", "aaaaaaaa-2", "bbbbbbbb-3"]
	var log := RunLog.new(DIRECTORY, 10, 100, ids)
	assert_eq(log.start({}), "aaaaaaaa")
	assert_eq(log.start({}), "bbbbbbbb", "the same short id is not used twice")
	assert_eq(_files(), ["run-aaaaaaaa.jsonl", "run-bbbbbbbb.jsonl"])


func test_only_the_newest_files_stay():
	var log := RunLog.new(DIRECTORY, 3, 100)
	for run in 5:
		log.start({"n": run})
	assert_eq(_files().size(), 3)


func test_a_file_stops_at_its_line_limit_with_a_cut_line():
	var log := RunLog.new(DIRECTORY, 10, 4)
	log.start({})
	for line in 10:
		log.record_program(RuleBook.new())
	var lines := FileAccess.get_file_as_string(log.get_path()).split("\n", false)
	assert_eq(lines.size(), 4)
	assert_eq(JSON.parse_string(lines[3])["kind"], "cut")


func test_a_log_that_cannot_start_returns_no_id():
	var ids := FixedIds.new()
	# One id for the first run, then as many colliding ones as the log tries.
	ids.queue = ["cccccccc-0"]
	for attempt in RunLog.ID_TRIES:
		ids.queue.append("cccccccc-%d" % (attempt + 1))
	var log := RunLog.new(DIRECTORY, 10, 100, ids)
	log.start({})
	assert_eq(log.start({}), "", "every try collides: no log")
	log.record_program(RuleBook.new())
	assert_eq(log.get_run_id(), "")
