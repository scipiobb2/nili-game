extends Resource
class_name ScoringConfig
## Scoring tunables for the hand-over (experiment E1). Values live in
## `config/scoring.tres`, so they change without touching code.

## Bear steps up to this multiple of the shortest route earn two stars.
@export var two_star_ratio: float = 1.5
