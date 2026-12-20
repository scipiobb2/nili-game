extends RefCounted
class_name Surroundings
## What the hero's rules can sense where it stands (`ADR-0011`, `ADR-0030`): the level, the
## chalk, the hero's tile, the way back, the breadcrumbs (block 4.23) and the way it faces
## (block 4.25), and the hero's map (block 4.33). One value, so a new sense adds a field
## here instead of a parameter on every check of `RuleRunner`. Set once in `_init`.

var world: GridWorld
var chalk: Chalk
var position: GridPos
## The way to the tile the hero came from; `Vector2i.ZERO` before its first move.
var way_back: Vector2i
## The breadcrumbs; none means no tile has been visited before.
var crumbs: Crumbs
## The way the hero faces; `Vector2i.ZERO` for none.
var facing: Vector2i
## What the hero's lamp has shown (`ADR-0047`); none means it knows nothing far away. Read
## only: the rules never change it.
var hero_map: HeroMap


func _init(
	here_world: GridWorld,
	here_chalk: Chalk,
	here_position: GridPos,
	here_way_back: Vector2i = Vector2i.ZERO,
	here_crumbs: Crumbs = null,
	here_facing: Vector2i = Vector2i.ZERO,
	here_map: HeroMap = null
) -> void:
	world = here_world
	chalk = here_chalk
	position = here_position
	way_back = here_way_back
	crumbs = here_crumbs
	facing = here_facing
	hero_map = here_map


## The hero's tile as a vector.
func tile() -> Vector2i:
	return Vector2i(position.x, position.y)


## Whether the tile `way` from the hero is closed to the rules: a wall, outside the maze,
## or chalked (chalk counts as a wall for every sense, `ADR-0034`).
func is_closed(way: Vector2i) -> bool:
	var next := tile() + way
	return not world.is_walkable(next) or chalk.is_marked(next)
