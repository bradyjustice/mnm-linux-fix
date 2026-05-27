#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_dir="$(cd "$script_dir/.." && pwd)"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/smoke-test.sh \
    --appimage /path/to/MonstersAndMemories_amd64.AppImage \
    [--patched-client-dir /path/to/mnm] \
    [--launcher-db /path/to/launcher.db] \
    [--keep-temp]

Notes:
  - If --patched-client-dir is provided, the smoke test also exercises
    run-direct-client.sh against a real patched client tree.
  - This test is intended for local validation on a machine that already has
    UMU and Steam Proton available.
EOF
}

die() {
  echo "error: $*" >&2
  exit 1
}

appimage=""
patched_client_dir=""
launcher_db="$HOME/.local/share/com.monstersandmemories.launcher/launcher.db"
keep_temp=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --appimage)
      [[ $# -ge 2 ]] || die "--appimage requires a path"
      appimage="$2"
      shift 2
      ;;
    --patched-client-dir)
      [[ $# -ge 2 ]] || die "--patched-client-dir requires a path"
      patched_client_dir="$2"
      shift 2
      ;;
    --launcher-db)
      [[ $# -ge 2 ]] || die "--launcher-db requires a path"
      launcher_db="$2"
      shift 2
      ;;
    --keep-temp)
      keep_temp=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

[[ -n "$appimage" ]] || die "missing --appimage"
[[ -f "$appimage" ]] || die "AppImage not found: $appimage"

tmp_root="$(mktemp -d /tmp/mnm-linux-fix-smoke.XXXXXX)"
install_dir="$tmp_root/install"

cleanup() {
  if [[ "$keep_temp" == "0" ]]; then
    rm -rf "$tmp_root"
  else
    echo "kept temp directory: $tmp_root"
  fi
}
trap cleanup EXIT

echo "==> install"
"$repo_dir/install.sh" --appimage "$appimage" --install-dir "$install_dir" >/dev/null

[[ -x "$install_dir/run-native-launcher.sh" ]] || die "run-native-launcher.sh missing"
[[ -x "$install_dir/run-direct-client.sh" ]] || die "run-direct-client.sh missing"
[[ -f "$install_dir/lib/common.sh" ]] || die "common.sh missing"
[[ -d "$install_dir/appdir" ]] || die "appdir missing"

echo "==> install output OK"

if [[ -n "$patched_client_dir" ]]; then
  [[ -d "$patched_client_dir" ]] || die "patched client dir not found: $patched_client_dir"
  [[ -f "$launcher_db" ]] || die "launcher db not found: $launcher_db"

  mkdir -p "$install_dir/appdir/usr/bin"
  rm -rf "$install_dir/appdir/usr/bin/mnm"
  cp -a "$patched_client_dir" "$install_dir/appdir/usr/bin/mnm"

  echo "==> direct launch smoke test"
  output="$(
    timeout 15s env \
      MNM_LAUNCHER_DB="$launcher_db" \
      "$install_dir/run-direct-client.sh" 2>&1 || true
  )"

  printf '%s\n' "$output"

  if ! grep -q "Starting program with command-launcher service." <<<"$output"; then
    die "direct launch smoke test did not reach Proton handoff"
  fi

  echo "==> direct launch OK"
fi

echo "smoke test passed"
