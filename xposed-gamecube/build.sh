#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

PROJ_DIR="$(cd "$(dirname "$0")" && pwd)"
WORK_DIR="${TMPDIR:-/data/data/com.termux/files/usr/tmp}/gc_unlocker_build"
OUT_APK="$PROJ_DIR/dist/t3-ultra-gamecube-unlocker.apk"
KEYSTORE="$WORK_DIR/debug.keystore"

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/classes" "$WORK_DIR/dex" "$PROJ_DIR/dist"

echo "[1/5] Compiling resources with aapt2..."
aapt2 compile --dir "$PROJ_DIR/res" -o "$WORK_DIR/res.zip"
aapt2 link \
    -I /system/framework/framework-res.apk \
    --manifest "$PROJ_DIR/AndroidManifest.xml" \
    -A "$PROJ_DIR/assets" \
    -o "$WORK_DIR/unsigned.apk" \
    "$WORK_DIR/res.zip"

echo "[2/5] Compiling Java sources..."
javac --release 17 \
    -cp "$PROJ_DIR/libs/compile-stubs.jar" \
    -d "$WORK_DIR/classes" \
    "$PROJ_DIR"/src/com/maheshsharan/gamecubehook/*.java

echo "[3/5] Converting classes to DEX with d8..."
d8 --min-api 29 --output "$WORK_DIR/dex" $(find "$WORK_DIR/classes" -name "*.class")

echo "[4/5] Packaging classes.dex into APK..."
cp "$WORK_DIR/dex/classes.dex" "$WORK_DIR/classes.dex"
(cd "$WORK_DIR" && zip -q -j "$WORK_DIR/unsigned.apk" classes.dex)

echo "[5/5] Signing APK..."
keytool -genkeypair -v \
    -keystore "$KEYSTORE" \
    -storepass android -keypass android \
    -alias unlocker -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=T3Ultra,OU=Community,O=Local,L=IN,ST=IN,C=IN" >/dev/null 2>&1
apksigner sign \
    --ks "$KEYSTORE" \
    --ks-pass pass:android \
    --key-pass pass:android \
    --ks-key-alias unlocker \
    --out "$OUT_APK" \
    "$WORK_DIR/unsigned.apk"

rm -rf "$WORK_DIR" "${OUT_APK}.idsig"
echo "[SUCCESS] Built: $OUT_APK"
