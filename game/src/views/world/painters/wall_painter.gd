extends RefCounted
class_name WallPainter
## Draws a maze's walls in one style (`ADR-0037`). Each `MazeStyle.Painter` has a subclass;
## `for_style` picks it. Painters only draw: they never change the maze.


## The painter for a style.
static func for_style(style: MazeStyle) -> WallPainter:
	match style.painter:
		MazeStyle.Painter.LINES:
			return LineWallPainter.new()
		MazeStyle.Painter.BLOCKS:
			return BlockWallPainter.new()
	push_error("No painter for style %s" % style.display_name)
	return BlockWallPainter.new()


## Draws the walls on a canvas.
##
## Args:
##     canvas: The node whose `_draw` is running.
##     walls: The wall tiles.
##     tile_size: Pixels per tile.
##     style: Colours and sizes.
func paint(canvas: CanvasItem, walls: Array[Vector2i], tile_size: float, style: MazeStyle) -> void:
	push_error("WallPainter.paint is abstract; use for_style")
