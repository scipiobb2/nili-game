extends RefCounted
class_name Crumbs
## Breadcrumbs (catalogue K1, block 4.23): every tile the hero stands on gets a crumb, the
## start included, by hand or by a rule. The game keeps how many times the hero has
## arrived on each tile, so "I was here before" (W8) can ask about visits before this one.
## Written for her, automatically; she reads it.

var _visits := {}


## The hero has arrived on `tile` (or starts on it).
func drop(tile: Vector2i) -> void:
	_visits[tile] = _visits.get(tile, 0) + 1


## How many times the hero has arrived on `tile`; 0 for never.
func visits(tile: Vector2i) -> int:
	return _visits.get(tile, 0)


## The tiles with a crumb, sorted so their order is the same on every run.
func get_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for tile in _visits:
		tiles.append(tile)
	tiles.sort_custom(
		func(a: Vector2i, b: Vector2i): return a.y < b.y or (a.y == b.y and a.x < b.x)
	)
	return tiles


func clear() -> void:
	_visits.clear()
