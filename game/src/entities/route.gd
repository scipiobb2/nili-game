extends RefCounted
class_name Route
## What the hero did in its latest run: every move attempt in order, bumps included. The
## bear repeats exactly these actions (`design/concept.md`, E1), so detours and bumps cost
## it too.


## One action: the direction tried, and whether the hero moved or bumped.
class Action:
	var direction: Vector2i
	var moved: bool
	var from: GridPos
	var to: GridPos
	## A reflex move: no key press.
	var automatic: bool

	func _init(
		_direction: Vector2i, _moved: bool, _from: GridPos, _to: GridPos, _automatic: bool = false
	):
		direction = _direction
		moved = _moved
		from = _from
		to = _to
		automatic = _automatic


var _start := GridPos.new()
var _actions: Array[Action] = []


## Builds the route of the latest run in an event stream: the moves read out of the
## player's log (`Happening`, `ADR-0017`), whatever caused them.
##
## Args:
##     events: A stream from `ManualPlay.get_events()`.
## Returns:
##     The start tile and every move attempt since the last `run_started`.
static func from_events(events: Array[RunEvent]) -> Route:
	var route := Route.new()
	for event in events:
		if event.kind == RunEvent.KIND_RUN_STARTED:
			route._start = _to_pos(event.get_fields()["start"])
	for happening in Happening.from_events(events):
		for effect in happening.effects:
			if effect.kind == Happening.Effect.KIND_MOVE:
				route._actions.append(
					Action.new(
						effect.direction, effect.moved, effect.from, effect.to, happening.is_rule()
					)
				)
	return route


func get_start() -> GridPos:
	return GridPos.new(_start.x, _start.y)


## The actions in order. A copy of the list.
func get_actions() -> Array[Action]:
	return _actions.duplicate()


## Everything the bear does: every move and every bump.
func action_count() -> int:
	return _actions.size()


## Key presses: actions that were not automatic.
func press_count() -> int:
	var presses := 0
	for action in _actions:
		if not action.automatic:
			presses += 1
	return presses


## Moves the reflex made, with no key press.
func automatic_count() -> int:
	return _actions.size() - press_count()


## Whether actions `first` to `last` (inclusive) can be cut: the hero ends that stretch on
## the tile where it started it, so the rest of the route still fits (experiment E3 B).
func can_cut(first: int, last: int) -> bool:
	if first < 0 or last >= _actions.size() or first > last:
		return false
	return _actions[first].from.equals(_actions[last].to)


## A copy of the route without actions `first` to `last`; `null` when `can_cut` is false.
func cut(first: int, last: int) -> Route:
	if not can_cut(first, last):
		return null
	var shorter := Route.new()
	shorter._start = get_start()
	shorter._actions = _actions.slice(0, first) + _actions.slice(last + 1)
	return shorter


## The tiles the route passes, starting with the start tile; a bump adds no tile. Copies,
## so a caller cannot move the bear's destination by editing one.
func get_path_tiles() -> Array[GridPos]:
	var tiles: Array[GridPos] = [get_start()]
	for action in _actions:
		if action.moved:
			tiles.append(GridPos.new(action.to.x, action.to.y))
	return tiles


func bump_count() -> int:
	var bumps := 0
	for action in _actions:
		if not action.moved:
			bumps += 1
	return bumps


static func _to_pos(point: Dictionary) -> GridPos:
	return GridPos.new(point["x"], point["y"])
