extends RefCounted
class_name Sight
## What the player sees of the maze (`ADR-0038`, `ADR-0046`): the whole map, or the lamp,
## remembered or not. The remembered tiles are the hero's map, kept in the core (`ADR-0047`);
## the mode only decides what is drawn, never what the hero knows (core-rule 9).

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


## The lamp is at `tile` now: what it lights is drawn bright. It remembers nothing itself;
## what stays on the map is the hero's map (`ADR-0047`), given by `learn` and `set_known`.
func look_from(world: GridWorld, tile: Vector2i) -> void:
	_lit = _lamp.lit_tiles(world, tile)


## The hero's map learned these tiles (a `map_grew` event, shown as it plays back).
func learn(tiles: Array[Vector2i]) -> void:
	for tile in tiles:
		_seen[tile] = true


## The hero's map as the core holds it now, in place of what was shown.
##
## Args:
##     known: The core's known tiles, as keys (`ManualPlay.get_known`).
func set_known(known: Dictionary) -> void:
	_seen = {}
	for tile in known:
		_seen[tile] = true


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
