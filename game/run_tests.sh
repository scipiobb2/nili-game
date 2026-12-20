#!/bin/bash
set -euo pipefail

# Get the directory of the script
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# 0. CORE BOUNDARY
# The deterministic core must not touch the scene tree, input or a clock.
"$SCRIPT_DIR/../tools/check_core_boundary.sh"

# 0b. FORMATTING
# gdformat checks our code (not addons/). CI's format job enforces it; locally it runs when
# the project's .venv exists and otherwise says it skipped.
GDFORMAT="$SCRIPT_DIR/../.venv/bin/gdformat"
if [ -x "$GDFORMAT" ]; then
	"$GDFORMAT" --check "$SCRIPT_DIR/src" "$SCRIPT_DIR/tests"
else
	echo "Formatting check skipped: no .venv (see requirements.txt)."
fi

# 0c. THE HERO LIBRARY'S PYTHON CHECK (ADR-0031)
# Runs the program text the game stored (golden/hero_library_runs.json) with each level of
# the hero's library. It runs before the Godot tests, so "All tests passed" stays the last
# line of a green run. It never skips silently: while regenerating golden files it waits for
# the verification pass (the stored runs may not exist yet), and NILI_SKIP_PYTHON_CHECK=1 is
# only for CI's Godot job, since CI's format job runs the check. Otherwise python3 is required.
if [ "${NILI_REGENERATE_GOLDEN:-}" = "1" ]; then
	echo "Hero library check deferred: rerun without NILI_REGENERATE_GOLDEN to run it."
elif command -v python3 >/dev/null 2>&1; then
	python3 "$SCRIPT_DIR/tests/regression/test_hero_library.py"
elif [ "${NILI_SKIP_PYTHON_CHECK:-}" = "1" ]; then
	echo "Hero library check skipped: NILI_SKIP_PYTHON_CHECK=1 (CI runs it in its format job)."
else
	echo "ERROR: the hero library check needs python3." >&2
	exit 1
fi

# 1. IMPORT ASSETS (Safe Mode)
# --recovery-mode: disables editor plugins and GDExtensions to avoid crashes
# --import: runs the editor import process and automatically quits
echo "Building project cache (Safe Mode)..."
godot --headless --path "$SCRIPT_DIR" --recovery-mode --import

# 2. RUN TESTS
# Cache now exists from the import step
# The play-check drivers run only by hand, with a window, so nothing else loads them: parse
# each here, or a broken driver hides until the next play check (push review, 2026-12-20).
echo "Parsing play-check drivers..."
for driver in "$SCRIPT_DIR"/tests/visual/*_driver.gd; do
	name="res://tests/visual/$(basename "$driver")"
	# The output is captured first: grep -q on a pipe stops early, and with pipefail the
	# broken pipe would read as "no match" and let every driver pass.
	# A failed run (a crash, a kill) fails too, not only the two messages (push review
	# 2026-12-20-d: exit 137 and "SCRIPT ERROR" both passed), and Godot's words are shown.
	parse_status=0
	parse_output="$(godot --headless --path "$SCRIPT_DIR" --check-only --script "$name" 2>&1)" || parse_status=$?
	if [ "$parse_status" -ne 0 ] || grep -q -E 'Parse Error|Failed to load script|SCRIPT ERROR' <<<"$parse_output"; then
		echo "$parse_output" >&2
		echo "ERROR: $name does not parse (exit $parse_status). Run: godot --headless --path game --check-only --script $name" >&2
		exit 1
	fi
done
echo "Running tests..."
output_file="$(mktemp)"
trap 'rm -f "$output_file"' EXIT
# GUT's command-line runner (game/addons/gut, ADR-0007). -gexit returns a non-zero code when
# any test fails.
godot --headless --path "$SCRIPT_DIR" -s res://addons/gut/gut_cmdln.gd \
	-gdir=res://tests -ginclude_subdirs -gexit 2>&1 | tee "$output_file"

# 3. FAIL ON SCRIPTS THAT DID NOT LOAD
# GUT skips a test script that fails to parse and still reports a green run, so a typo
# could silently remove a whole test file. These are Godot's own messages for that.
if grep -q -E 'SCRIPT ERROR|Parse Error|Failed to load script' "$output_file"; then
	echo "ERROR: a script failed to load, so its tests did not run. See the errors above." >&2
	exit 1
fi

# 4. FAIL ON LEAKS
# Godot only warns about objects left alive at exit, so a passing suite can still leak.
# GUT reports orphans but still passes, so this check is what fails the run.
# The two patterns are Godot's own exit messages for leaked objects ("instances leaked at
# exit" in 4.5, "instances were leaked at exit" in 4.7) and for resources.
if grep -q -E 'leaked at exit|resources still in use at exit' "$output_file"; then
	echo "ERROR: the tests left objects alive at exit. Rerun with --verbose to see which." >&2
	exit 1
fi
