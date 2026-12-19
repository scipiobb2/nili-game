extends RefCounted
class_name ViewAngle
## The angle the maze is seen from (`ADR-0039`, block 4.18): straight from above, tilted,
## or turned to a diamond. A 2D projection: a linear map from the maze's own pixels to the
## screen, plus how tall walls stand. The maze, the hero's moves and the arrow keys stay on
## the grid; only the drawing turns. A value: fields are set once in `_init`.

enum Kind { TOP, TILTED, DIAMOND }

const NAMES := {Kind.TOP: "Top", Kind.TILTED: "Tilted", Kind.DIAMOND: "Diamond"}

var kind: Kind
## The map from maze pixels to screen pixels, with no offset.
var basis: Transform2D
## How tall walls stand, as a share of a tile; 0 for flat.
var wall_height: float


func _init(_kind: Kind, _basis: Transform2D, _wall_height: float):
	kind = _kind
	basis = _basis
	wall_height = _wall_height


## The angle of a kind, with the squash and wall height from the config.
static func of(view_kind: Kind, config: MazeConfig) -> ViewAngle:
	match view_kind:
		Kind.TILTED:
			var tilted := Transform2D.IDENTITY.scaled(Vector2(1.0, config.tilted_squash))
			return ViewAngle.new(view_kind, tilted, config.wall_height)
		Kind.DIAMOND:
			var turned := Transform2D(PI / 4.0, Vector2.ZERO)
			return ViewAngle.new(
				view_kind, turned.scaled(Vector2(1.0, config.diamond_squash)), config.wall_height
			)
	return ViewAngle.new(Kind.TOP, Transform2D.IDENTITY, 0.0)


func display_name() -> String:
	return NAMES[kind]


func is_flat() -> bool:
	return wall_height <= 0.0


## Where a point of the maze, in its own pixels, lands on the screen (before the offset).
func project(point: Vector2) -> Vector2:
	return basis.basis_xform(point)


## A wall top's offset in the maze's own pixels: whatever moves it straight up the screen
## by the wall's height.
##
## Args:
##     tile_size: Pixels per tile.
## Returns:
##     The offset in maze pixels.
func wall_lift(tile_size: float) -> Vector2:
	return basis.affine_inverse().basis_xform(Vector2(0.0, -wall_height * tile_size))


## The screen direction a grid step goes, unit length: for the key compass.
func screen_direction(step: Vector2i) -> Vector2:
	return project(Vector2(step)).normalized()


## The screen rectangle a maze of `size` pixels covers, wall tops included.
func screen_bounds(size: Vector2, tile_size: float) -> Rect2:
	var corners := [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]
	var bounds := Rect2(project(corners[0]), Vector2.ZERO)
	for corner in corners:
		bounds = bounds.expand(project(corner))
	if not is_flat():
		bounds = bounds.expand(bounds.position - Vector2(0.0, wall_height * tile_size))
	return bounds


## How far down the screen a maze point lies, for drawing far walls first.
func depth(point: Vector2) -> float:
	return project(point).y
