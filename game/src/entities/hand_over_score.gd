extends RefCounted
class_name HandOverScore
## The scores of experiment E1 (`design/concept.md`): effort (key presses) and route (the
## bear's actions, bumps included, against the shortest possible route), with the bear's
## happiness as one to three stars. No timer: a clock rewards rushing over planning.

var presses: int
var bear_actions: int
var bumps: int
## How many Cuts she made in the map editor before the hand-over (`ADR-0033`).
var cuts: int
## What the bear's walk costs: one per move, `bump_cost` per bump, `cut_cost` per Cut.
var bear_cost: int
var best_steps: int
var stars: int


## Scores a handed-over route.
##
## Args:
##     route: The actions the bear repeats.
##     shortest: The fewest steps possible from start to goal.
##     two_star_ratio: Bear actions up to this multiple of `shortest` earn two stars
##         (from `config/scoring.tres`); exactly `shortest` earns three.
##     bump_cost: What one bump costs the bear, in moves (`config/scoring.tres`).
##     presses_override: The player's real key presses when `route` was cleaned
##         (experiment E3 B); below 0 means count them from `route`.
##     cuts: How many Cuts made `route` from the walked route (`ADR-0033`).
##     cut_cost: What one Cut costs, in moves (`config/scoring.tres`).
## Returns:
##     The score.
static func score(
	route: Route,
	shortest: int,
	two_star_ratio: float,
	bump_cost: int = 2,
	presses_override: int = -1,
	cuts: int = 0,
	cut_cost: int = 1
) -> HandOverScore:
	var result := HandOverScore.new()
	result.presses = presses_override if presses_override >= 0 else route.press_count()
	result.bear_actions = route.action_count()
	result.bumps = route.bump_count()
	result.best_steps = shortest
	result.cuts = cuts
	result.bear_cost = (
		result.bear_actions - result.bumps + result.bumps * bump_cost + cuts * cut_cost
	)
	if result.bear_cost <= shortest:
		result.stars = 3
	elif result.bear_cost <= shortest * two_star_ratio:
		result.stars = 2
	else:
		result.stars = 1
	return result
