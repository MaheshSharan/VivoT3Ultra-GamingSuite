#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="${TMPDIR:-/data/data/com.termux/files/usr/tmp}/t3u_suite_pkg"
OUT_ZIP="$ROOT_DIR/dist/T3_Ultra_Gaming_Suite.zip"

echo "[1/3] Building GameCube Unlocker APK..."
bash "$ROOT_DIR/xposed-gamecube/build.sh"

echo "[2/3] Staging unified KernelSU module..."
rm -rf "$STAGE"
mkdir -p "$STAGE/apks" "$ROOT_DIR/dist"
cp -a "$ROOT_DIR/ksu-module/." "$STAGE/"
cp -a "$ROOT_DIR/core" "$STAGE/core"
cp -f "$ROOT_DIR/xposed-gamecube/dist/t3-ultra-gamecube-unlocker.apk" "$STAGE/apks/t3-ultra-gamecube-unlocker.apk"
chmod 755 "$STAGE/"*.sh "$STAGE/customize.sh" "$STAGE/core/scripts/"*.sh

echo "[3/3] Packing $OUT_ZIP..."
rm -f "$OUT_ZIP"
(cd "$STAGE" && zip -r -q "$OUT_ZIP" .)
rm -rf "$STAGE"
echo "[SUCCESS] Release ready: $OUT_ZIP"
ls -lh "$OUT_ZIP" "$ROOT_DIR/xposed-gamecube/dist/t3-ultra-gamecube-unlocker.apk"
