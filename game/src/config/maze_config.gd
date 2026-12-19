extends Resource
class_name MazeConfig
## Tunables for generated mazes: the difficulty dial, how a maze is measured, and the maze
## lab's lamp sizes (`ADR-0036`, `ADR-0038`). Values live in `config/maze.tres`. The score's
## caps and weights are first guesses, to be tuned by play (`design/maze-research.md`).

@export_group("Difficulty dial")
## How many mazes are made from one seed; the one nearest the target is kept.
@export var candidates: int = 12
## The growing tree's chance of carving on from the newest cell, at difficulty 0 and 100.
## 1.0 is the recursive backtracker's long corridors.
@export var newest_chance_easy: float = 1.0
@export var newest_chance_hard: float = 0.5
## From this difficulty on, the goal is the tile farthest from the start.
@export var farthest_goal_from: int = 30
## From this difficulty on, a maze with a decoy is preferred.
@export var decoy_from: int = 60

@export_group("Decoy")
## A decoy is a false branch at least this many tiles deep, leaving the route at least this
## many steps before the goal...
@export var decoy_min_depth: int = 12
## ...that comes within this many tiles (in straight steps) of the goal.
@export var decoy_radius: int = 4

@export_group("Score")
## Each measure counts fully at its cap; the score is the weighted share, 0 to 100.
@export var tortuosity_cap: float = 4.0
@export var decisions_cap: int = 30
@export var deepest_branch_cap: int = 60
@export var decoy_cap: int = 40
@export var dead_end_cap: float = 0.12
@export var tortuosity_weight: float = 1.0
@export var decisions_weight: float = 2.0
@export var deepest_branch_weight: float = 2.0
@export var decoy_weight: float = 2.0
@export var dead_end_weight: float = 1.0

@export_group("View angles")
## How flat the Tilted and Diamond views squash the maze top to bottom (`ADR-0039`):
## 1.0 is seen from straight above, smaller is a lower angle.
@export var tilted_squash: float = 0.62
@export var diamond_squash: float = 0.55
## How tall walls stand in the Tilted and Diamond views, as a share of a tile.
@export var wall_height: float = 0.45

@export_group("Maze lab")
## Whether the "Maze lab" button shows. Off before she plays; the `I` key still opens it.
@export var lab_button_visible: bool = true
## How much "Easier" and "Harder" change the difficulty.
@export var lab_difficulty_step: int = 10
## The lamp sizes `L` steps through, in steps of walking distance (`ADR-0038`).
@export var lamp_radii: Array[int] = [1, 2, 3, 5]
## The maze sizes "Smaller" and "Bigger" step through, in cells across and down, from
## smallest to largest. Each keeps roughly the window's shape; the middle three are the E1
## mazes' sizes.
@export var lab_sizes: Array[Vector2i] = [
	Vector2i(6, 4),
	Vector2i(10, 6),
	Vector2i(15, 9),
	Vector2i(21, 12),
	Vector2i(28, 16),
	Vector2i(35, 20),
]
