extends RefCounted
class_name ManualPlay
## One manual-play run on a level: where the hero is and faces, moving it, restarting it,
## and the run's event stream. A key press moves the hero one tile and runs no rules. Go
## runs the hero's rules once (`ADR-0013`): every switched-on rule, top to bottom, as a
## plain `if` checked where the hero stands at that moment (`ADR-0014`). Each check is an
## event (`ADR-0015`), and each move or chalk mark names the rule that made it (`ADR-0017`).
##
## Holds a copy of the start position and restores it on reset (`_meta/architecture.md`,
## Restart). Every action adds to the event stream (`RunEvent`); a reset starts a new run.
## Pure core: no Node, Input or clock.

var _world: GridWorld
var _movement_service: MovementService
var _start_position: GridPos
var _current_position: GridPos
var _events: Array[RunEvent] = []
var _undelivered_from := 0
var _moves_in_run := 0
## The way the hero faces: the last direction it tried, even when blocked (`ADR-0010`), or
## a turn's (block 4.25). At the start, its first open way in `RuleRunner.WAY_ORDER`
## (`ADR-0042`).
var _facing := Vector2i.ZERO
## The way back for the rules: the opposite of the last move that succeeded, so a bump
## leaves it; `Vector2i.ZERO` before the first move (`ADR-0030`).
var _way_back := Vector2i.ZERO
var _rules: RuleBook
var _runner := RuleRunner.new()
var _chalk := Chalk.new()
## The breadcrumbs of this run: a visit count per tile, the start counted (block 4.23).
var _crumbs := Crumbs.new()
## A Go in progress (`ADR-0044`): it runs the program's blocks top to bottom, one pass at
## a time. `_block` is the block running now (from 0), -1 before the first.
var _go_running := false
var _block := -1
## Whether Esc ended the Go after the pass playing now (`ADR-0021`).
var _stopped := false
## The running block's last pass, and the most it may run: 1 for "once", N for Repeat ×N
## (`ADR-0021`), the round limit for "repeat until stuck" (`ADR-0024`).
var _pass := 0
var _passes := 0
## Whether the running block repeats until stuck, and whether its last pass changed
## anything (a move, a chalk mark or a turn): `hero.stuck()` is its opposite.
var _until_stuck := false
var _last_changed := false
## Whether the running block has run a pass: `is_stuck()` is false before its first pass,
## so each block starts fresh (`ADR-0044`).
var _ran_pass := false
## The most rounds a "repeat until stuck" run may take (`config/program.tres`).
var _round_limit := 0
## The dice for "pick a way", started from the maze's seed alone, again on every restart,
## so "Play again" makes the same picks (core-rule 9, block 4.22).
var _random_seed := 0
var _dice := Dice.new(0)
## The lamp's reach when the caller names none: the maze lab's starting lamp size (2 in
## `config/maze.tres`, `lamp_radii`). The game passes the lab's size; tests may rely on this.
const DEFAULT_REACH := 2
## The hero's map (block 4.32, `ADR-0047`): what its lamp has lit this run. The lamp's reach
## is part of the run; it changes only between Gos.
var _reach := DEFAULT_REACH
var _lamp := Lamp.new(DEFAULT_REACH)
var _map := HeroMap.new()


func _init(world: GridWorld, movement_service: MovementService, reach: int = DEFAULT_REACH):
	assert(world != null, "ManualPlay requires a world")
	assert(movement_service != null, "ManualPlay requires a movement_service")
	assert(reach >= 0, "A lamp's reach is at least 0")
	_world = world
	_movement_service = movement_service
	_reach = reach
	_lamp = Lamp.new(reach)
	_start_position = GridPos.new(world.start.x, world.start.y)
	_current_position = GridPos.new(_start_position.x, _start_position.y)
	assert(
		_world.is_within_bounds(Vector2i(_start_position.x, _start_position.y)),
		"Start position must be within world bounds"
	)
	_facing = _start_facing()
	_start_run(RunEvent.ENTRY_START)


