extends GutTest
class_name MazeTest
## Base for the maze tests (blocks 4.8 to 4.10): a hand-made maze and a builder for more.

## A straight route with one side branch down and right.
##   #########
##   #S.....G#   start (1, 1), goal (7, 1): route 6 moves
##   ###.#####   the branch leaves the route at (3, 1)
##   ###...###   and runs to the dead end (5, 3): depth 4
##   #########
const BRANCH_ROWS: Array[String] = [
	"#########",
	"#S.....G#",
	"###.#####",
	"###...###",
	"#########",
]


## Builds a world from text rows: `#` wall, `S` start, `G` goal, anything else floor.
func world_from(rows: Array[String]) -> GridWorld:
	var walls: Array[Vector2i] = []
	var start := GridPos.new()
	var goal := GridPos.new()
	for y in rows.size():
		for x in rows[y].length():
			match rows[y][x]:
				"#":
					walls.append(Vector2i(x, y))
				"S":
					start = GridPos.new(x, y)
				"G":
					goal = GridPos.new(x, y)
	return GridWorld.new(rows[0].length(), rows.size(), start, goal, walls)
