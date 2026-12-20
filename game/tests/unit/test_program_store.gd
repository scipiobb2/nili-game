extends GutTest
## The player's program kept on the device (`ProgramStore`): saved and read back whole, and
## a damaged, unknown or foreign file changes nothing.

const DIRECTORY := "user://test_program_store"


func before_each():
	var absolute := ProjectSettings.globalize_path(DIRECTORY)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute(absolute.path_join(file))


func _write(text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY))
	var file := FileAccess.open(DIRECTORY.path_join(ProgramStore.FILE_NAME), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_a_program_comes_back_whole():
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_AT_CROSSROADS, Rule.ACTION_PICK_A_WAY))
	var second := Rule.new(Rule.CONDITION_DEAD_END, Rule.EMPTY, false)
	second.otherwise = true
	book.add(second)
	book.set_until_stuck(true)
	ProgramStore.new(DIRECTORY).save(book)
	var loaded := RuleBook.starter()
	assert_true(ProgramStore.new(DIRECTORY).load_into(loaded))
	assert_true(loaded.same_as(book), "rules, switches, joins, the empty half and the loop")
	book.set_repeat(9)
	ProgramStore.new(DIRECTORY).save(book)
	ProgramStore.new(DIRECTORY).load_into(loaded)
	assert_eq(loaded.get_repeat(), 9)


func test_a_missing_damaged_or_foreign_file_changes_nothing():
	var starter := RuleBook.starter()
	var book := RuleBook.starter()
	assert_false(ProgramStore.new(DIRECTORY).load_into(book), "no file")
	for text in [
		"not json",
		'{"version": 2, "rules": []}',
		'{"version": 2, "name": "", "saved_id": "", "blocks": []}',
		'{"version": 2, "name": "", "saved_id": "../x", "blocks": [{"runs": "once", "count": 0, "rules": []}]}',
		'{"version": 2, "name": "", "saved_id": "", "blocks": [{"runs": "twice", "count": 0, "rules": []}]}',
		'{"version": 2, "name": "", "saved_id": "", "blocks": [{"runs": "times", "count": 1, "rules": []}]}',
		'{"version": 2, "name": "", "saved_id": "", "blocks": [{"runs": "once", "count": 3, "rules": []}]}',
		'{"version": 3, "name": "", "saved_id": "", "blocks": [{"runs": "once", "count": 0, "rules": []}]}',
		'{"version": 1, "rules": [["fly", "take_that_way", true, false]], "repeat": 0, "until_stuck": false}',
		'{"version": 1, "rules": [["dead_end", "turn_back", "yes", false]], "repeat": 0, "until_stuck": false}',
		'{"version": 2, "name": "", "saved_id": "", "blocks": [{"runs": "once", "count": 0, "rules": [["fly", "take_that_way", true, false]]}]}',
		'{"version": 2, "name": "", "saved_id": "", "blocks": [{"runs": "once", "count": 0, "rules": [["dead_end", "turn_back", "yes", false]]}]}',
		'{"version": 1, "rules": [], "repeat": 99, "until_stuck": false}',
		'{"version": 1, "rules": [], "repeat": 3, "until_stuck": true}',
		'{"version": 1, "rules": [], "repeat": 0}',
		'{"version": 1, "rules": [], "repeat": 0, "until_stuck": "no"}',
		'{"version": 1, "rules": [], "repeat": 2.5, "until_stuck": false}',
	]:
		_write(text)
		assert_false(ProgramStore.new(DIRECTORY).load_into(book), text)
		assert_true(book.same_as(starter), "unchanged after: %s" % text)