## Tries one move and updates the hero's position when it succeeds.
##
## Args:
##     direction: One of the four unit offsets (`ADR-0008`).
## Returns:
##     The `MoveResult`, moved or blocked with its reason.
func try_move(direction: Vector2i) -> MoveResult:
	return _apply_move(direction, 0)


## Sets the hero's rules (a `RuleBook`), or none with `null`. The book is shared with the
## rule panel, so switching a rule there takes effect on the next Go.
func set_rules(rules: RuleBook) -> void:
	_rules = rules
	# A loop run belongs to the book it started from; a new or cleared book ends it.
	_end_loop()


## The most rounds a "repeat until stuck" run may take before it is stopped (`ADR-0024`).
func set_round_limit(rounds: int) -> void:
	_round_limit = rounds


## Go: starts a run of the hero's program from where it stands, and runs its first pass.
## In a pass every switched-on rule of the running block is checked in order where the
## previous one left the hero; each whose condition holds acts. The pass ends early only
## when the hero reaches the goal. A rule in an "otherwise" chain is skipped once an earlier
## rule in its chain held (`ADR-0025`). The blocks run top to bottom, each once, N times or
## until stuck (`ADR-0044`); `run_next_pass` runs the other passes, one per call, so the
## views can play each back and Esc can stop between them (`ADR-0021`).
##
## Returns:
##     How many moves the rules made.
func run_rules() -> int:
	_end_loop()
	if _rules == null or is_at_goal():
		return 0
	_go_running = true
	return run_next_pass()


## Whether the Go has passes left: in the running block, or a block after it. Reaching the
## goal or Esc ends the Go; a "repeat until stuck" block also ends after a pass that changed
## nothing.
func has_passes_left() -> bool:
	if _rules == null or not _go_running or _stopped or is_at_goal():
		return false
	return _block_has_passes_left() or _block + 1 < _rules.block_count()


func _block_has_passes_left() -> bool:
	if _block < 0 or _pass >= _passes:
		return false
	return not _until_stuck or _last_changed


## `hero.stuck()`: the running block's last pass changed nothing (`ADR-0024`).
func is_stuck() -> bool:
	return _ran_pass and not _last_changed


## Runs the next pass of the Go, starting the next block when the running one is done.
## A block of a program with two or more blocks starts with a `block_started` event; a pass
## of a loop with `pass_started`.
##
## Returns:
##     How many moves the rules made; 0 when no pass is left.
func run_next_pass() -> int:
	if not has_passes_left():
		return 0
	if not _block_has_passes_left():
		_start_block(_block + 1)
	var block := _rules.get_blocks()[_block]
	_pass += 1
	if block.is_loop():
		_events.append(RunEvent.pass_started(_pass, 0 if _until_stuck else _passes))
	var moves := _run_pass(block)
	if _until_stuck and _pass == _passes and _last_changed and not is_at_goal():
		_events.append(RunEvent.loop_limit_reached(_pass))
	# A finished Go is over: a block added afterwards is not "left" (push review 2026-12-20).
	if not has_passes_left():
		_go_running = false
	return moves


## Makes block `block_index` the running one, its passes counted from zero.
func _start_block(block_index: int) -> void:
	var block := _rules.get_blocks()[block_index]
	_block = block_index
	_pass = 0
	_until_stuck = block.runs == RuleBlock.RUNS_UNTIL_STUCK
	assert(not _until_stuck or _round_limit > 0, "A repeat-until-stuck block needs a round limit")
	_passes = block.most_passes(_round_limit)
	_last_changed = false
	_ran_pass = false
	if _rules.block_count() > 1:
		_events.append(RunEvent.block_started(block_index + 1, block.runs, block.count))


## Ends the Go after the pass already run (Esc, `ADR-0021`): later blocks do not run.
func stop_repeat() -> void:
	_stopped = true
	# The Go is over for the rest of the game too: a new reach is welcome again (push review
	# 2026-12-20-d: Esc left the reach locked while the lab drew the new lamp).
	_go_running = false


