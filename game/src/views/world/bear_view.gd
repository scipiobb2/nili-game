extends Node2D
class_name BearView
## The bear of experiment E1: walks a handed-over route tile by tile. A placeholder shape
## (a dark brown body with two ears), told apart from the hero by shape and brightness,
## not by colour alone.

signal stepped(index: int)
signal walk_finished

@export var tile_size: float = 64.0
@export var body_color: Color = Color(0.42, 0.26, 0.14)
@export var muzzle_color: Color = Color(0.85, 0.72, 0.55)

var _tween: Tween


## Walks the route; emits `stepped` as it reaches each tile after the first, then
## `walk_finished`. With `seconds_per_step` at 0 it finishes at once (used by tests).
func walk(tiles: Array[GridPos], seconds_per_step: float) -> void:
	_stop()
	visible = true
	if tiles.is_empty():
		walk_finished.emit()
		return
	position = _to_local(tiles[0])
	if seconds_per_step <= 0.0:
		for index in range(1, tiles.size()):
			position = _to_local(tiles[index])
			stepped.emit(index)
		walk_finished.emit()
		return
	_tween = create_tween()
	for index in range(1, tiles.size()):
		_tween.tween_property(self, "position", _to_local(tiles[index]), seconds_per_step)
		_tween.tween_callback(stepped.emit.bind(index))
	_tween.tween_callback(walk_finished.emit)


func hide_bear() -> void:
	_stop()
	visible = false


func _stop() -> void:
	if _tween != null and _tween.is_running():
		_tween.kill()
	_tween = null


func _to_local(tile: GridPos) -> Vector2:
	return Vector2((tile.x + 0.5) * tile_size, (tile.y + 0.5) * tile_size)


func _draw() -> void:
	var radius := tile_size * 0.34
	draw_circle(Vector2(-radius * 0.7, -radius * 0.7), radius * 0.4, body_color)
	draw_circle(Vector2(radius * 0.7, -radius * 0.7), radius * 0.4, body_color)
	draw_circle(Vector2.ZERO, radius, body_color)
	draw_circle(Vector2(0, radius * 0.3), radius * 0.4, muzzle_color)
