extends GutTest
## The saved programs (`ProgramLibrary`, `ADR-0044`): found by id, shown by name, names
## checked, a removed program kept aside.

const DIRECTORY := "user://test_program_library"


func before_each() -> void:
	for folder in [ProgramLibrary.SAVED_FOLDER, ProgramLibrary.REMOVED_FOLDER]:
		var absolute := ProjectSettings.globalize_path(DIRECTORY.path_join(folder))
		if DirAccess.dir_exists_absolute(absolute):
			for file in DirAccess.get_files_at(absolute):
				DirAccess.remove_absolute(absolute.path_join(file))


func _book(condition: String) -> RuleBook:
	var book := RuleBook.new()
	book.add(Rule.new(condition, Rule.ACTION_TAKE_THAT_WAY))
	return book


func test_a_saved_program_loads_back_by_id_and_lists_by_name() -> void:
	var library := ProgramLibrary.new(DIRECTORY)
	var book := _book(Rule.CONDITION_DEAD_END)
	var fox := library.save_new("  Fox ", book)
	assert_ne(fox, "")
	assert_eq(book.saved_id, fox, "the current program now comes from it")
	var owl := library.save_new("owl", _book(Rule.CONDITION_ONE_WAY_ON))
	assert_eq(library.list(), [[fox, "Fox"], [owl, "owl"]], "sorted by name, spaces trimmed")
	var loaded := library.load_program(fox)
	assert_true(loaded.same_as(book))
	assert_eq(library.name_of(owl), "owl")


func test_names_are_checked() -> void:
	var library := ProgramLibrary.new(DIRECTORY)
	assert_eq(library.default_name(), "Program 1")
	var first := library.save_new(library.default_name(), _book(Rule.CONDITION_DEAD_END))
	assert_eq(library.default_name(), "Program 2")
	assert_eq(library.name_problem("   "), ProgramLibrary.NAME_EMPTY)
	assert_eq(library.name_problem("x".repeat(31)), ProgramLibrary.NAME_TOO_LONG)
	assert_eq(library.name_problem("x".repeat(30)), "")
	assert_eq(library.name_problem("program 1"), ProgramLibrary.NAME_TAKEN % "program 1")
	assert_eq(library.name_problem("Program 1", first), "", "its own name is not taken")
	assert_eq(library.save_new("PROGRAM 1", RuleBook.new()), "", "a taken name is refused")
	assert_eq(library.rename(first, "Fox"), "")
	assert_eq(library.name_of(first), "Fox")


# Design review 2026-12-19, finding 3: Save writes to the file of the program's id, never
# to one found by name, even after a rename gives another program the old name.
func test_save_over_follows_the_id_not_the_name() -> void:
	var library := ProgramLibrary.new(DIRECTORY)
	var fox_book := _book(Rule.CONDITION_DEAD_END)
	var fox := library.save_new("Fox", fox_book)
	var owl_book := _book(Rule.CONDITION_ONE_WAY_ON)
	var owl := library.save_new("Owl", owl_book)
	var owl_before := library.load_program(owl)
	assert_true(library.remove(fox))
	assert_eq(library.rename(owl, "Fox"), "")
	assert_false(library.save_over(fox_book), "the program it came from is gone")
	assert_true(library.load_program(owl).same_as(owl_before), "Owl is whole, as it was")
	assert_eq(library.load_program(owl).get_rules()[0].condition, Rule.CONDITION_ONE_WAY_ON)
	assert_true(library.has_changed(fox_book), "a program whose saved file is gone has changed")


func test_save_over_and_has_changed() -> void:
	var library := ProgramLibrary.new(DIRECTORY)
	var book := _book(Rule.CONDITION_DEAD_END)
	library.save_new("Fox", book)
	assert_false(library.has_changed(book))
	book.add(Rule.new(Rule.CONDITION_BEEN_HERE, Rule.ACTION_TURN_BACK))
	assert_true(library.has_changed(book))
	assert_true(library.save_over(book))
	assert_false(library.has_changed(book))
	assert_eq(library.name_of(book.saved_id), "Fox", "the name is kept")


func test_a_removed_program_is_kept_aside_and_a_strange_id_opens_nothing() -> void:
	var library := ProgramLibrary.new(DIRECTORY)
	var fox := library.save_new("Fox", _book(Rule.CONDITION_DEAD_END))
	assert_true(library.remove(fox))
	assert_eq(library.list(), [])
	var aside := DIRECTORY.path_join(ProgramLibrary.REMOVED_FOLDER).path_join(fox + ".json")
	assert_true(FileAccess.file_exists(aside), "kept in the removed folder")
	assert_null(library.load_program("../current"))
	assert_null(library.load_program(""))
	assert_false(library.remove("../current"))
