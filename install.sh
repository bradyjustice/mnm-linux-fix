#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
Usage:
  ./install.sh --appimage /path/to/MonstersAndMemories_amd64.AppImage [--install-dir /path]

Options:
  --appimage PATH     Path to the official Monsters & Memories AppImage.
  --install-dir PATH  Install destination. Default: ~/Applications/MonstersAndMemories
  --help              Show this help text.
EOF
}

die() {
  echo "error: $*" >&2
  exit 1
}

warn() {
  echo "warning: $*" >&2
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"
}

appimage_path=""
install_dir="$HOME/Applications/MonstersAndMemories"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --appimage)
      [[ $# -ge 2 ]] || die "--appimage requires a path"
      appimage_path="$2"
      shift 2
      ;;
    --install-dir)
      [[ $# -ge 2 ]] || die "--install-dir requires a path"
      install_dir="$2"
      shift 2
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

[[ -n "$appimage_path" ]] || die "missing --appimage"
[[ -f "$appimage_path" ]] || die "AppImage not found: $appimage_path"

require_command install
require_command chmod
require_command cp
require_command mv
require_command rm
require_command mktemp

mkdir -p "$install_dir" "$install_dir/lib"

installed_appimage="$install_dir/MonstersAndMemories_amd64.AppImage"
cp "$appimage_path" "$installed_appimage"
chmod u+x "$installed_appimage"

extract_dir="$(mktemp -d "$install_dir/.extract.XXXXXX")"
cleanup() {
  rm -rf "$extract_dir"
}
trap cleanup EXIT

(
  cd "$extract_dir"
  "$installed_appimage" --appimage-extract >/dev/null
)

[[ -d "$extract_dir/squashfs-root" ]] || die "AppImage extraction failed"

rm -rf "$install_dir/appdir"
mv "$extract_dir/squashfs-root" "$install_dir/appdir"

install -m 0755 "$script_dir/templates/run-native-launcher.sh" "$install_dir/run-native-launcher.sh"
install -m 0755 "$script_dir/templates/run-direct-client.sh" "$install_dir/run-direct-client.sh"
install -m 0644 "$script_dir/lib/common.sh" "$install_dir/lib/common.sh"

if ! command -v umu-run >/dev/null 2>&1; then
  warn "umu-run was not found on PATH"
fi

if ! command -v sqlite3 >/dev/null 2>&1; then
  warn "sqlite3 was not found on PATH"
fi

cat <<EOF
Installed mnm-linux-fix to:
  $install_dir

First-time setup:
  Run $install_dir/run-native-launcher.sh once to log in and patch the game.

Play with:
  $install_dir/run-direct-client.sh

Patch or log in with:
  $install_dir/run-native-launcher.sh

Recommended Steam target:
  $install_dir/run-direct-client.sh
EOF
