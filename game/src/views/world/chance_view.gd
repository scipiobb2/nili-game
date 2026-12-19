extends Node2D
class_name ChanceView
## The dice made visible on the board (`ADR-0040`, R3; block 4.22): when "pick a way" rolls,
## a coin (two ways) or an equal spinner (three or more) shows above the hero for one
## playback step. Each face or slice carries its way's arrow; the picked one has a heavy
## frame and the pointer, so the result reads without colour. Drawing only: the core has
## already rolled.

const PAPER := Color(0.95, 0.93, 0.87)
const INK := Color(0.16, 0.16, 0.22)
const ARROW := Color(0.09, 0.37, 0.65)
## Above the hero, as a share of a tile, and its smallest radius in pixels.
const LIFT := 0.95
const RADIUS_SHARE := 0.42
const MIN_RADIUS := 18.0

var tile_size := 64.0
var _ways: Array[Vector2i] = []
var _picked := -1


## Shows a roll among `ways` that picked index `picked`.
func show_roll(ways: Array[Vector2i], picked: int) -> void:
	assert(ways.size() >= 2 and picked >= 0 and picked < ways.size(), "A roll needs its ways")
	_ways = ways.duplicate()
	_picked = picked
	visible = true
	queue_redraw()


func hide_roll() -> void:
	_ways.clear()
	_picked = -1
	visible = false
	queue_redraw()


func is_showing() -> bool:
	return visible and _picked >= 0


## "coin" for two ways, "spinner" for three or more, "" when nothing shows.
func get_device() -> String:
	if not is_showing():
		return ""
	return "coin" if _ways.size() == 2 else "spinner"


func get_picked_way() -> Vector2i:
	return _ways[_picked] if is_showing() else Vector2i.ZERO


func _draw() -> void:
	if not is_showing():
		return
	var radius := maxf(tile_size * RADIUS_SHARE, MIN_RADIUS)
	var centre := Vector2(0, -tile_size * LIFT)
	draw_circle(centre, radius + 3.0, INK)
	draw_circle(centre, radius, PAPER)
	if _ways.size() == 2:
		# A coin: its face shows the picked way, big; the rim is doubled like a coin's edge.
		draw_arc(centre, radius * 0.82, 0, TAU, 32, INK, 2.0)
		_arrow(centre, Vector2(_ways[_picked]), radius * 0.6, 5.0)
		return
	var count := _ways.size()
	for index in count:
		var start := -PI * 0.5 + (index - 0.5) * TAU / count
		draw_line(centre, centre + Vector2(cos(start), sin(start)) * radius, INK, 2.0)
		var middle := start + PI / count
		var slice_centre := centre + Vector2(cos(middle), sin(middle)) * radius * 0.6
		_arrow(slice_centre, Vector2(_ways[index]), radius * 0.22, 2.5)
		if index == _picked:
			# The picked slice: a heavy arc on its rim and the pointer into it.
			draw_arc(centre, radius - 3.0, start, start + TAU / count, 12, INK, 6.0)
			draw_line(centre, centre + Vector2(cos(middle), sin(middle)) * radius * 0.9, INK, 4.0)
	draw_circle(centre, 4.0, INK)


## An arrow centred on `at`, pointing `way`, `half` long each side.
func _arrow(at: Vector2, way: Vector2, half: float, width: float) -> void:
	var from := at - way * half
	var to := at + way * half
	draw_line(from, to, ARROW, width)
	var back := -way * maxf(width * 2.5, 6.0)
	draw_line(to, to + back.rotated(0.5), ARROW, width)
	draw_line(to, to + back.rotated(-0.5), ARROW, width)
