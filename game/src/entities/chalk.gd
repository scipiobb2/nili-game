extends RefCounted
class_name Chalk
## Chalk marks on the floor: the hero's memory of tiles that lead nowhere (experiment E3,
## `design/concept.md`). A set of tiles, the first data structure the player meets. Rules
## treat a marked tile like a wall; the player can still walk onto it by hand.

var _marks := {}


func mark(tile: Vector2i) -> void:
	_marks[tile] = true


func is_marked(tile: Vector2i) -> bool:
	return _marks.has(tile)


## The marked tiles, sorted so their order is the same on every run.
func get_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for tile in _marks:
		tiles.append(tile)
	tiles.sort_custom(
		func(a: Vector2i, b: Vector2i): return a.y < b.y or (a.y == b.y and a.x < b.x)
	)
	return tiles


func clear() -> void:
	_marks.clear()
