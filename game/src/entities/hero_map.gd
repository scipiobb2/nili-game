extends RefCounted
class_name HeroMap
## The hero's map (block 4.32, `ADR-0047`): every tile its lamp has lit on this run, and what
## each is. What the lamp has shown is what the hero knows; the remembered lamp on screen
## draws it. The core keeps it beside the breadcrumbs; it grows only through `ManualPlay`'s
## map events, so a run and its replay know the same tiles (core-rule 9).

const KIND_FLOOR := "floor"
const KIND_WALL := "wall"
const KIND_EXIT := "exit"

## Each known tile (`Vector2i`) and its kind.
var _known := {}


## Adds the lit tiles the map did not know yet.
##
## Args:
##     world: The maze, to say what each tile is.
##     lit: The lit tiles, as keys (`Lamp.lit_tiles`).
## Returns:
##     The tiles newly known, sorted by row, then column, so the order is the same on every
##     run.
func learn(world: GridWorld, lit: Dictionary) -> Array[Vector2i]:
	var added: Array[Vector2i] = []
	for tile in lit:
		if _known.has(tile):
			continue
		_known[tile] = _kind_in(world, tile)
		added.append(tile)
	added.sort_custom(HeroMap.reads_before)
	return added


## Whether the hero knows `tile`.
func knows(tile: Vector2i) -> bool:
	return _known.has(tile)


## What `tile` is, or "" when the hero does not know it.
func kind_of(tile: Vector2i) -> String:
	return _known.get(tile, "")


## A copy of every known tile and its kind, so a caller cannot change the map.
func get_known() -> Dictionary:
	return _known.duplicate()


func size() -> int:
	return _known.size()


func clear() -> void:
	_known.clear()


## The reading order of tiles: by row, then by column.
static func reads_before(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


static func _kind_in(world: GridWorld, tile: Vector2i) -> String:
	if world.is_wall(tile):
		return KIND_WALL
	if world.is_goal(GridPos.new(tile.x, tile.y)):
		return KIND_EXIT
	return KIND_FLOOR
