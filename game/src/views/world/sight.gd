extends RefCounted
class_name Sight
## What the player sees of the maze (`ADR-0038`, a prototype for the owner): the whole map,
## or only what the hero's lamp lights, remembered or not. A view matter only: the hero's
## rules and the run do not change with it (core-rule 9).

enum Mode {
	## The whole maze, as before (`ADR-0011`).
	FULL,
	## Lit tiles stay on the map once seen, dimmed when the lamp moves on.
	LAMP_REMEMBERED,
	## Only what the lamp lights now.
	LAMP_ONLY,
}

const MODE_NAMES := {
	Mode.FULL: "full map",
	Mode.LAMP_REMEMBERED: "lamp, remembered",
	Mode.LAMP_ONLY: "lamp only",
}

var mode: Mode
var _lamp: Lamp
var _lit := {}
var _seen := {}
var _all_revealed := false


func _init(_mode: Mode = Mode.FULL, lamp: Lamp = Lamp.new(2)):
	mode = _mode
	_lamp = lamp


func describe() -> String:
	if mode == Mode.FULL:
		return MODE_NAMES[mode]
	return "%s, %d" % [MODE_NAMES[mode], _lamp.radius]


## The lamp is at `tile` now.
func look_from(world: GridWorld, tile: Vector2i) -> void:
	_lit = _lamp.lit_tiles(world, tile)
	for lit_tile in _lit:
		_seen[lit_tile] = true


## Remembers what the lamp lights from a tile the hero walked through, without moving the
## lamp there: the lamp moves with the drawing, memory with the walk.
func remember_from(world: GridWorld, tile: Vector2i) -> void:
	for lit_tile in _lamp.lit_tiles(world, tile):
		_seen[lit_tile] = true


## Keeps what an earlier sight on the same run had seen, and its exit reveal, so changing
## the lamp's size or mode never hides the map (design review, 2026-12-19).
func carry_over(previous: Sight) -> void:
	_seen = previous._seen.duplicate()
	_all_revealed = previous._all_revealed


## Forget everything seen, for a restart or a new maze.
func reset() -> void:
	_lit = {}
	_seen = {}
	_all_revealed = false


## Show the whole maze, as at the exit.
func reveal_all() -> void:
	_all_revealed = true


## Whether a tile is hidden.
func is_hidden(tile: Vector2i) -> bool:
	if mode == Mode.FULL or _all_revealed or _lit.has(tile):
		return false
	return mode == Mode.LAMP_ONLY or not _seen.has(tile)


## Whether a tile is shown dimmed: seen before, not lit now.
func is_dimmed(tile: Vector2i) -> bool:
	if mode != Mode.LAMP_REMEMBERED or _all_revealed:
		return false
	return _seen.has(tile) and not _lit.has(tile)
