extends WallPainter
class_name BlockWallPainter
## Each wall tile a filled square, the look before styles existed. In a tilted view each
## wall stands up as a block: darker sides, a lighter top (`ADR-0039`), so a wall's height
## reads by lightness, not by colour alone.

## How much darker a block's sides are, and how much lighter its top, than the wall colour.
const SIDE_DARKEN := 0.35
const TOP_LIGHTEN := 0.3
## A face thinner than this many square pixels is seen edge-on and not drawn.
const MIN_FACE_AREA := 0.5


func paint(canvas: CanvasItem, walls: Array[Vector2i], tile_size: float, style: MazeStyle) -> void:
	for wall in walls:
		var rect := Rect2(Vector2(wall) * tile_size, Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, style.wall_color, true)


func can_raise() -> bool:
	return true


func paint_raised(
	canvas: CanvasItem, walls: Array[Vector2i], tile_size: float, style: MazeStyle, lift: Vector2
) -> void:
	var side := style.wall_color.darkened(SIDE_DARKEN)
	var top := style.wall_color.lightened(TOP_LIGHTEN)
	for wall in walls:
		var faces := raised_faces(wall, tile_size, lift)
		for index in faces.size():
			var color := top if index == faces.size() - 1 else side
			canvas.draw_colored_polygon(faces[index], color)


## A standing block's faces in maze pixels: the sides seen face-on, then the top, last.
##
## Args:
##     wall: The wall tile.
##     tile_size: Pixels per tile.
##     lift: The top's offset from the floor.
## Returns:
##     Quads; sides seen edge-on are left out.
func raised_faces(wall: Vector2i, tile_size: float, lift: Vector2) -> Array[PackedVector2Array]:
	var corner := Vector2(wall) * tile_size
	var base := [
		corner,
		corner + Vector2(tile_size, 0.0),
		corner + Vector2(tile_size, tile_size),
		corner + Vector2(0.0, tile_size),
	]
	var faces: Array[PackedVector2Array] = []
	for index in 4:
		var a: Vector2 = base[index]
		var b: Vector2 = base[(index + 1) % 4]
		# The quad's area is the edge crossed with the lift; zero means edge-on.
		if absf((b - a).cross(lift)) < MIN_FACE_AREA:
			continue
		faces.append(PackedVector2Array([a, b, b + lift, a + lift]))
	faces.append(
		PackedVector2Array([base[0] + lift, base[1] + lift, base[2] + lift, base[3] + lift])
	)
	return faces
