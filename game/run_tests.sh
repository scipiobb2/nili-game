#!/bin/bash
set -euo pipefail

# Get the directory of the script
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# 1. IMPORT ASSETS (Safe Mode)
# --recovery-mode: disables editor plugins and GDExtensions to avoid crashes
# --import: runs the editor import process and automatically quits
echo "Building project cache (Safe Mode)..."
godot --headless --path "$SCRIPT_DIR" --recovery-mode --import

# 2. RUN TESTS
# Cache now exists from the import step
echo "Running tests..."
output_file="$(mktemp)"
trap 'rm -f "$output_file"' EXIT
godot --headless --path "$SCRIPT_DIR" -s res://tests/run_tests.gd 2>&1 | tee "$output_file"

# 3. FAIL ON LEAKS
# Godot only warns about objects left alive at exit, so a passing suite can still leak.
# The two patterns are Godot's own exit messages for leaked objects and resources.
if grep -q -E 'instances leaked at exit|resources still in use at exit' "$output_file"; then
	echo "ERROR: the tests left objects alive at exit. Rerun with --verbose to see which." >&2
	exit 1
fi
