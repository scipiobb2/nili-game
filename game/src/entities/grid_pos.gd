extends RefCounted
class_name GridPos

## Distance reported to a missing position: the largest int.
const UNREACHABLE_DISTANCE := int(0x7fffffffffffffff)

var x: int
var y: int


func _init(_x: int = 0, _y: int = 0):
	self.x = _x
	self.y = _y


func translated(offset: Vector2i) -> GridPos:
	return GridPos.new(x + offset.x, y + offset.y)


func equals(other: GridPos) -> bool:
	if other == null:
		return false
	return x == other.x and y == other.y


func manhattan_distance_to(other: GridPos) -> int:
	if other == null:
		return UNREACHABLE_DISTANCE
	return abs(other.x - x) + abs(other.y - y)


func as_string() -> String:
	return "GridPos(%d, %d)" % [x, y]
