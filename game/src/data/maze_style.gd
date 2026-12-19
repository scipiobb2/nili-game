extends Resource
class_name MazeStyle
## One look for a maze (`ADR-0037`): how the same walls and floor are drawn. A style is a
## file in `data/styles/`, listed in `MazeLab.STYLE_PATHS`. A look no painter draws yet
## also needs a `Painter` entry here, a `WallPainter` subclass and a case in
## `WallPainter.for_style`. A style never changes the maze itself, so the hero's rules and
## chalk work the same in every style.
##
## Colours keep walls and floor far apart in lightness, so a style still reads in greyscale
## and with a red-green colour weakness.

enum Painter {
	## Each wall tile a filled square: walls as wide as the paths.
	BLOCKS,
	## Walls as strokes through the wall tiles' centres, joined to their neighbours.
	LINES,
}

## The name the maze lab shows.
@export var display_name: String = "Blocks"
@export var painter: Painter = Painter.BLOCKS
@export var floor_color: Color = Color(0.93, 0.91, 0.85)
@export var wall_color: Color = Color(0.16, 0.16, 0.22)
## Faint lines between tiles, drawn only when tiles are big enough to need them.
@export var show_grid: bool = true
@export var grid_line_color: Color = Color(0.84, 0.82, 0.76)
## For `LINES`: the stroke's width, as a share of a tile.
@export_range(0.02, 1.0, 0.01) var wall_width: float = 0.15
## For `LINES`: how far each joint may shift, as a share of a tile; 0 draws straight lines.
## The shift comes from the tile's position, so a maze always looks the same.
@export_range(0.0, 0.4, 0.01) var wobble: float = 0.0
