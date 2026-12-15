#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-$ROOT_DIR/out}"
FLAVOR="${FLAVOR:-xfce}"

CACHE="$OUT_DIR/void-boot-cache.img"
USERDATA="$OUT_DIR/void-rootfs-${FLAVOR}.simg"

for f in "$CACHE" "$USERDATA"; do
    [ -f "$f" ] || { echo "Missing image: $f"; exit 1; }
done

echo "[*] Checking for SM-T290 in lk2nd fastboot mode..."
fastboot devices | grep -q fastboot || { echo "No device in lk2nd fastboot mode"; exit 1; }

echo "[*] Flashing Void /boot (cache) and Void / (userdata)..."
fastboot flash cache "$CACHE"
fastboot flash userdata "$USERDATA"

echo "[*] Rebooting into Void Linux (aarch64)..."
fastboot reboot
