extends RefCounted
class_name EditHistory
## The editor's undo (`ADR-0041`): copies of the program as it was before each edit, newest
## last, at most `limit` of them. Undo hands back the newest copy; the panel restores the
## book from it.

var _limit: int
var _before: Array[RuleBook] = []


func _init(limit: int) -> void:
	assert(limit > 0, "An undo history needs room for at least one edit")
	_limit = limit


## Keeps a copy of `book` as it is before an edit. The oldest copy goes when the history is
## full.
func remember(book: RuleBook) -> void:
	_before.append(book.copy())
	while _before.size() > _limit:
		_before.pop_front()


## Drops the newest copy: the edit it was kept for changed nothing.
func forget_last() -> void:
	if not _before.is_empty():
		_before.pop_back()


func can_undo() -> bool:
	return not _before.is_empty()


## The program as it was before the last edit, taken off the history; null when there is
## nothing to undo.
func undo() -> RuleBook:
	if _before.is_empty():
		return null
	return _before.pop_back()


func size() -> int:
	return _before.size()


func clear() -> void:
	_before.clear()
