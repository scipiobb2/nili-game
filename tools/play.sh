#!/bin/bash
# Rebuilds the Godot import cache, then runs the game in its own window (no editor).
# The dock shortcut calls this. Output goes to a log, since the shortcut has no terminal.
#
# Usage: ./tools/play.sh   (from anywhere)
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
GAME_DIR="$REPO_DIR/game"
GODOT_BIN="${GODOT_BIN:-$HOME/.local/bin/godot}"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/nili-game"
LOG_FILE="$LOG_DIR/play.log"

mkdir -p "$LOG_DIR"
exec >"$LOG_FILE" 2>&1
echo "Started $(date -u +%Y-%m-%dT%H:%M:%SZ)"

fail() {
	echo "ERROR: $1"
	if command -v notify-send >/dev/null; then
		notify-send "Nili game did not start" "$1 See $LOG_FILE"
	fi
	exit 1
}

[ -x "$GODOT_BIN" ] || fail "Godot not found at $GODOT_BIN."

echo "Rebuilding the import cache..."
"$GODOT_BIN" --headless --path "$GAME_DIR" --import || fail "The import step failed."

echo "Running the game..."
"$GODOT_BIN" --path "$GAME_DIR" || fail "The game exited with an error."
echo "Game closed."
