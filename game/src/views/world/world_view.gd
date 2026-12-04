extends Node2D
class_name WorldView

@export var tile_size: float = 64.0
## Dark walls on a light, paper-like floor, as in a maze book; the contrast holds in
## greyscale, and the exit is marked by a flag shape, not by colour alone.
@export var tile_color: Color = Color(0.93, 0.91, 0.85)
@export var grid_line_color: Color = Color(0.84, 0.82, 0.76)
@export var wall_color: Color = Color(0.16, 0.16, 0.22)
@export var goal_color: Color = Color(0.20, 0.55, 0.85)
@export var flag_color: Color = Color(1.0, 1.0, 1.0)
## Grid lines only when tiles are big enough to need them.
@export var min_tile_for_grid: float = 24.0

var _world: GridWorld
var _walls: Array[Vector2i] = []
var _chalk: Array[Vector2i] = []
## Chalk marks are drawn as a cross: a shape, not a colour.
@export var chalk_color: Color = Color(0.35, 0.33, 0.4)


func set_world(world: GridWorld) -> void:
	_world = world
	_walls = world.get_walls()
	queue_redraw()


func _draw() -> void:
	if _world == null:
		return

	_draw_tiles()
	_draw_walls()
	_draw_goal()
	_draw_chalk()


func _draw_tiles() -> void:
	var full_width := _world.width * tile_size
	var full_height := _world.height * tile_size

	var total_rect := Rect2(0, 0, full_width, full_height)
	draw_rect(total_rect, tile_color, true)

	var lines := PackedVector2Array()

	for x in range(_world.width + 1):
		var x_px := x * tile_size
		lines.append(Vector2(x_px, 0))
		lines.append(Vector2(x_px, full_height))

	for y in range(_world.height + 1):
		var y_px := y * tile_size
		lines.append(Vector2(0, y_px))
		lines.append(Vector2(full_width, y_px))

	if not lines.is_empty() and tile_size >= min_tile_for_grid:
		draw_multiline(lines, grid_line_color)


func _draw_walls() -> void:
	for wall in _walls:
		var rect := Rect2(
			Vector2(wall.x * tile_size, wall.y * tile_size), Vector2(tile_size, tile_size)
		)
		draw_rect(rect, wall_color, true)


func _draw_goal() -> void:
	var goal := _world.goal
	var rect := Rect2(
		Vector2(goal.x * tile_size, goal.y * tile_size), Vector2(tile_size, tile_size)
	)
	draw_rect(rect, goal_color, true)
	var pole_x := rect.position.x + tile_size * 0.3
	var top := rect.position.y + tile_size * 0.15
	var bottom := rect.position.y + tile_size * 0.85
	draw_line(
		Vector2(pole_x, top), Vector2(pole_x, bottom), flag_color, maxf(tile_size * 0.08, 1.0)
	)
	var flag := PackedVector2Array(
		[
			Vector2(pole_x, top),
			Vector2(rect.position.x + tile_size * 0.8, top + tile_size * 0.17),
			Vector2(pole_x, top + tile_size * 0.34),
		]
	)
	draw_colored_polygon(flag, flag_color)


## Shows the hero's chalk marks (experiment E3).
func set_chalk(tiles: Array[Vector2i]) -> void:
	_chalk = tiles.duplicate()
	queue_redraw()


func _draw_chalk() -> void:
	var inset := tile_size * 0.25
	var width := maxf(tile_size * 0.1, 1.5)
	for tile in _chalk:
		var corner := Vector2(tile.x * tile_size, tile.y * tile_size)
		var a := corner + Vector2(inset, inset)
		var b := corner + Vector2(tile_size - inset, tile_size - inset)
		draw_line(a, b, chalk_color, width)
		draw_line(Vector2(b.x, a.y), Vector2(a.x, b.y), chalk_color, width)
