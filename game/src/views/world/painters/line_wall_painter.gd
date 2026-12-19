extends WallPainter
class_name LineWallPainter
## Walls as strokes, as in a maze book: each wall tile's centre is a joint, joined to the
## wall tiles to its right and below. Round joints keep corners closed. With `wobble`, each
## joint and each stroke's middle shift a little, so the walls look drawn by hand; the shift
## comes from the tile's position alone, so the same maze always looks the same.

## Large primes for the position hash that sets each joint's shift.
const HASH_X := 73856093
const HASH_Y := 19349663
const HASH_SALT := 83492791


func paint(canvas: CanvasItem, walls: Array[Vector2i], tile_size: float, style: MazeStyle) -> void:
	var is_wall := {}
	for wall in walls:
		is_wall[wall] = true
	var width := maxf(style.wall_width * tile_size, 1.0)
	var shift := style.wobble * tile_size
	for wall in walls:
		var joint := _joint(wall, tile_size, shift)
		canvas.draw_circle(joint, width * 0.5, style.wall_color)
		for step in [Vector2i.RIGHT, Vector2i.DOWN]:
			var neighbour: Vector2i = wall + step
			if not is_wall.has(neighbour):
				continue
			var end := _joint(neighbour, tile_size, shift)
			var middle := (joint + end) * 0.5 + _offset(wall * 2 + step, shift * 0.6)
			canvas.draw_polyline(
				PackedVector2Array([joint, middle, end]), style.wall_color, width, true
			)
			canvas.draw_circle(middle, width * 0.5, style.wall_color)


func _joint(tile: Vector2i, tile_size: float, shift: float) -> Vector2:
	return (Vector2(tile) + Vector2(0.5, 0.5)) * tile_size + _offset(tile * 2, shift)


## A fixed shift of up to `size` pixels for a point; the point is in half-tile units, so
## joints (even) and stroke middles (odd) get their own.
func _offset(point: Vector2i, size: float) -> Vector2:
	if size <= 0.0:
		return Vector2.ZERO
	var hash_x := (point.x * HASH_X) ^ (point.y * HASH_Y)
	var hash_y := (point.x * HASH_Y) ^ (point.y * HASH_X) ^ HASH_SALT
	return Vector2(_unit(hash_x), _unit(hash_y)) * size


## Maps a hash to -1.0 .. 1.0.
func _unit(value: int) -> float:
	return float(posmod(value, 2001) - 1000) / 1000.0
