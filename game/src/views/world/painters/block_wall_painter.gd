extends WallPainter
class_name BlockWallPainter
## Each wall tile a filled square, the look before styles existed.


func paint(canvas: CanvasItem, walls: Array[Vector2i], tile_size: float, style: MazeStyle) -> void:
	for wall in walls:
		var rect := Rect2(Vector2(wall) * tile_size, Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, style.wall_color, true)
