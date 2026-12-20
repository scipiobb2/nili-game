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
	]:
		_write(text)
		assert_false(ProgramStore.new(DIRECTORY).load_into(book), text)
		assert_true(book.same_as(starter), "unchanged after: %s" % text)
