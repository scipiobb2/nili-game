extends GutTest
## Pins the maze settings to their version (`MazeConfig.generator_version`, push review of
## 2026-12-19). Telemetry records the version with each maze; a seed rebuilds the same maze
## only with the same settings. Change a setting that decides a maze without raising the
## version, and this fails. To change one: raise `generator_version` in
## `config/maze.tres`, and add the new version and its settings below, keeping the old
## lines so older records can be read.

## Each version's settings, in `_settings` order.
const VERSIONS := {
	1: "12|1.0|0.5|30|60|12|4|4.0|30|60|40|0.12|1.0|2.0|2.0|2.0|1.0",
	# Version 2 (`ADR-0050`): easy goals at a dead end. Version 1 had no such setting: its
	# easy goal was the far corner.
	2: "12|1.0|0.5|30|true|60|12|4|4.0|30|60|40|0.12|1.0|2.0|2.0|2.0|1.0",
}


func test_the_maze_settings_match_their_version() -> void:
	var config: MazeConfig = load("res://src/config/maze.tres")
	assert_true(
		VERSIONS.has(config.generator_version),
		"version %d is not listed here; add it" % config.generator_version
	)
	assert_eq(
		_settings(config),
		VERSIONS.get(config.generator_version, ""),
		"a maze setting changed: raise generator_version and add the new line"
	)


## The settings that decide which maze a seed and difficulty give.
func _settings(config: MazeConfig) -> String:
	var values := [
		config.candidates,
		config.newest_chance_easy,
		config.newest_chance_hard,
		config.farthest_goal_from,
		config.easy_goal_at_dead_end,
		config.decoy_from,
		config.decoy_min_depth,
		config.decoy_radius,
		config.tortuosity_cap,
		config.decisions_cap,
		config.deepest_branch_cap,
		config.decoy_cap,
		config.dead_end_cap,
		config.tortuosity_weight,
		config.decisions_weight,
		config.deepest_branch_weight,
		config.decoy_weight,
		config.dead_end_weight,
	]
	var parts: Array[String] = []
	for value in values:
		parts.append(str(value))
	return "|".join(parts)