# Push review, 2026-12-19: a fixed version-1 file, as an earlier build wrote it, still
# loads, as one block (`ADR-0044`); and a save writes exactly the version-2 fields.
func test_a_fixed_version_1_file_loads_and_a_save_writes_its_fields():
	_write(
		(
			'{"version": 1, "rules": [["dead_end", "turn_back", true, false],'
			+ ' ["at_crossroads", "", false, true]], "repeat": 4, "until_stuck": false}'
		)
	)
	var book := RuleBook.new()
	assert_true(ProgramStore.new(DIRECTORY).load_into(book))
	assert_eq(book.size(), 2)
	assert_eq(book.get_rules()[1].condition, Rule.CONDITION_AT_CROSSROADS)
	assert_eq(book.get_rules()[1].action, Rule.EMPTY)
	assert_true(book.get_rules()[1].otherwise)
	assert_eq(book.get_repeat(), 4)
	assert_eq(book.block_count(), 1, "version 1 is one block")
	assert_true(ProgramStore.new(DIRECTORY).save(book))
	var saved: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(DIRECTORY.path_join(ProgramStore.FILE_NAME))
	)
	var keys: Array = saved.keys()
	keys.sort()
	var fields: Array = ProgramFile.FIELDS.duplicate()
	fields.sort()
	assert_eq(keys, fields)
	assert_eq(keys, ["blocks", "name", "saved_id", "version"], "the version-2 fields by name")
	var block_keys: Array = saved["blocks"][0].keys()
	block_keys.sort()
	assert_eq(block_keys, ["count", "rules", "runs"], "a block's fields by name")


# Push review, 2026-12-19: a file this build cannot read is set aside, not destroyed, by
# the first save.
func test_a_newer_file_is_set_aside_before_a_save():
	var newer := '{"version": 3, "blocks": []}'
	_write(newer)
	var book := RuleBook.starter()
	assert_false(ProgramStore.new(DIRECTORY).load_into(book))
	assert_true(ProgramStore.new(DIRECTORY).save(book))
	assert_eq(
		FileAccess.get_file_as_string(DIRECTORY.path_join(ProgramStore.SET_ASIDE_NAME)), newer
	)
	assert_true(ProgramStore.new(DIRECTORY).load_into(RuleBook.new()), "the save loads")


# `ADR-0044`: blocks, how each runs, and where the program came from all come back.
func test_blocks_and_the_saved_id_come_back():
	var book := RuleBook.new()
	book.add(Rule.new(Rule.CONDITION_WALL_LEFT, Rule.ACTION_TURN_RIGHT))
	book.set_block_runs(0, RuleBlock.RUNS_UNTIL_STUCK)
	var second := book.add_block()
	book.set_block_runs(second, RuleBlock.RUNS_TIMES, 7)
	book.add_to_block(second, Rule.new(Rule.CONDITION_WALL_RIGHT, Rule.ACTION_STEP))
	book.add_block()
	book.saved_id = "0f3e-aa"
	assert_true(ProgramStore.new(DIRECTORY).save(book))
	var loaded := RuleBook.starter()
	assert_true(ProgramStore.new(DIRECTORY).load_into(loaded))
	assert_true(loaded.same_as(book), "three blocks, the empty one too, and the id")
	assert_eq(loaded.get_blocks()[1].count, 7)
	assert_eq(loaded.saved_id, "0f3e-aa")


# Push review, 2026-12-20: when the unreadable file cannot be set aside (here a folder with a
# file in it stands where it would go), the save stops and the newer file survives.
func test_a_save_stops_when_the_newer_file_cannot_be_set_aside() -> void:
	var newer := '{"version": 3, "blocks": []}'
	_write(newer)
	var aside := ProjectSettings.globalize_path(DIRECTORY.path_join(ProgramStore.SET_ASIDE_NAME))
	DirAccess.make_dir_recursive_absolute(aside)
	var keep := FileAccess.open(aside.path_join("keep.txt"), FileAccess.WRITE)
	keep.close()
	assert_false(ProgramStore.new(DIRECTORY).save(RuleBook.starter()), "the save stops")
	assert_push_error("cannot set")
	assert_push_error("not saving over it")
	assert_eq(FileAccess.get_file_as_string(DIRECTORY.path_join(ProgramStore.FILE_NAME)), newer)
	DirAccess.remove_absolute(aside.path_join("keep.txt"))
	DirAccess.remove_absolute(aside)
