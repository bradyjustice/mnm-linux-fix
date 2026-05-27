#!/usr/bin/env bash
set -euo pipefail

base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_dir="$base_dir/appdir"
common_sh="$base_dir/lib/common.sh"

if [[ -r "$common_sh" ]]; then
  # shellcheck disable=SC1090
  source "$common_sh"
fi

export PATH="$HOME/.local/bin:$PATH"
export MNM_WINEPREFIX="${MNM_WINEPREFIX:-$HOME/.local/share/mnm/mnm/pfx}"

if command -v mnm_fix_find_proton >/dev/null 2>&1; then
  proton_path="$(mnm_fix_find_proton || true)"
  if [[ -n "$proton_path" && -z "${MNM_PROTONPATH:-}" ]]; then
    export MNM_PROTONPATH="$proton_path"
  fi
fi

if command -v mnm_fix_maybe_preload_wayland >/dev/null 2>&1; then
  mnm_fix_maybe_preload_wayland
fi

if [[ ! -x "$app_dir/AppRun" ]]; then
  echo "Monsters & Memories launcher files are missing from: $app_dir" >&2
  exit 1
fi

exec "$app_dir/AppRun" "$@"
