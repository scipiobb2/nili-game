extends Node2D
class_name WorldView

@export var tile_size: float = 64.0
## How floor and walls look (`ADR-0037`): dark walls on a light floor, as in a maze book;
## the contrast holds in greyscale. The exit is marked by a flag shape, not by colour alone.
const DEFAULT_STYLE_PATH := "res://src/data/styles/blocks.tres"
@export var style: MazeStyle
@export var goal_color: Color = Color(0.20, 0.55, 0.85)
## What the lamp has not lit (`ADR-0038`): near black, and a dimming veil over tiles seen
## before but not lit now.
@export var fog_color: Color = Color(0.08, 0.08, 0.1)
@export var dim_color: Color = Color(0.08, 0.08, 0.1, 0.5)
@export var flag_color: Color = Color(1.0, 1.0, 1.0)
## Grid lines only when tiles are big enough to need them.
@export var min_tile_for_grid: float = 24.0

var _world: GridWorld
var _walls: Array[Vector2i] = []
var _chalk: Array[Vector2i] = []
## Breadcrumbs (block 4.23): every tile the hero view has entered since the last
## `clear_crumbs`, so the board shows exactly the walk that was shown.
var _crumbs := {}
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
## A crumb: a small dot, told apart from chalk's cross by its shape.
@export var crumb_color: Color = Color(0.55, 0.42, 0.25)
const CRUMB_RADIUS_SHARE := 0.09
const CRUMB_MIN_RADIUS := 2.0

## No tile to outline as the way back: before the first move, or after a restart.
const NO_WAY_BACK := Vector2i(-1, -1)
## How far the way back's dashed outline sits inside its tile, as a share of the tile.
const WAY_BACK_INSET := 0.12

var _way_back := NO_WAY_BACK
var _painter: WallPainter
var _sight := Sight.new()
var _view := ViewAngle.new(ViewAngle.Kind.TOP, Transform2D.IDENTITY, 0.0)
## The hero view the lamp follows (`watch_hero`), cached so no frame looks it up.
var _hero: HeroView

## The board's layers, drawn in the order `draw_layers` gives.
const LAYER_TILES := "tiles"
const LAYER_WALLS := "walls"
const LAYER_RAISED_WALLS := "raised walls"
const LAYER_GOAL := "goal"
const LAYER_WAY_BACK := "way back"
const LAYER_CHALK := "chalk"
const LAYER_CRUMBS := "crumbs"
const LAYER_ROUTE := "route"
const LAYER_FOG := "fog"
## The tile the lamp was last at; it follows the hero view as it walks.
var _lamp_tile := NO_WAY_BACK


func _ensure_style() -> void:
	if style == null:
		style = load(DEFAULT_STYLE_PATH)
	if _painter == null:
		_painter = WallPainter.for_style(style)


func set_world(world: GridWorld) -> void:
	_world = world
	_walls = world.get_walls()
	_way_back = NO_WAY_BACK
	_crumbs.clear()
	_ensure_style()
	reset_sight()


## Draws the maze in another style; the maze itself does not change.
func set_style(new_style: MazeStyle) -> void:
	style = new_style
	_painter = WallPainter.for_style(style)
	queue_redraw()


## Switches what the player sees (`ADR-0038`), keeping what was seen and the exit's
## reveal; the lamp lights again from where the hero stands at the next frame.
func set_sight(sight: Sight) -> void:
	sight.carry_over(_sight)
	_sight = sight
	_lamp_tile = NO_WAY_BACK
	queue_redraw()


func get_sight() -> Sight:
	return _sight


## Forgets what the lamp has shown, for a restart or a new maze.
func reset_sight() -> void:
	# The lamp moves to the hero at the next frame, once the hero view stands where the
	# new run starts; lighting it now would remember the old run's tile.
	_sight.reset()
	_lamp_tile = NO_WAY_BACK
	queue_redraw()


## Shows the whole maze, as when the hero reaches the exit.
func reveal_all() -> void:
	_sight.reveal_all()
	queue_redraw()


func _process(_delta: float) -> void:
	_follow_hero()


## Follows a hero view: the lamp's bright light moves with it as it is drawn walking, and
## every tile it walks through gets its crumb at once, however fast the walk is drawn (push
## review, 2026-12-19). What stays on the map is the core's (`learn_tiles`, `show_known`).
## The scene's caller wires it once.
func watch_hero(hero: HeroView) -> void:
	_hero = hero
	hero.tiles_entered.connect(_on_hero_tiles_entered)


func _on_hero_tiles_entered(tiles: Array[Vector2i]) -> void:
	for tile in tiles:
		_crumbs[tile] = true
	queue_redraw()


## The hero's map learned these tiles (a `map_grew` event as it plays back, `ADR-0047`), in
## every sight mode; the mode decides what is drawn.
func learn_tiles(tiles: Array[Vector2i]) -> void:
	_sight.learn(tiles)
	queue_redraw()


## Shows the hero's map as the core holds it now: after a key move, a restart, a new maze or
## a new reach, when nothing is playing back.
func show_known(known: Dictionary) -> void:
	_sight.set_known(known)
	queue_redraw()


## Moves the lamp to the hero view's tile as it walks, including mid-walk.
func _follow_hero() -> void:
	if _world == null or _sight.mode == Sight.Mode.FULL or tile_size <= 0.0 or _hero == null:
		return
	var tile := Vector2i((_hero.position / tile_size).floor())
	if tile == _lamp_tile:
		return
	_lamp_tile = tile
	_sight.look_from(_world, tile)
	queue_redraw()


