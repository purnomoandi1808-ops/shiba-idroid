#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SHIBA iDroid - Pixel 8 compatibility probe (read-only, via adb)
set -uo pipefail
OUT="${1:-build/pixel8-report.txt}"
JSON="${2:-build/vkjson.json}"
mkdir -p "$(dirname "$OUT")" "$(dirname "$JSON")"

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
echo "--- memory ---"
adb shell "grep -E 'MemTotal|MemAvailable' /proc/meminfo"
echo "--- storage /data ---"
adb shell df -h /data
echo "--- vulkan ---"
adb shell getprop ro.hardware.vulkan
adb shell dumpsys SurfaceFlinger 2>/dev/null | grep -iE "supported api version" | head -3
echo "--- selinux ---"
adb shell getenforce
echo "=== END ==="
} 2>&1 | tee "$OUT"

echo "--- dumping full Vulkan capabilities (vkjson) ---"
adb shell "cmd gpu vkjson" > "$JSON" 2>/dev/null
echo "vkjson: $JSON ($(wc -c < "$JSON") bytes)"

python3 - "$JSON" <<'PY'
import json,re,sys
raw=open(sys.argv[1]).read()
raw=re.sub(r'(?<=[:\[,\s])(\d+)\.0(?=[,\s\]}])', r'\1', raw)
d=json.loads(raw)
dev=d["devices"][0]
api=d.get("apiVersion",0)
feats=dev.get("features",{})
rob=dev.get("VK_EXT_robustness2",{}).get("robustness2FeaturesEXT",{})
p=dev.get("properties",{})
print("DEVICE:", p.get("deviceName"))
print("VULKAN API: %d.%d.%d" % (api//1048576,(api//4096)%256,api%4096))
print("EXTENSIONS:", len([k for k in dev if k.startswith("VK_")]))
checks=[("VK_EXT_robustness2", "VK_EXT_robustness2" in dev),
        ("nullDescriptor", rob.get("nullDescriptor")==1),
        ("logicOp", feats.get("logicOp")==1),
        ("dualSrcBlend", feats.get("dualSrcBlend")==1)]
for name,ok in checks: print(("PASS" if ok else "FAIL"), name)
print("FLOOR:", "PASS" if all(o for _,o in checks) else "FAIL")
PY