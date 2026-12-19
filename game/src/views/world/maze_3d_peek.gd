extends SubViewportContainer
class_name Maze3DPeek
## A sneak peek of the maze in real 3D (block 4.19, `ADR-0039`): the same maze built from
## blocks, the hero as a ball that follows the 2D hero live, and a camera that circles the
## maze. Drag sideways to turn it, the wheel to come closer. A look only: play stays on the
## 2D board underneath, which it covers while shown, and the arrow keys still move along
## the grid. It shows no chalk, route, lamp or bear.

## How tall walls stand, in tiles; the hero ball's radius; the goal post's height.
const WALL_HEIGHT := 1.0
const HERO_RADIUS := 0.42
const GOAL_HEIGHT := 1.4
## How fast the camera circles, in radians a second, and how far a drag turns it.
const ORBIT_SPEED := 0.2
const DRAG_TURN := 0.01
## The camera's distance as a share of the maze's longer side, its limits for the wheel,
## and its height as a share of that distance.
const DISTANCE_SHARE := 0.55
const ZOOM_STEP := 0.9
const MIN_DISTANCE_SHARE := 0.3
const MAX_DISTANCE_SHARE := 1.6
const HEIGHT_SHARE := 0.8
const HERO_COLOR := Color(0.98, 0.78, 0.15)
const WALL_LIGHTEN := 0.35
const GOAL_COLOR := Color(0.20, 0.55, 0.85)
const SKY_COLOR := Color(0.32, 0.33, 0.38)

var _viewport: SubViewport
var _maze: Node3D
var _camera: Camera3D
var _walls: MultiMeshInstance3D
var _hero: MeshInstance3D
var _hero_view: Node2D
var _world_view: WorldView
var _centre := Vector3.ZERO
var _longest := 1.0
var _distance_share := DISTANCE_SHARE
var _angle := 0.6
var _dragging := false


func _init() -> void:
	stretch = true
	visible = false
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	add_child(_viewport)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = SKY_COLOR
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.55, 0.55, 0.6)
	_viewport.add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-55.0), deg_to_rad(35.0), 0.0)
	_viewport.add_child(sun)
	_camera = Camera3D.new()
	_viewport.add_child(_camera)


## Builds the maze in 3D and follows the given hero.
##
## Args:
##     world: The maze.
##     style: Its look, for the floor and wall colours.
##     hero_view: The 2D hero; the ball follows its position.
##     world_view: The 2D board, for its tile size.
func show_world(
	world: GridWorld, style: MazeStyle, hero_view: Node2D, world_view: WorldView
) -> void:
	_hero_view = hero_view
	_world_view = world_view
	if _maze != null:
		_maze.queue_free()
	_maze = Node3D.new()
	_viewport.add_child(_maze)
	_centre = Vector3(world.width * 0.5, 0.0, world.height * 0.5)
	_longest = maxf(world.width, world.height)

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(world.width, world.height)
	_add_mesh(floor_mesh, style.floor_color, _centre)

	var box := BoxMesh.new()
	box.size = Vector3(1.0, WALL_HEIGHT, 1.0)
	# Lighter than the 2D walls, so the light and shade on each block's faces show.
	box.material = _material(style.wall_color.lightened(WALL_LIGHTEN))
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = box
	var walls := world.get_walls()
	multimesh.instance_count = walls.size()
	for index in walls.size():
		var at := Vector3(walls[index].x + 0.5, WALL_HEIGHT * 0.5, walls[index].y + 0.5)
		multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY, at))
	_walls = MultiMeshInstance3D.new()
	_walls.multimesh = multimesh
	_maze.add_child(_walls)

	var post := CylinderMesh.new()
	post.top_radius = 0.18
	post.bottom_radius = 0.18
	post.height = GOAL_HEIGHT
	_add_mesh(post, GOAL_COLOR, Vector3(world.goal.x + 0.5, GOAL_HEIGHT * 0.5, world.goal.y + 0.5))

	var ball := SphereMesh.new()
	ball.radius = HERO_RADIUS
	ball.height = HERO_RADIUS * 2.0
	_hero = _add_mesh(
		ball, HERO_COLOR, Vector3(world.start.x + 0.5, HERO_RADIUS, world.start.y + 0.5)
	)
	# Unlit, so the hero stays bright on the shaded side of the maze.
	(_hero.material_override as StandardMaterial3D).shading_mode = (
		BaseMaterial3D.SHADING_MODE_UNSHADED
	)
	_place_camera()


func wall_count() -> int:
	return _walls.multimesh.instance_count if _walls != null else 0


## Where the hero ball stands, in tiles on the floor.
func hero_tile_position() -> Vector2:
	return (
		Vector2(_hero.position.x - 0.5, _hero.position.z - 0.5) if _hero != null else Vector2.ZERO
	)


func _process(delta: float) -> void:
	if not visible or _maze == null:
		return
	if not _dragging:
		_angle += delta * ORBIT_SPEED
	follow_hero()
	_place_camera()


## Moves the ball to where the 2D hero stands, mid-walk included.
func follow_hero() -> void:
	if _hero == null or _hero_view == null or _world_view.tile_size <= 0.0:
		return
	var at := _hero_view.position / _world_view.tile_size
	_hero.position = Vector3(at.x, HERO_RADIUS, at.y)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_distance_share = maxf(_distance_share * ZOOM_STEP, MIN_DISTANCE_SHARE)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_distance_share = minf(_distance_share / ZOOM_STEP, MAX_DISTANCE_SHARE)
	elif event is InputEventMouseMotion and _dragging:
		_angle += event.relative.x * DRAG_TURN


func _place_camera() -> void:
	var distance := _longest * _distance_share
	var offset := Vector3(cos(_angle) * distance, distance * HEIGHT_SHARE, sin(_angle) * distance)
	# A transform rather than `look_at`, which needs the camera in the scene tree.
	_camera.transform = Transform3D(Basis.looking_at(-offset, Vector3.UP), _centre + offset)


func _add_mesh(mesh: Mesh, color: Color, at: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(color)
	instance.position = at
	_maze.add_child(instance)
	return instance


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material
