extends RefCounted
class_name HandOverScore
## The two scores of experiment E1 (`design/concept.md`): effort (key presses) and route
## (the bear's steps against the shortest possible route), with the bear's happiness as
## one to three stars. No timer: a clock rewards rushing over planning.

var presses: int
var bear_steps: int
var best_steps: int
var stars: int


## Scores a handed-over route.
##
## Args:
##     route: The route the bear walks.
##     shortest: The fewest steps possible from start to goal.
##     two_star_ratio: Bear steps up to this multiple of `shortest` earn two stars
##         (from `config/scoring.tres`); exactly `shortest` earns three.
## Returns:
##     The score.
static func score(route: Route, shortest: int, two_star_ratio: float) -> HandOverScore:
	var result := HandOverScore.new()
	result.presses = route.press_count()
	result.bear_steps = route.step_count()
	result.best_steps = shortest
	if result.bear_steps <= shortest:
		result.stars = 3
	elif result.bear_steps <= shortest * two_star_ratio:
		result.stars = 2
	else:
		result.stars = 1
	return result
