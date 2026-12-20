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
		'{"version": 1, "rules": [["fly", "take_that_way", true, false]]}',
		'{"version": 1, "rules": [["dead_end", "turn_back", "yes", false]]}',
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
# loads; and a save writes exactly the version-1 fields.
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
	assert_true(ProgramStore.new(DIRECTORY).save(book))
	var saved: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(DIRECTORY.path_join(ProgramStore.FILE_NAME))
	)
	var keys: Array = saved.keys()
	keys.sort()
	var fields: Array = ProgramStore.FIELDS.duplicate()
	fields.sort()
	assert_eq(keys, fields)


# Push review, 2026-12-19: a file this build cannot read is set aside, not destroyed, by
# the first save.
func test_a_newer_file_is_set_aside_before_a_save():
	var newer := '{"version": 2, "blocks": []}'
	_write(newer)
	var book := RuleBook.starter()
	assert_false(ProgramStore.new(DIRECTORY).load_into(book))
	assert_true(ProgramStore.new(DIRECTORY).save(book))
	assert_eq(
		FileAccess.get_file_as_string(DIRECTORY.path_join(ProgramStore.SET_ASIDE_NAME)), newer
	)
	assert_true(ProgramStore.new(DIRECTORY).load_into(RuleBook.new()), "the save loads")
