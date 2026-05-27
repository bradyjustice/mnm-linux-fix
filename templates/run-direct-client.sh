#!/usr/bin/env bash
set -euo pipefail

base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
game_exe="$base_dir/appdir/usr/bin/mnm/mnm.exe"
launcher_db="${MNM_LAUNCHER_DB:-$HOME/.local/share/com.monstersandmemories.launcher/launcher.db}"
common_sh="$base_dir/lib/common.sh"
launcher_sh="$base_dir/run-native-launcher.sh"

if [[ -r "$common_sh" ]]; then
  # shellcheck disable=SC1090
  source "$common_sh"
fi

export PATH="$HOME/.local/bin:$PATH"
export WINEPREFIX="${WINEPREFIX:-$HOME/.local/share/mnm/mnm/pfx}"
export GAMEID="${GAMEID:-mnm}"

if command -v mnm_fix_find_proton >/dev/null 2>&1; then
  proton_path="$(mnm_fix_find_proton || true)"
  if [[ -n "$proton_path" && -z "${PROTONPATH:-}" ]]; then
    export PROTONPATH="$proton_path"
  fi
fi

if [[ ! -f "$game_exe" ]]; then
  echo "Game client is not installed yet. Starting the native launcher for initial patch/login." >&2
  exec "$launcher_sh" "$@"
fi

if [[ ! -r "$launcher_db" ]]; then
  echo "Launcher database is missing: $launcher_db" >&2
  exit 1
fi

mnm_fix_require_command sqlite3
mnm_fix_require_command umu-run

token="$(sqlite3 "$launcher_db" "select value from settings where variable='token';" | tr -d '\r\n')"
args=(--popupwindow)

if [[ -n "$token" ]]; then
  args+=(--token "$token")
else
  args+=(--patchme)
fi

exec umu-run "$game_exe" "${args[@]}" "$@"
