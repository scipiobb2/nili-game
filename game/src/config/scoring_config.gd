extends Resource
class_name ScoringConfig
## Scoring tunables for the hand-over (experiment E1). Values live in
## `config/scoring.tres`, so they change without touching code.

## Bear steps up to this multiple of the shortest route earn two stars.
@export var two_star_ratio: float = 1.5
## What one bump costs the bear, in moves (the owner's choice, 2026-12-03).
@export var bump_cost: int = 2
## What one Cut in the map editor costs the bear, in moves (`ADR-0033`).
@export var cut_cost: int = 1
