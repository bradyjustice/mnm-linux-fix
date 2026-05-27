#!/usr/bin/env bash

mnm_fix_require_command() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "error: missing required command: $1" >&2
    return 1
  }
}

mnm_fix_find_proton() {
  local candidates=()

  if [[ -n "${MNM_PROTONPATH:-}" ]]; then
    candidates+=("${MNM_PROTONPATH}")
  fi

  if [[ -n "${PROTONPATH:-}" ]]; then
    candidates+=("${PROTONPATH}")
  fi

  candidates+=(
    "$HOME/.local/share/Steam/steamapps/common/Proton Hotfix"
    "$HOME/.local/share/Steam/steamapps/common/Proton - Experimental"
    "$HOME/.steam/steam/steamapps/common/Proton Hotfix"
    "$HOME/.steam/steam/steamapps/common/Proton - Experimental"
  )

  local candidate=""
  for candidate in "${candidates[@]}"; do
    if [[ -n "$candidate" && -f "$candidate/proton" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  return 1
}

mnm_fix_find_wayland_client() {
  local candidates=(
    /usr/lib/libwayland-client.so
    /usr/lib/libwayland-client.so.0
    /usr/lib64/libwayland-client.so
    /usr/lib64/libwayland-client.so.0
    /usr/lib/x86_64-linux-gnu/libwayland-client.so
    /usr/lib/x86_64-linux-gnu/libwayland-client.so.0
  )

  local candidate=""
  for candidate in "${candidates[@]}"; do
    if [[ -f "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  return 1
}

mnm_fix_maybe_preload_wayland() {
  [[ "${MNM_ENABLE_WAYLAND_PRELOAD:-0}" == "1" ]] || return 0

  local wayland_lib=""
  wayland_lib="$(mnm_fix_find_wayland_client || true)"
  [[ -n "$wayland_lib" ]] || return 0

  if [[ -n "${LD_PRELOAD:-}" ]]; then
    export LD_PRELOAD="$wayland_lib:$LD_PRELOAD"
  else
    export LD_PRELOAD="$wayland_lib"
  fi
}
