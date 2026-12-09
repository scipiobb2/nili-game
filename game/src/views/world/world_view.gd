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
## The route and its selected stretch as tiles; pixels are worked out when drawing, so a
## window resize (a new `tile_size`) redraws them in place.
var _route_tiles: Array[GridPos] = []
var _highlight_tiles: Array[GridPos] = []
## The route line (E3 B): told apart from walls and chalk by being a line; the selected
## stretch is drawn thicker.
@export var route_color: Color = Color(0.85, 0.45, 0.1)
@export var highlight_color: Color = Color(0.05, 0.05, 0.08)
## Chalk marks are drawn as a cross: a shape, not a colour.
@export var chalk_color: Color = Color(0.35, 0.33, 0.4)

## No tile to outline as the way back: before the first move, or after a restart.
const NO_WAY_BACK := Vector2i(-1, -1)
## How far the way back's dashed outline sits inside its tile, as a share of the tile.
const WAY_BACK_INSET := 0.12

var _way_back := NO_WAY_BACK


func set_world(world: GridWorld) -> void:
	_world = world
	_walls = world.get_walls()
	_way_back = NO_WAY_BACK
	queue_redraw()


func _draw() -> void:
	if _world == null:
		return

	_draw_tiles()
	_draw_walls()
	_draw_goal()
	_draw_way_back()
	_draw_chalk()
	_draw_route()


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


## Outlines the tile the hero came from, dashed like the way back on the rule cards
## (`ADR-0030`). The caller passes the starting tile of each move as it is shown.
func set_way_back(tile: Vector2i) -> void:
	_way_back = tile
	queue_redraw()


func clear_way_back() -> void:
	set_way_back(NO_WAY_BACK)


func get_way_back() -> Vector2i:
	return _way_back


func _draw_way_back() -> void:
	if _way_back == NO_WAY_BACK:
		return
	var inset := tile_size * WAY_BACK_INSET
	var rect := Rect2(
		Vector2(_way_back.x * tile_size + inset, _way_back.y * tile_size + inset),
		Vector2(tile_size - 2 * inset, tile_size - 2 * inset)
	)
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end]
	corners.append(Vector2(rect.position.x, rect.end.y))
	var width := maxf(tile_size * 0.04, 1.5)
	var dash := maxf(tile_size * 0.1, 3.0)
	for side in 4:
		draw_dashed_line(corners[side], corners[(side + 1) % 4], chalk_color, width, dash)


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


## Shows the route as a line through tile centres, and a selected stretch thicker.
func set_route(tiles: Array[GridPos], highlight: Array[GridPos] = []) -> void:
	_route_tiles = tiles.duplicate()
	_highlight_tiles = highlight.duplicate()
	queue_redraw()


## The route's points in pixels at the current tile size.
func get_route_points() -> PackedVector2Array:
	return _centres(_route_tiles)


func _centres(tiles: Array[GridPos]) -> PackedVector2Array:
	var points := PackedVector2Array()
	for tile in tiles:
		points.append(Vector2((tile.x + 0.5) * tile_size, (tile.y + 0.5) * tile_size))
	return points


func _draw_route() -> void:
	var route := get_route_points()
	if route.size() > 1:
		draw_polyline(route, route_color, maxf(tile_size * 0.12, 2.0))
	var stretch := _centres(_highlight_tiles)
	if stretch.size() > 1:
		draw_polyline(stretch, highlight_color, maxf(tile_size * 0.3, 4.0))
