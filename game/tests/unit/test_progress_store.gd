extends GutTest
## The honey jars' saved total (`ADR-0033`, requirement R13): versioned, survives a reload,
## and a missing or damaged file counts as zero.

const DIRECTORY := "user://test_progress"


func before_each():
	_remove()


func after_all():
	_remove()


func _store() -> ProgressStore:
	return ProgressStore.new(DIRECTORY)


func _remove() -> void:
	var absolute := ProjectSettings.globalize_path(DIRECTORY)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute("%s/%s" % [absolute, file])
		DirAccess.remove_absolute(absolute)


func test_no_file_means_no_honey():
	assert_eq(_store().get_honey(), 0)


func test_jars_add_up_and_survive_a_reload():
	var store := _store()
	assert_eq(store.add_honey(2), 2)
	assert_eq(store.add_honey(3), 5, "a retry earns again")
	assert_eq(_store().get_honey(), 5, "a new store reads the saved total")


func test_the_file_has_a_version():
	_store().add_honey(1)
	var saved: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(DIRECTORY.path_join(ProgressStore.FILE_NAME))
	)
	assert_eq(int(saved.get("version", -1)), ProgressStore.VERSION)
	assert_eq(int(saved.get("honey", -1)), 1)


func test_a_damaged_file_or_a_missing_field_counts_as_zero():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY))
	var path := DIRECTORY.path_join(ProgressStore.FILE_NAME)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	assert_eq(_store().get_honey(), 0, "damaged")
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"version": 1}')
	file.close()
	assert_eq(_store().get_honey(), 0, "no honey field")


func test_reset_clears_the_total():
	var store := _store()
	store.add_honey(4)
	store.reset()
	assert_eq(_store().get_honey(), 0)


# Push review, 2026-12-08: a missing version, another version or a part jar counts 0.
func test_a_wrong_version_or_a_part_jar_counts_as_zero():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY))
	var path := DIRECTORY.path_join(ProgressStore.FILE_NAME)
	for text in ['{"honey": 7}', '{"version": 2, "honey": 7}', '{"version": 1, "honey": 2.5}']:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		assert_eq(_store().get_honey(), 0, text)


# Push review, 2026-12-08: a second open game's jars are not overwritten.
func test_adding_reads_the_file_again_first():
	var first := _store()
	var second := _store()
	first.add_honey(2)
	second.add_honey(3)
	assert_eq(first.add_honey(1), 6, "2 + 3 + 1, not 2 + 1")


# Push review, 2026-12-08: a save leaves no temporary file behind.
func test_a_save_replaces_the_file_and_leaves_no_temporary_one():
	_store().add_honey(1)
	var path := DIRECTORY.path_join(ProgressStore.FILE_NAME)
	assert_true(FileAccess.file_exists(path))
	assert_false(FileAccess.file_exists(path + ProgressStore.TEMPORARY_SUFFIX))
