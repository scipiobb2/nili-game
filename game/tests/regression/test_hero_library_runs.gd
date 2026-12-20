extends GutTest
## The game's half of the hero-library check (`ADR-0031`).
##
## Plays each case in `hero_library/cases.json` in the core and compares the result with
## `golden/hero_library_runs.json`: per case, the maze, the hand moves, the number of Gos,
## the round limit, the program exactly as the Code view prints it, and every effect
## (moves, bumps, chalk marks). `test_hero_library.py` then executes that program text with
## each level of the hero's library and must get the same effects.
##
## To regenerate after an intended change: run the suite with NILI_REGENERATE_GOLDEN=1.
## The test rewrites the file and still fails, so a regeneration never passes as green.

const CASES_PATH := "res://tests/regression/hero_library/cases.json"
const GOLDEN_PATH := "res://tests/regression/golden/hero_library_runs.json"
## The round limit of every stored case: fixed here, not read from the game's config, so
## a change of the setting never rewrites the stored runs (a fixture, not the live game).
const CASE_ROUND_LIMIT := 30
## The lamp's reach of a case that names none (block 4.32): fixed here for the same reason.
const CASE_REACH := 2
const REGENERATE_ENV := "NILI_REGENERATE_GOLDEN"
const GENERATED_BY := "tests/regression/test_hero_library_runs.gd with NILI_REGENERATE_GOLDEN=1; do not edit"


func test_the_game_runs_match_the_stored_runs():
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(CASES_PATH))["cases"]
	assert_gt(cases.size(), 0, "the case file has cases")
	var round_limit := CASE_ROUND_LIMIT
	var runs := []
	for case in cases:
		runs.append(_run(case, round_limit))
	var actual := JSON.stringify({"generated_by": GENERATED_BY, "runs": runs}, "\t", true) + "\n"
	var golden_file := ProjectSettings.globalize_path(GOLDEN_PATH)
	if OS.get_environment(REGENERATE_ENV) == "1":
		var file := FileAccess.open(golden_file, FileAccess.WRITE)
		file.store_string(actual)
		file.close()
		fail_test(
			"Regenerated %s. Rerun without %s and review the diff." % [GOLDEN_PATH, REGENERATE_ENV]
		)
		return
	if not FileAccess.file_exists(golden_file):
		fail_test("Missing %s. Run once with %s=1 to create it." % [GOLDEN_PATH, REGENERATE_ENV])
		return
	assert_eq(actual, FileAccess.get_file_as_string(golden_file), "runs match %s" % GOLDEN_PATH)


## Every case's run has at least one effect, so an empty run cannot pass unnoticed.
func test_an_ambiguous_maze_is_refused():
	for rows in [["SSG"], ["S.", "G"], ["S?G"], ["S.."]]:
		assert_ne(_maze_problem(rows), "", str(rows))
	assert_eq(_maze_problem(["S.G"]), "")


## Block 4.22: the two random-walk cases must walk differently, or the seed is not reaching
## the dice and the check proves nothing about them.
func test_the_two_seeds_walk_differently():
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(CASES_PATH))["cases"]
	var walks := []
	for case in cases:
		if (
			str(case["name"]).begins_with("random walk")
			or str(case["name"]).begins_with("the same walk")
		):
			walks.append(_run(case, 30)["effects"])
	assert_eq(walks.size(), 2, "both random-walk cases are there")
	assert_ne(walks[0], walks[1], "and they differ")


## Push review, 2026-12-19: every condition and action is used by at least one stored case,
## so a card's Python cannot drift unseen.
func test_every_card_is_used_by_a_stored_case():
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(CASES_PATH))["cases"]
	var used := {}
	for case in cases:
		for rule in _book(case).get_rules():
			used[rule.condition] = true
			used[rule.action] = true
	for name in Rule.CONDITIONS + Rule.ACTIONS:
		assert_true(used.has(name), "%s has a stored case" % name)


func test_every_case_has_effects():
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(CASES_PATH))["cases"]
	for case in cases:
		var run := _run(case, 30)
		assert_gt(run["effects"].size(), 0, "%s has effects" % case["name"])