func _end_loop() -> void:
	_go_running = false
	_block = -1
	_stopped = false
	_pass = 0
	_passes = 0
	_until_stuck = false
	_last_changed = false
	_ran_pass = false


func _run_pass(block: RuleBlock) -> int:
	var moves := 0
	# What counts as progress (X1, `ADR-0042`): a move that happened, a chalk mark, a turn.
	# A bump changes nothing.
	var changes := 0
	var marks := 0
	var rules := _rules.get_rules()
	# Whether a rule in the current "otherwise" chain has held (`ADR-0025`).
	var chain_held := false
	# Rules that said no this pass, and those already marked missed (`ADR-0035`).
	var said_no: Array[int] = []
	var missed: Array[int] = []
	var first := _rules.first_index_of_block(_block)
	for index in range(first, first + block.rules.size()):
		var rule := rules[index]
		if not rule.runs():
			continue
		var number := index + 1
		if not _rules.continues_chain(index):
			chain_held = false
		elif chain_held:
			_events.append(RunEvent.rule_skipped(number))
			continue
		var held := _runner.holds(rule, _here())
		_events.append(RunEvent.rule_checked(number, rule, held))
		if not held:
			said_no.append(index)
			continue
		chain_held = true
		if _runner.chalks(rule, _here()):
			var tile := Vector2i(_current_position.x, _current_position.y)
			_chalk.mark(tile)
			_events.append(RunEvent.chalk_marked(tile, number))
			marks += 1
			changes += 1
		if Rule.TURNING_ACTIONS.has(rule.action):
			_facing = _runner.facing_after(rule, _facing)
			_events.append(RunEvent.turned(number, rule.action, _facing))
			changes += 1
		var direction := _runner.move_for(rule, _here())
		if rule.action == Rule.ACTION_PICK_A_WAY:
			direction = _pick_a_way(number)
		if direction != Vector2i.ZERO:
			var result := _apply_move(direction, number)
			# A bump is kept as an event but is no move (push review, 2026-12-19).
			if result.is_moved():
				moves += 1
				changes += 1
				_mark_missed(rules, said_no, missed)
		if is_at_goal():
			break
	_last_changed = changes > 0
	_ran_pass = true
	return moves


## What the rules can sense where the hero stands now.
func _here() -> Surroundings:
	return Surroundings.new(_world, _chalk, _current_position, _way_back, _crumbs, _facing, _map)


## The facing at the start (`ADR-0042`): the first open way from the start in
## `RuleRunner.WAY_ORDER`, so "wall ahead" is never true just because of where it starts;
## up when the start is closed in.
func _start_facing() -> Vector2i:
	var start := Vector2i(_start_position.x, _start_position.y)
	for way in RuleRunner.WAY_ORDER:
		if _world.is_walkable(start + way):
			return way
	return Vector2i.UP


## "Pick a way": the one way on when there is one; among two or more, a roll of the dice,
## kept in the events. No way on, no roll and no move.
func _pick_a_way(rule_number: int) -> Vector2i:
	var tile := Vector2i(_current_position.x, _current_position.y)
	var ways := _runner.ways_on(_world, _chalk, tile, _way_back)
	if ways.is_empty():
		return Vector2i.ZERO
	if ways.size() == 1:
		return ways[0]
	var roll := _dice.roll(ways.size())
	_events.append(RunEvent.way_picked(rule_number, ways, roll))
	return ways[roll]


## Starts the dice from `seed`: the maze's seed (block 4.22).
func set_random_seed(seed: int) -> void:
	_random_seed = seed
	_dice = Dice.new(seed)


## After a move: each rule that said no earlier in this pass and would say yes here now was
## checked too early (`ADR-0035`). Each is marked once per pass.
func _mark_missed(rules: Array[Rule], said_no: Array[int], missed: Array[int]) -> void:
	for index in said_no:
		if missed.has(index):
			continue
		if _runner.holds(rules[index], _here()):
			missed.append(index)
			_events.append(RunEvent.rule_missed(index + 1))


## The tiles with a breadcrumb, sorted (block 4.23).
func get_crumbs() -> Array[Vector2i]:
	return _crumbs.get_tiles()


