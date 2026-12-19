extends GutTest
class_name GoldenTest
## Base for golden tests: compares a test's output with a stored file.
##
## To regenerate after an intended change: run the suite with NILI_REGENERATE_GOLDEN=1.
## The test then rewrites the file and still fails, so a regeneration can never pass as a
## green run. Rerun without the variable and review the diff.

const REGENERATE_ENV := "NILI_REGENERATE_GOLDEN"


## Compares `actual` with the golden file, or rewrites the file when regenerating.
##
## Args:
##     actual: The text the test produced.
##     golden_path: The `res://` path of the stored file.
func compare_with_golden(actual: String, golden_path: String) -> void:
	var golden_file := ProjectSettings.globalize_path(golden_path)
	if OS.get_environment(REGENERATE_ENV) == "1":
		var file := FileAccess.open(golden_file, FileAccess.WRITE)
		assert(file != null, "Cannot write %s" % golden_file)
		file.store_string(actual)
		file.close()
		fail_test(
			"Regenerated %s. Rerun without %s and review the diff." % [golden_path, REGENERATE_ENV]
		)
		return
	if not FileAccess.file_exists(golden_file):
		fail_test("Missing %s. Run once with %s=1 to create it." % [golden_path, REGENERATE_ENV])
		return
	assert_eq(actual, FileAccess.get_file_as_string(golden_file), "output matches %s" % golden_path)
