#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SHIBA iDroid - Pixel 8 compatibility probe (read-only, via adb)
set -uo pipefail
OUT="${1:-build/pixel8-report.txt}"
mkdir -p "$(dirname "$OUT")"

if ! adb get-state >/dev/null 2>&1; then
  echo "ERROR: tidak ada perangkat adb. Colok Pixel 8 dan aktifkan USB debugging." >&2
  exit 1
fi

{
echo "=== PIXEL 8 PROBE $(date -Is) ==="
echo "--- identity ---"
adb shell getprop ro.product.model
adb shell getprop ro.product.device
adb shell getprop ro.build.version.release
adb shell getprop ro.build.version.sdk
adb shell getprop ro.build.fingerprint
echo "--- kernel ---"
adb shell uname -a
echo "--- cpuinfo flags ---"
adb shell "grep -m1 Features /proc/cpuinfo"
echo "--- abi ---"
adb shell getprop ro.product.cpu.abi
adb shell getprop ro.product.cpu.abilist
echo "--- memory ---"
adb shell "grep -E 'MemTotal|MemAvailable' /proc/meminfo"
echo "--- storage /data ---"
adb shell df -h /data
echo "--- vulkan ---"
adb shell getprop ro.hardware.vulkan
adb shell dumpsys SurfaceFlinger 2>/dev/null | grep -iE "vulkan|gpu" | head -10
echo "--- gpu driver ---"
adb shell "cat /sys/class/misc/mali0/device/gpuinfo 2>/dev/null || echo no-mali-node"
echo "--- selinux ---"
adb shell getenforce
echo "=== END ==="
} 2>&1 | tee "$OUT"

echo ""
echo "Report: $OUT"