#!/usr/bin/env bash
# Static sanity checks for the moon device tree (no AOSP build required).
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE_DIR="$PROJECT_DIR/device/xiaomi/moon"
BOARD="$DEVICE_DIR/BoardConfig.mk"
MODDIR="$DEVICE_DIR/prebuilt/moon/modules/1.1"
FAIL=0

fail() { echo "FAIL: $*"; FAIL=1; }
ok()   { echo "ok:   $*"; }

# --- dtb size matches BOARD_DTB_SIZE -----------------------------------------
DTB="$DEVICE_DIR/prebuilt/dtb.img"
if [ -f "$DTB" ]; then
    actual=$(stat -c %s "$DTB")
    declared=$(sed -n 's/^BOARD_DTB_SIZE := \([0-9]*\).*/\1/p' "$BOARD")
    if [ "$actual" = "$declared" ]; then
        ok "dtb size $actual == BOARD_DTB_SIZE"
    else
        fail "dtb size $actual != BOARD_DTB_SIZE ($declared)"
    fi
else
    fail "missing $DTB"
fi

# --- TW_LOAD_VENDOR_MODULES exist --------------------------------------------
mods=$(sed -n 's/^TW_LOAD_VENDOR_MODULES := "\(.*\)".*/\1/p' "$BOARD")
[ -n "$mods" ] || fail "TW_LOAD_VENDOR_MODULES is empty"
for m in $mods; do
    [ -f "$MODDIR/$m" ] && ok "module $m present" || fail "module $m missing in $MODDIR"
done

# --- modules.load.recovery entries exist ------------------------------------
LIST="$DEVICE_DIR/prebuilt/moon/modules.load.recovery"
if [ -f "$LIST" ]; then
    while read -r m; do
        [ -z "$m" ] && continue
        [ -f "$MODDIR/$m" ] || fail "$m from modules.load.recovery missing"
    done < "$LIST"
    ok "modules.load.recovery entries checked"
else
    fail "missing $LIST"
fi

# --- one vermagic across all bundled modules --------------------------------
verm=$(for f in "$MODDIR"/*.ko; do strings "$f" | grep -m1 '^vermagic='; done | sort -u)
count=$(printf '%s\n' "$verm" | grep -c . || true)
if [ "$count" -eq 1 ]; then
    ok "vermagic consistent: $verm"
else
    fail "mixed vermagic: $verm"
fi

# --- first-stage stock modules ----------------------------------------------
FL="$DEVICE_DIR/recovery/root/lib/modules/modules.load.recovery"
[ -f "$FL" ] && ok "stock modules.load.recovery present" || fail "missing $FL"

# --- key files ---------------------------------------------------------------
for f in \
    "$DEVICE_DIR/recovery/root/system/etc/recovery.fstab" \
    "$DEVICE_DIR/recovery/root/system/etc/twrp.flags" \
    "$DEVICE_DIR/prebuilt/moon/Android.mk" \
    "$PROJECT_DIR/dist/stock-boot-OS3.0.304.0.WNTRUXM.img"; do
    [ -f "$f" ] && ok "present ${f#$PROJECT_DIR/}" || fail "missing ${f#$PROJECT_DIR/}"
done

echo
if [ "$FAIL" -ne 0 ]; then
    echo "Device tree has errors."
    exit 1
fi
echo "Device tree looks consistent."
