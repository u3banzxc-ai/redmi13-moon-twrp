#!/usr/bin/env bash
# Build TWRP for Redmi 13 / POCO M6 (moon).
# Recovery lives in vendor_boot (A/B, kernel stays stock in boot.img).
set -eo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_TOP="${SRC_TOP:-$HOME/android/twrp-12.1}"
JOBS="${JOBS:-$(nproc)}"
TARGET_PRODUCT_NAME="moon"

cd "$SRC_TOP"
[ -d device/xiaomi/moon ] || { echo "ERROR: device tree missing, run scripts/sync.sh first"; exit 1; }
[ -f build/envsetup.sh ] || { echo "ERROR: $SRC_TOP does not look like an AOSP tree"; exit 1; }

export ALLOW_MISSING_DEPENDENCIES=true
export LC_ALL=C
export USE_CCACHE=false

# shellcheck disable=SC1091
. build/envsetup.sh >/dev/null
lunch twrp_"$TARGET_PRODUCT_NAME"-eng

echo "== building vendorbootimage (TWRP ramdisk inside vendor_boot)"
set +e
mka vendorbootimage -j"$JOBS"
RC=$?
set -e

OUT="out/target/product/$TARGET_PRODUCT_NAME"
DIST="$PROJECT_DIR/dist"
mkdir -p "$DIST"
FOUND=0
for f in vendor_boot.img recovery.img boot.img; do
  if [ -s "$OUT/$f" ]; then
    cp -f "$OUT/$f" "$DIST/$f"
    echo "→ dist/$f ($(du -h "$DIST/$f" | cut -f1))"
    FOUND=1
  fi
done

if [ "$FOUND" -eq 0 ]; then
  echo "Build failed (make rc=$RC). See log above."
  exit 1
fi

if [ ! -s "$DIST/vendor_boot.img" ]; then
  echo "ERROR: vendor_boot.img is missing or empty — refusing to publish artifact"
  ls -l "$DIST"
  exit 1
fi
