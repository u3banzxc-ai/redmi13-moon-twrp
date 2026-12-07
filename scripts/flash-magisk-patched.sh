#!/usr/bin/env bash
# Flash a Magisk-patched boot image to Redmi 13 (moon) via fastboot.
#
# Usage: ./scripts/flash-magisk-patched.sh <patched.img> [--both]
#   --both   flash to boot_a and boot_b (root survives slot switch / some OTA cases)
#
# Requires: fastboot in PATH or ADB_DIR pointing at platform-tools.
set -euo pipefail

ADB_DIR="${ADB_DIR:-$(dirname "$(command -v fastboot 2>/dev/null || echo /nonexistent/fastboot)")}"
FB="${ADB_DIR}/fastboot"
[ -x "$FB" ] || { echo "fastboot not found. Set ADB_DIR=/path/to/platform-tools"; exit 1; }

IMG="${1:-}"
BOTH="${2:-}"
[ -f "${IMG:-}" ] || { echo "usage: $0 <patched.img> [--both]"; exit 1; }

echo "== image check"
head -c 8 "$IMG" | grep -q "ANDROID!" || { echo "ERROR: $IMG is not an Android boot image"; exit 1; }
ls -l "$IMG"
sha256sum "$IMG" | cut -c1-24

echo "== waiting for fastboot device"
"$FB" devices
"$FB" getvar product 2>&1 | head -1 || true
"$FB" getvar current-slot 2>&1 | head -1 || true
UNLOCKED="$("$FB" getvar unlocked 2>&1 | head -1 || true)"
echo "$UNLOCKED"
case "$UNLOCKED" in
  *yes*|*Yes*|*YES*) : ;;
  *) echo "WARNING: bootloader does not report unlocked=yes — flashing will fail";;
esac

if [ "$BOTH" = "--both" ]; then
  echo "== flashing boot_a + boot_b"
  "$FB" flash boot_a "$IMG"
  "$FB" flash boot_b "$IMG"
else
  echo "== flashing boot (active slot)"
  "$FB" flash boot "$IMG"
fi

echo "== rebooting"
"$FB" reboot
echo "Done. After boot, open Magisk app and check 'Installed'."
