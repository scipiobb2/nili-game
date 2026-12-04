#!/bin/bash
# Fails when the deterministic core uses the engine's scene tree, input, clock or
# unseeded randomness (_meta/architecture.md, "The game: a deterministic core and Godot
# views"). The core is game/src/entities and game/src/logic. run_tests.sh calls this.
#
# Usage: ./tools/check_core_boundary.sh   (from anywhere; exits 1 and lists offending lines)
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CORE_DIRS=("$REPO_DIR/game/src/entities" "$REPO_DIR/game/src/logic")

# Each pattern is an extended regex matched against code lines, with why it is banned.
PATTERNS=(
	# "extends Node", "extends Node2D", "extends Control": a core class must not be a scene node.
	'^extends (Node|Node2D|Node3D|Control|CanvasItem)\b'
	# get_tree(), get_node(), $Child, SceneTree: reaching into the scene tree.
	'get_tree\(|get_node\(|SceneTree|\$[A-Za-z_"]'
	# Input.is_action_pressed and friends: reading the keyboard or mouse.
	'\bInput\.'
	# Time.get_ticks_msec(), OS.get_ticks_*, Time.get_unix_time*: any clock.
	'\bTime\.|OS\.get_ticks'
	# randi(), randf(), randomize(): the global, unseeded generator. A method on a seeded
	# generator the caller passed in, such as rng.randi_range(), is allowed: the character
	# before the name must not be "." or part of a word.
	'(^|[^.A-Za-z0-9_])(randi|randf|randi_range|randf_range|randomize)\('
	# await: waiting on frames or signals, which ties results to timing.
	'\bawait\b'
)

found=0
for pattern in "${PATTERNS[@]}"; do
	# grep -v '^\s*#' drops comment lines, so prose about a banned call is not flagged.
	if matches=$(grep -rnE --include='*.gd' "$pattern" "${CORE_DIRS[@]}" | grep -vE ':[0-9]+:\s*#'); then
		echo "Core boundary broken (pattern: $pattern):"
		echo "$matches"
		found=1
	fi
done

if [ "$found" -ne 0 ]; then
	echo "ERROR: the core must not use the scene tree, input, a clock or unseeded randomness." >&2
	exit 1
fi
echo "Core boundary check passed."
