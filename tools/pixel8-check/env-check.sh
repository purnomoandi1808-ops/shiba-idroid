#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# SHIBA iDroid - environment checker (JSON report)
set -uo pipefail

OUT="${1:-build/shiba-env-report.json}"
mkdir -p "$(dirname "$OUT")"

je() { printf %s "$1" | sed "s/\\\\/\\\\\\\\/g; s/\"/\\\"/g"; }

check() {
  local name="$1" cmd="$2"; shift 2
  local p="" v="" s="missing"
  if p=$(command -v "$cmd" 2>/dev/null); then
    v=$("$cmd" "$@" 2>&1 | head -1); s="ok"
  fi
  printf '{"name":"%s","path":"%s","version":"%s","status":"%s"}\n' \
    "$(je "$name")" "$(je "$p")" "$(je "$v")" "$s"
}

SDK="${ANDROID_HOME:-$HOME/Android/Sdk}"
NDK="${ANDROID_NDK:-/nonexistent}"

echo "== SHIBA iDroid environment check =="
TMP_TOOLS=$(mktemp)
{
  check git /usr/bin/git --version
  check node node --version
  check python3 python3 --version
  check java java --version
  check cmake cmake --version
  check ninja ninja --version
  check clang clang --version
  check go go version
  check rustc rustc --version
  check cargo cargo --version
  check adb adb --version
} > "$TMP_TOOLS"

DEV=$("$HOME/Android/Sdk/platform-tools/adb" devices 2>/dev/null | tail -n +2 | tr "\n" " " || adb devices 2>/dev/null | tail -n +2 | tr "\n" " ")

{
  echo "{"
  echo "  \"generatedAt\": \"$(date -Is)\","
  echo "  \"host\": {"
  echo "    \"os\": \"$(je "$(. /etc/os-release; echo "$PRETTY_NAME")")\","
  echo "    \"kernel\": \"$(uname -r)\","
  echo "    \"arch\": \"$(uname -m)\","
  echo "    \"cpu\": \"$(je "$(awk -F": " "/model name/{print \$2; exit}" /proc/cpuinfo)")\","
  echo "    \"memTotalMb\": $(awk "/MemTotal/{printf \"%d\", \$2/1024}" /proc/meminfo),"
  echo "    \"diskFreeGb\": $(df -BG --output=avail / | tail -1 | tr -dc "0-9")"
  echo "  },"
  echo "  \"tools\": ["
  awk '{printf "%s%s", (NR>1?",\n":""), "    "$0}' "$TMP_TOOLS"
  echo ""
  echo "  ],"
  echo "  \"android\": {"
  echo "    \"sdkRoot\": \"$(je "$SDK")\","
  echo "    \"sdkExists\": $([ -d "$SDK" ] && echo true || echo false),"
  echo "    \"ndkExists\": $([ -d "$NDK" ] && echo true || echo false),"
  echo "    \"devices\": \"$(je "$DEV")\""
  echo "  },"
  echo "  \"macosRequired\": [\"guest/audio\",\"guest/dns\",\"guest/installer\",\"tests/guest\",\"gpu/bundle\"]"
  echo "}"
} > "$OUT"
rm -f "$TMP_TOOLS"

echo "Report: $OUT"
python3 - "$OUT" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
miss=[t["name"] for t in d["tools"] if t["status"]!="ok"]
print("HOST:", d["host"]["os"], "|", d["host"]["cpu"], "|", d["host"]["memTotalMb"], "MB |", d["host"]["diskFreeGb"], "GB free")
print("MISSING:", ", ".join(miss) if miss else "(none)")
print("SDK:", "ok" if d["android"]["sdkExists"] else "ABSENT", "| NDK:", "ok" if d["android"]["ndkExists"] else "ABSENT")
print("DEVICES:", d["android"]["devices"].strip() or "(none)")
PY