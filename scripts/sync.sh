#!/usr/bin/env bash
# Sync TWRP 12.1 minimal manifest and link the moon device tree into it.
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_TOP="${SRC_TOP:-$HOME/android/twrp-12.1}"
BRANCH="${BRANCH:-twrp-12.1}"
JOBS="${JOBS:-$(nproc)}"

command -v repo >/dev/null 2>&1 || { echo "ERROR: 'repo' not found, run scripts/install-deps.sh"; exit 1; }

mkdir -p "$SRC_TOP"
cd "$SRC_TOP"

git config --global user.name  >/dev/null 2>&1 || git config --global user.name  "TWRP Builder"
git config --global user.email >/dev/null 2>&1 || git config --global user.email "builder@localhost"

if [ ! -d .repo ]; then
  repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp -b "$BRANCH"
fi

repo sync -c -j"$JOBS" --force-sync --no-clone-bundle --no-tags

mkdir -p device/xiaomi
rsync -a --delete "$PROJECT_DIR/device/xiaomi/moon/" device/xiaomi/moon/

echo
echo "Sources ready: $SRC_TOP"
echo "Now run: $PROJECT_DIR/scripts/build.sh"
