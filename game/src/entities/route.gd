extends RefCounted
class_name Route
## The route the hero walked in its latest run: the tiles it stepped onto, in order. The
## bear walks exactly this route (`design/concept.md`, E1), so detours into dead ends cost
## it steps. Bumps are not steps: a blocked move does not move anyone.

var _tiles: Array[GridPos] = []
var _presses := 0


## Builds the route of the latest run in an event stream.
##
## Args:
##     events: A stream from `ManualPlay.get_events()`.
## Returns:
##     The start tile followed by each tile moved onto since the last `run_started`.
static func from_events(events: Array[RunEvent]) -> Route:
	var route := Route.new()
	for event in events:
		var fields := event.get_fields()
		match event.kind:
			RunEvent.KIND_RUN_STARTED:
				route._tiles = [_to_pos(fields["start"])]
				route._presses = 0
			RunEvent.KIND_MOVE:
				route._presses += 1
				if fields["outcome"] == "moved":
					route._tiles.append(_to_pos(fields["position_after"]))
	return route


## The tiles in order, starting with the start tile. A copy.
func get_tiles() -> Array[GridPos]:
	return _tiles.duplicate()


## Steps the bear takes: one fewer than the tiles on the route.
func step_count() -> int:
	return maxi(_tiles.size() - 1, 0)


## Every move attempt the player made in the run, bumps included.
func press_count() -> int:
	return _presses


static func _to_pos(point: Dictionary) -> GridPos:
	return GridPos.new(point["x"], point["y"])