func _draw() -> void:
	if _world == null:
		return
	_ensure_style()

	for layer in draw_layers():
		match layer:
			LAYER_TILES:
				_draw_tiles()
			LAYER_WALLS:
				_painter.paint(self, _walls, tile_size, style)
			LAYER_RAISED_WALLS:
				_painter.paint_raised(
					self, raised_walls_in_order(), tile_size, style, _view.wall_lift(tile_size)
				)
			LAYER_GOAL:
				_draw_goal()
			LAYER_WAY_BACK:
				_draw_way_back()
			LAYER_CRUMBS:
				_draw_crumbs()
			LAYER_CHALK:
				_draw_chalk()
			LAYER_ROUTE:
				_draw_route()
			LAYER_FOG:
				_draw_fog()


## The order the board is drawn in. Flat: as before. Standing walls (`ADR-0039`): the floor
## and fog first, then the walls far first, so they cover the floor behind them (walls the
## lamp hides are left out, or their tops would show through the fog), then chalk and the
## route on top, so a wall never hides what she needs to read (push review, 2026-12-19).
func draw_layers() -> Array[String]:
	if not draws_raised_walls():
		return [
			LAYER_TILES,
			LAYER_WALLS,
			LAYER_GOAL,
			LAYER_WAY_BACK,
			LAYER_CRUMBS,
			LAYER_CHALK,
			LAYER_ROUTE,
			LAYER_FOG
		]
	return [
		LAYER_TILES,
		LAYER_GOAL,
		LAYER_WAY_BACK,
		LAYER_FOG,
		LAYER_RAISED_WALLS,
		LAYER_CRUMBS,
		LAYER_CHALK,
		LAYER_ROUTE
	]


## Turns the drawing to another angle (`ADR-0039`); the caller places and sizes it.
func set_view(view: ViewAngle) -> void:
	_view = view
	queue_redraw()


func get_view() -> ViewAngle:
	return _view


## Whether walls are drawn standing up: a tilted view and a painter that can.
func draws_raised_walls() -> bool:
	_ensure_style()
	return not _view.is_flat() and _painter.can_raise()


## The walls to draw standing up: those the lamp shows, far ones first.
func raised_walls_in_order() -> Array[Vector2i]:
	var shown: Array[Vector2i] = []
	for wall in _walls:
		if not _sight.is_hidden(wall):
			shown.append(wall)
	var view := _view
	var half := Vector2(0.5, 0.5)
	shown.sort_custom(
		func(a: Vector2i, b: Vector2i):
			var depth_a := view.depth(Vector2(a) + half)
			var depth_b := view.depth(Vector2(b) + half)
			return depth_a < depth_b or (depth_a == depth_b and a.x < b.x)
	)
	return shown


func _draw_fog() -> void:
	if _sight.mode == Sight.Mode.FULL:
		return
	var size := Vector2(tile_size, tile_size)
	for y in _world.height:
		for x in _world.width:
			var tile := Vector2i(x, y)
			if _sight.is_hidden(tile):
				draw_rect(Rect2(Vector2(tile) * tile_size, size), fog_color, true)
			elif _sight.is_dimmed(tile):
				draw_rect(Rect2(Vector2(tile) * tile_size, size), dim_color, true)


func _draw_tiles() -> void:
	var full_width := _world.width * tile_size
	var full_height := _world.height * tile_size

	var total_rect := Rect2(0, 0, full_width, full_height)
	draw_rect(total_rect, style.floor_color, true)

	var lines := PackedVector2Array()

	for x in range(_world.width + 1):
		var x_px := x * tile_size
		lines.append(Vector2(x_px, 0))
		lines.append(Vector2(x_px, full_height))

	for y in range(_world.height + 1):
		var y_px := y * tile_size
		lines.append(Vector2(0, y_px))
		lines.append(Vector2(full_width, y_px))

	if not lines.is_empty() and style.show_grid and tile_size >= min_tile_for_grid:
		draw_multiline(lines, style.grid_line_color)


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


## Takes the crumbs away: a restart or a new maze (block 4.23).
func clear_crumbs() -> void:
	_crumbs.clear()
	queue_redraw()


## The tiles with a crumb on the board, sorted.
func get_crumbs() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for tile in _crumbs:
		tiles.append(tile)
	tiles.sort_custom(
		func(a: Vector2i, b: Vector2i): return a.y < b.y or (a.y == b.y and a.x < b.x)
	)
	return tiles


func _draw_crumbs() -> void:
	var radius := maxf(tile_size * CRUMB_RADIUS_SHARE, CRUMB_MIN_RADIUS)
	for tile in _crumbs:
		if _sight.is_hidden(tile):
			continue
		# Off centre, so the hero standing on a tile does not hide its crumb.
		var at := Vector2((tile.x + 0.25) * tile_size, (tile.y + 0.75) * tile_size)
		draw_circle(at, radius, crumb_color)


## Shows the hero's chalk marks (experiment E3).
func set_chalk(tiles: Array[Vector2i]) -> void:
	_chalk = tiles.duplicate()
	queue_redraw()


func _draw_chalk() -> void:
	var inset := tile_size * 0.25
	var width := maxf(tile_size * 0.1, 1.5)
	for tile in _chalk:
		# Over standing walls the fog is already drawn, so chalk in the dark is left out.
		if _sight.is_hidden(tile):
			continue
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