func _run(case: Dictionary, round_limit: int) -> Dictionary:
	assert_eq(_maze_problem(case["maze"]), "", "%s: a clear maze" % case["name"])
	var parsed := _world_from_rows(case["maze"])
	var reach := int(case.get("reach", CASE_REACH))
	var play := ManualPlay.new(parsed["world"], MovementService.new(), reach)
	play.set_round_limit(round_limit)
	# The dice's seed (block 4.22); 0 when the case names none.
	var seed := int(case.get("seed", 0))
	play.set_random_seed(seed)
	var book := _book(case)
	play.set_rules(book)
	for key in case["keys"]:
		play.try_move(RunEvent.direction_vector(key))
	if case.has("reach_before_gos"):
		assert_true(play.set_reach(int(case["reach_before_gos"])), "between Gos")
	for go in int(case["gos"]):
		play.run_rules()
		while play.has_passes_left():
			play.run_next_pass()
	var run := {
		"name": case["name"],
		"maze": case["maze"],
		"seed": seed,
		"reach": reach,
		"keys": case["keys"],
		"gos": int(case["gos"]),
		"round_limit": round_limit,
		"program": book.to_python(),
		"effects": _effects(play.get_events()),
	}
	if case.has("reach_before_gos"):
		run["reach_before_gos"] = int(case["reach_before_gos"])
	return run


## The case's program: its blocks (`ADR-0044`), or one block from its rules and loop.
func _book(case: Dictionary) -> RuleBook:
	var book := RuleBook.new()
	if case.has("blocks"):
		for index in case["blocks"].size():
			var block: Dictionary = case["blocks"][index]
			var block_index := 0 if index == 0 else book.add_block()
			book.set_block_runs(block_index, block["runs"], int(block["count"]))
			for spec in block["rules"]:
				book.add_to_block(block_index, _rule(spec))
		return book
	for spec in case["rules"]:
		book.add(_rule(spec))
	if case["loop"] == "repeat":
		book.set_repeat(int(case["repeat"]))
	elif case["loop"] == "until_stuck":
		book.set_until_stuck(true)
	return book


## A stored rule: [condition, action, otherwise].
func _rule(spec: Array) -> Rule:
	var rule := Rule.new(spec[0], spec[1])
	rule.otherwise = spec[2]
	return rule


## The effects in the words `hero_body.py` writes: "move right (2, 0)", "bump up",
## "chalk (1, 0)".
func _effects(events: Array[RunEvent]) -> Array:
	var effects := []
	for event in events:
		var fields := event.get_fields()
		match event.kind:
			RunEvent.KIND_MOVE:
				if fields["outcome"] == "moved":
					var to: Dictionary = fields["position_after"]
					effects.append("move %s (%d, %d)" % [fields["direction"], to["x"], to["y"]])
				else:
					effects.append("bump %s" % fields["direction"])
			RunEvent.KIND_CHALK_MARKED:
				effects.append("chalk (%d, %d)" % [fields["tile"]["x"], fields["tile"]["y"]])
			RunEvent.KIND_TURNED:
				effects.append("face %s" % fields["facing"])
			# The hero's map (block 4.32): every new tile and what it is, so a library that
			# forgets a tile or names it wrong fails.
			RunEvent.KIND_MAP_GREW:
				var listed: Array[String] = []
				for tile in fields["tiles"]:
					listed.append("(%d, %d) %s" % [tile["x"], tile["y"], tile["kind"]])
				effects.append("know %s" % ", ".join(listed))
			RunEvent.KIND_REACH_CHANGED:
				effects.append("reach %d" % fields["reach"])
	return effects


## What is wrong with a maze drawn as rows, or "" when nothing is: rows of one length, only
## the four symbols, one start and one goal (push review, 2026-12-08).
func _maze_problem(rows: Array) -> String:
	if rows.is_empty() or str(rows[0]).is_empty():
		return "no rows"
	var text := ""
	for row in rows:
		if str(row).length() != str(rows[0]).length():
			return "rows of different lengths"
		text += str(row)
	for mark in text:
		if not "#.SG".contains(mark):
			return "unknown symbol %s" % mark
	if text.count("S") != 1 or text.count("G") != 1:
		return "not exactly one S and one G"
	return ""


## A maze drawn as rows: "#" wall, "." open, "S" start, "G" goal.
func _world_from_rows(rows: Array) -> Dictionary:
	var walls: Array[Vector2i] = []
	var start := GridPos.new(0, 0)
	var goal := GridPos.new(0, 0)
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			match row[x]:
				"#":
					walls.append(Vector2i(x, y))
				"S":
					start = GridPos.new(x, y)
				"G":
					goal = GridPos.new(x, y)
	var width: int = rows[0].length()
	return {"world": GridWorld.new(width, rows.size(), start, goal, walls)}
