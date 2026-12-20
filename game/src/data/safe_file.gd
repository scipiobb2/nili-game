extends RefCounted
class_name SafeFile
## Writes a file whole or not at all: the text goes to a temporary file of its own, is
## checked, and only then replaces the old file (push review, 2026-12-19). Used by the
## program files (`ProgramStore`, `ProgramLibrary`).

var _ids := UuidSource.new()


## Writes `text` to `path`, making its folder when needed.
##
## Returns:
##     Whether the file now holds `text`; on failure the old file is left as it was.
func write(path: String, text: String) -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	# A temporary file of its own, so two open games never write into the same one.
	var temporary := "%s.%s.new" % [path, _ids.next()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_error("SafeFile: cannot write %s" % temporary)
		return false
	var written := file.store_string(text)
	file.flush()
	var error := file.get_error()
	file.close()
	if not written or error != OK:
		push_error(
			"SafeFile: writing %s failed (error %d); the old file stays" % [temporary, error]
		)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		return false
	var renamed := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path)
	)
	if renamed != OK:
		push_error("SafeFile: cannot replace %s (error %d)" % [path, renamed])
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		return false
	return true
