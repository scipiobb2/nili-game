extends Node2D
class_name HeroView

@export var tile_size: float = 64.0
@export var hero_color: Color = Color(0.98, 0.78, 0.15)
## A dark ring, so the hero stands out on the light floor.
@export var outline_color: Color = Color(0.1, 0.1, 0.12)
@export_range(0.0, 1.0, 0.01) var bonk_offset_ratio: float = 0.12
@export_range(0.0, 1.0, 0.01) var bonk_out_duration: float = 0.06
@export_range(0.0, 1.0, 0.01) var bonk_return_duration: float = 0.08

## Every tile the hero is put on or walks through, in order, as soon as the move is known,
## so the lamp's memory never depends on how fast the walk is drawn (`ADR-0038`).
signal tiles_entered(tiles: Array[Vector2i])

## The coin or spinner of a "pick a way" roll, drawn above the hero (block 4.22).
var chance_view := ChanceView.new()
var _grid_position := GridPos.new(0, 0)
## The way the hero faces, drawn as a nose on its rim (block 4.25); none drawn for zero.
var _facing := Vector2i.ZERO
var _base_position := Vector2.ZERO
var _bonk_tween: Tween
var _walk_tween: Tween


## The coin view is a child from the start, so it is freed with the hero even when the hero
## never enters the scene (a leak otherwise, 2026-12-19).
func _init() -> void:
	chance_view.visible = false
	chance_view.z_index = 1
	add_child(chance_view)


func set_grid_position(_position: GridPos) -> void:
	tiles_entered.emit([Vector2i(_position.x, _position.y)] as Array[Vector2i])
	_grid_position = GridPos.new(_position.x, _position.y)
	_base_position = _grid_to_local(_grid_position)
	_cancel_bonk()
	if _walk_tween != null and _walk_tween.is_running():
		_walk_tween.kill()
	self.position = _base_position
	queue_redraw()


## Walks through tiles one by one (reflex moves), ending on the last; the grid position
## is the last tile at once, so game logic never waits for the animation.
func move_along(tiles: Array[GridPos], seconds_per_tile: float) -> void:
	var entered: Array[Vector2i] = []
	for tile in tiles:
		entered.append(Vector2i(tile.x, tile.y))
	tiles_entered.emit(entered)
	_cancel_bonk()
	if _walk_tween != null and _walk_tween.is_running():
		_walk_tween.kill()
	_grid_position = GridPos.new(tiles[-1].x, tiles[-1].y)
	_base_position = _grid_to_local(_grid_position)
	if seconds_per_tile <= 0.0 or not is_inside_tree():
		position = _base_position
		return
	_walk_tween = create_tween()
	for tile in tiles:
		_walk_tween.tween_property(self, "position", _grid_to_local(tile), seconds_per_tile)


## Turns the drawn hero to face `way` (block 4.25).
func set_facing(way: Vector2i) -> void:
	_facing = way
	queue_redraw()


func get_facing() -> Vector2i:
	return _facing


func get_grid_position() -> GridPos:
	return GridPos.new(_grid_position.x, _grid_position.y)


func _grid_to_local(pos: GridPos) -> Vector2:
	return Vector2((pos.x + 0.5) * tile_size, (pos.y + 0.5) * tile_size)


func play_bonk(direction: Vector2i) -> void:
	if direction == Vector2i.ZERO:
		return

	var offset := Vector2(direction.x, direction.y) * tile_size * bonk_offset_ratio
	_cancel_bonk()
	self.position = _base_position

	_bonk_tween = create_tween()
	_bonk_tween.set_trans(Tween.TRANS_SINE)
	_bonk_tween.set_ease(Tween.EASE_OUT)
	_bonk_tween.tween_property(self, "position", _base_position + offset, bonk_out_duration)
	_bonk_tween.tween_property(self, "position", _base_position, bonk_return_duration)
	_bonk_tween.finished.connect(_on_bonk_finished)


func _cancel_bonk() -> void:
	if _bonk_tween != null and _bonk_tween.is_running():
		_bonk_tween.kill()
	_bonk_tween = null


func _on_bonk_finished() -> void:
	_bonk_tween = null
	self.position = _base_position


func _draw() -> void:
	var radius := tile_size * 0.3
	var rim := radius + maxf(tile_size * 0.06, 1.5)
	draw_circle(Vector2.ZERO, rim, outline_color)
	draw_circle(Vector2.ZERO, radius, hero_color)
	if _facing != Vector2i.ZERO:
		# A dark nose on the rim: the facing reads by shape, not colour.
		var way := Vector2(_facing)
		var across := Vector2(-way.y, way.x) * rim * 0.45
		draw_colored_polygon(
			PackedVector2Array(
				[way * rim * 1.4, way * rim * 0.75 + across, way * rim * 0.75 - across]
			),
			outline_color
		)
