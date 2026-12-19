extends RefCounted
class_name MazeMetrics
## What a maze measures (`design/maze-research.md`, metrics M1 to M5; `ADR-0036`). A value:
## fields are set once in `_init`. All counts are in tiles.

## Moves on the best route from start to goal.
var route_length: int
## Straight steps from start to goal, ignoring walls.
var straight_distance: int
## Route tiles where the walker has a choice of way (M2).
var decisions: int
## The longest walk into any false branch off the route (M3).
var deepest_branch: int
## The deepest false branch that comes close to the goal, or 0 when none does (M4).
var decoy_depth: int
## Dead-end tiles as a share of all floor tiles (M5).
var dead_end_share: float
## The weighted difficulty score, 0 to 100.
var score: int


func _init(
	_route_length: int,
	_straight_distance: int,
	_decisions: int,
	_deepest_branch: int,
	_decoy_depth: int,
	_dead_end_share: float,
	_score: int = 0
):
	route_length = _route_length
	straight_distance = _straight_distance
	decisions = _decisions
	deepest_branch = _deepest_branch
	decoy_depth = _decoy_depth
	dead_end_share = _dead_end_share
	score = _score


## The same measures with a score.
func with_score(new_score: int) -> MazeMetrics:
	return MazeMetrics.new(
		route_length,
		straight_distance,
		decisions,
		deepest_branch,
		decoy_depth,
		dead_end_share,
		new_score
	)


## How winding the route is: route length over straight distance (M1); 1.0 is straight.
func tortuosity() -> float:
	if straight_distance == 0:
		return 1.0
	return float(route_length) / straight_distance


func has_decoy() -> bool:
	return decoy_depth > 0


## The measures as short lines for the maze lab's readout.
func describe() -> Array[String]:
	return [
		"Score %d / 100" % score,
		"Route %d steps (%.1fx straight)" % [route_length, tortuosity()],
		"Choices on the route %d" % decisions,
		"Deepest false path %d" % deepest_branch,
		"Decoy near the exit %s" % (str(decoy_depth) if has_decoy() else "none"),
		"Dead ends %d%%" % roundi(dead_end_share * 100.0),
	]
