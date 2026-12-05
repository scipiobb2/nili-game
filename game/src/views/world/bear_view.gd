extends Node2D
class_name BearView
## The bear of experiment E1: repeats the player's actions one by one, bumps included. A
## bump is a big crash (the owner's E1 feedback): the bear lunges far into the wall,
## bounces back and wobbles. A placeholder shape, a dark brown body with two ears, told
## apart from the hero by shape and brightness, not by colour alone.

## A step begins; the log strip lights its cell now, not when the step is over.
signal step_started(index: int)
signal acted(index: int)
signal walk_finished

@export var tile_size: float = 64.0
@export var body_color: Color = Color(0.42, 0.26, 0.14)
@export var muzzle_color: Color = Color(0.85, 0.72, 0.55)
## How far into the wall the bear lunges on a bump, as a share of a tile.
@export var bump_reach: float = 0.45

var _tween: Tween
var _speed := 1.0


## Repeats the actions from the start tile; emits `step_started` before each and `acted`
## after it, then `walk_finished`. With `seconds_per_action` at 0 it finishes at once
## (used by tests).
func walk(start: GridPos, actions: Array[Route.Action], seconds_per_action: float) -> void:
	_stop()
	visible = true
	position = _to_local(start)
	rotation = 0.0
	if seconds_per_action <= 0.0:
		for index in actions.size():
			step_started.emit(index)
			position = _to_local(actions[index].to)
			acted.emit(index)
		walk_finished.emit()
		return
	_tween = create_tween()
	_tween.set_speed_scale(_speed)
	for index in actions.size():
		var action: Route.Action = actions[index]
		_tween.tween_callback(step_started.emit.bind(index))
		if action.moved:
			_tween.tween_property(self, "position", _to_local(action.to), seconds_per_action)
		else:
			_add_crash(action, seconds_per_action)
		_tween.tween_callback(acted.emit.bind(index))
	_tween.tween_callback(walk_finished.emit)


## Changes the replay speed, also in the middle of a walk (1.0 is normal).
func set_speed(speed: float) -> void:
	_speed = speed
	if _tween != null and _tween.is_valid():
		_tween.set_speed_scale(speed)


func hide_bear() -> void:
	_stop()
	visible = false


func _add_crash(action: Route.Action, seconds: float) -> void:
	var home := _to_local(action.from)
	var into_wall := home + Vector2(action.direction) * tile_size * bump_reach
	_tween.tween_property(self, "position", into_wall, seconds * 0.5).set_trans(Tween.TRANS_QUAD)
	(
		_tween
		. tween_property(self, "position", home, seconds * 0.8)
		. set_trans(Tween.TRANS_BOUNCE)
		. set_ease(Tween.EASE_OUT)
	)
	_tween.tween_property(self, "rotation", 0.35, seconds * 0.25)
	_tween.tween_property(self, "rotation", -0.35, seconds * 0.25)
	_tween.tween_property(self, "rotation", 0.0, seconds * 0.25)


func _stop() -> void:
	if _tween != null and _tween.is_running():
		_tween.kill()
	_tween = null


func _to_local(tile: GridPos) -> Vector2:
	return Vector2((tile.x + 0.5) * tile_size, (tile.y + 0.5) * tile_size)


func _draw() -> void:
	var radius := tile_size * 0.34
	draw_circle(Vector2(-radius * 0.7, -radius * 0.7), radius * 0.4, body_color)
	draw_circle(Vector2(radius * 0.7, -radius * 0.7), radius * 0.4, body_color)
	draw_circle(Vector2.ZERO, radius, body_color)
	draw_circle(Vector2(0, radius * 0.3), radius * 0.4, muzzle_color)
