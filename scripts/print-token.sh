#!/usr/bin/env bash
set -euo pipefail

launcher_db="${1:-$HOME/.local/share/com.monstersandmemories.launcher/launcher.db}"

sqlite3 "$launcher_db" "select value from settings where variable='token';"