## The chalked tiles, sorted.
func get_chalk() -> Array[Vector2i]:
	return _chalk.get_tiles()


## The way the hero faces; `Vector2i.ZERO` before its first move.
func get_facing() -> Vector2i:
	return _facing


## The way back to the tile the hero came from; `Vector2i.ZERO` before its first move.
func get_way_back() -> Vector2i:
	return _way_back


## Moves the hero; `rule_number` is the rule that made the move, or 0 for a key press.
func _apply_move(direction: Vector2i, rule_number: int) -> MoveResult:
	var result := _movement_service.try_move(_world, _current_position, direction)
	if absi(direction.x) + absi(direction.y) == 1:
		_facing = direction
	_events.append(RunEvent.move(_moves_in_run, direction, result, rule_number))
	_moves_in_run += 1
	if result.is_moved():
		_current_position = GridPos.new(result.destination.x, result.destination.y)
		_way_back = -direction
		_crumbs.drop(Vector2i(_current_position.x, _current_position.y))
		# The lamp lights from the new tile before the goal is announced, so a replay shows
		# the exit known when the hero stands on it.
		_light(RunEvent.MAP_CAUSE_MOVE)
		if is_at_goal():
			_events.append(RunEvent.goal_reached(_moves_in_run))
	return result


## Changes the lamp's reach (block 4.32): only between Gos, so a run and its replay light the
## same tiles at the same moment (core-rule 9). A new reach is a `reach_changed` event, then
## the lamp lights from where the hero stands. A smaller reach forgets nothing.
##
## Args:
##     reach: Steps of walking the lamp lights, at least 0.
## Returns:
##     False while a Go is running, and nothing changes; true otherwise.
func set_reach(reach: int) -> bool:
	assert(reach >= 0, "A lamp's reach is at least 0")
	if _go_running:
		return false
	if reach == _reach:
		return true
	_reach = reach
	_lamp = Lamp.new(reach)
	_events.append(RunEvent.reach_changed(reach))
	_light(RunEvent.MAP_CAUSE_REACH)
	return true


func get_reach() -> int:
	return _reach


## A copy of the hero's map: each known tile (`Vector2i`) and its kind (`HeroMap`).
func get_known() -> Dictionary:
	return _map.get_known()


## The lamp lights from where the hero stands; the tiles it newly shows become one
## `map_grew` event, none when nothing is new.
func _light(cause: String) -> void:
	var here := Vector2i(_current_position.x, _current_position.y)
	var added := _map.learn(_world, _lamp.lit_tiles(_world, here))
	if not added.is_empty():
		_events.append(RunEvent.map_grew(cause, added, _map.get_known()))


## Puts the hero back on the start tile and begins a new run in the event stream.
func reset() -> void:
	_current_position = GridPos.new(_start_position.x, _start_position.y)
	_facing = _start_facing()
	_way_back = Vector2i.ZERO
	_end_loop()
	_chalk.clear()
	_dice = Dice.new(_random_seed)
	_start_run(RunEvent.ENTRY_RESTART)


## Returns a copy, so a caller cannot move the hero by editing it.
func get_current_position() -> GridPos:
	return GridPos.new(_current_position.x, _current_position.y)


func is_at_goal() -> bool:
	return _world.is_goal(_current_position)


## The whole event stream since this play began, across restarts.
func get_events() -> Array[RunEvent]:
	return _events.duplicate()


## The events added since the last call, for a sink that forwards them once each.
func take_new_events() -> Array[RunEvent]:
	var fresh := _events.slice(_undelivered_from)
	_undelivered_from = _events.size()
	return fresh


func _start_run(entry: String) -> void:
	_moves_in_run = 0
	_crumbs.clear()
	_crumbs.drop(Vector2i(_current_position.x, _current_position.y))
	_events.append(RunEvent.run_started(_world, entry))
	# A new run starts an empty map, lit from the start with the reach in use.
	_map.clear()
	_light(RunEvent.MAP_CAUSE_START)
