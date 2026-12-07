#!/usr/bin/env bash
# Install build dependencies for TWRP 12.1 (AOSP 12.1) on Ubuntu/Debian.
# Needs root (sudo). On Ubuntu 22.04 / 24.04 tested.
set -euo pipefail

SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

$SUDO apt-get update

PKGS=()
CANDIDATES=(
  git gnupg flex bison build-essential zip unzip curl zlib1g-dev
  libc6-dev-i386 lib32z1-dev libncurses5 libncurses5-dev libncurses-dev
  x11proto-core-dev libx11-dev libgl1-mesa-dev libxml2-utils xsltproc
  unicode-data fontconfig libssl-dev bc rsync lz4 schedtool
  python3 python-is-python3 openjdk-11-jdk ccache imagemagick cpio
)
for p in "${CANDIDATES[@]}"; do
  if apt-cache show "$p" >/dev/null 2>&1; then
    PKGS+=("$p")
  else
    echo "skip (not available): $p"
  fi
done

$SUDO apt-get install -y "${PKGS[@]}"

# repo tool
if ! command -v repo >/dev/null 2>&1; then
  $SUDO curl -sSL https://storage.googleapis.com/git-repo-downloads/repo -o /usr/local/bin/repo
  $SUDO chmod +x /usr/local/bin/repo
fi

echo
echo "OK:"; java -version 2>&1 | head -2; repo --version 2>&1 | head -1
