#!/bin/bash
set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOLS_DIR="$PROJECT_ROOT/tools"

echo "=== 1. Checking Android SDK & Tools ==="
SDK_PATH="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
if [ -z "$SDK_PATH" ] && [ -d "/usr/local/lib/android/sdk" ]; then
    SDK_PATH="/usr/local/lib/android/sdk"
fi

PLATFORM_DIR="$SDK_PATH/platforms/android-29"
if [ ! -f "$PLATFORM_DIR/android.jar" ]; then
    PLATFORM_DIR=$(find "$SDK_PATH/platforms" -name "android.jar" 2>/dev/null | sort -V | tail -n 1)
    if [ -n "$PLATFORM_DIR" ]; then
        ANDROID_JAR="$PLATFORM_DIR"
    else
        echo "Installing android-29 via sdkmanager..."
        yes | "$SDK_PATH/cmdline-tools/latest/bin/sdkmanager" "platforms;android-29" || true
        ANDROID_JAR="$SDK_PATH/platforms/android-29/android.jar"
    fi
else
    ANDROID_JAR="$PLATFORM_DIR/android.jar"
fi
echo "Using android.jar: $ANDROID_JAR"

BUILD_TOOL_DIR=$(find "$SDK_PATH/build-tools" -maxdepth 1 -mindepth 1 2>/dev/null | sort -V | tail -n 1)
D8="$BUILD_TOOL_DIR/d8"
ZIPALIGN=$(which zipalign || echo "$BUILD_TOOL_DIR/zipalign")
APKSIGNER=$(which apksigner || echo "$BUILD_TOOL_DIR/apksigner")
APKTOOL_JAR="$TOOLS_DIR/apktool.jar"

echo "Using d8: $D8"
echo "Using zipalign: $ZIPALIGN"
echo "Using apksigner: $APKSIGNER"

echo "=== 2. Cleaning and preparing build folders ==="
BUILD_CLASSES="$PROJECT_ROOT/build_classes"
BUILD_DEX="$PROJECT_ROOT/build_dex"
rm -rf "$BUILD_CLASSES" "$BUILD_DEX"
mkdir -p "$BUILD_CLASSES" "$BUILD_DEX"

echo "=== 3. Compiling Java sources ==="
JAVA_FILES=$(find "$PROJECT_ROOT/src_backup" "$PROJECT_ROOT/src_stub" -name "*.java")
javac -encoding UTF-8 -source 1.8 -target 1.8 -cp "$ANDROID_JAR" -d "$BUILD_CLASSES" $JAVA_FILES
echo "Java compilation succeeded."

echo "=== 4. Converting to DEX ==="
CLASS_FILES=$(find "$BUILD_CLASSES" -name "*.class")
"$D8" --output "$BUILD_DEX" --lib "$ANDROID_JAR" $CLASS_FILES
echo "DEX generated successfully."

echo "=== 5. Decompiling base APK ==="
if [ ! -f "$PROJECT_ROOT/neuronova.apk" ]; then
    echo "Downloading base APK..."
    curl -L -o "$PROJECT_ROOT/neuronova.apk" "https://github.com/300karan-spec/NEURONOVA/releases/download/v3.3.20/neuronova.apk"
fi

DECOMPILED="$PROJECT_ROOT/decompiled"
rm -rf "$DECOMPILED"
java -jar "$APKTOOL_JAR" d "$PROJECT_ROOT/neuronova.apk" -o "$DECOMPILED" -f

echo "=== 6. Disassembling compiled DEX to smali ==="
TEMP_ZIP="$PROJECT_ROOT/temp_dex.zip"
TEMP_APK="$PROJECT_ROOT/temp_dex.apk"
TEMP_SMALI="$PROJECT_ROOT/temp_smali"
rm -rf "$TEMP_ZIP" "$TEMP_APK" "$TEMP_SMALI"

cd "$BUILD_DEX"
zip -q -r "$TEMP_ZIP" classes.dex
cp "$TEMP_ZIP" "$TEMP_APK"
cd "$PROJECT_ROOT"

java -jar "$APKTOOL_JAR" d "$TEMP_APK" -o "$TEMP_SMALI" -f -r

echo "=== 7. Applying Patches to Decompiled APK ==="
# Copy compiled audiobackup smali
mkdir -p "$DECOMPILED/smali/com/neuronova/audiobackup"
cp -rf "$TEMP_SMALI/smali/com/neuronova/audiobackup/"* "$DECOMPILED/smali/com/neuronova/audiobackup/"

# Copy speech stubs if present
if [ -d "$TEMP_SMALI/smali/com/neuronova/speech" ]; then
    mkdir -p "$DECOMPILED/smali/com/neuronova/speech"
    cp -rf "$TEMP_SMALI/smali/com/neuronova/speech/"* "$DECOMPILED/smali/com/neuronova/speech/"
fi

# Copy patches (AndroidManifest, layouts, updater smali)
cp -f "$PROJECT_ROOT/patches/AndroidManifest.xml" "$DECOMPILED/AndroidManifest.xml"
cp -rf "$PROJECT_ROOT/patches/res/layout/"* "$DECOMPILED/res/layout/"
cp -rf "$PROJECT_ROOT/patches/smali/"* "$DECOMPILED/smali/"
echo "Patches applied successfully."

echo "=== 8. Rebuilding APK with Apktool ==="
BUILD_OUTPUT_APK="$PROJECT_ROOT/build_output.apk"
rm -f "$BUILD_OUTPUT_APK"
java -jar "$APKTOOL_JAR" b "$DECOMPILED" -o "$BUILD_OUTPUT_APK"

echo "=== 9. Zipalign and Sign APK ==="
KEYSTORE="$PROJECT_ROOT/keystore/audiobackup.keystore"
ALIGNED_APK="$PROJECT_ROOT/aligned_temp.apk"
FINAL_APK="$PROJECT_ROOT/Neuronova_AudioBackup_v1.0.1.apk"
rm -f "$ALIGNED_APK" "$FINAL_APK"

"$ZIPALIGN" -p -f 4 "$BUILD_OUTPUT_APK" "$ALIGNED_APK"
"$APKSIGNER" sign --ks "$KEYSTORE" --ks-key-alias "neuronova_audiobackup" \
    --ks-pass "pass:NeuronovaBackup#2026$" --key-pass "pass:NeuronovaBackup#2026$" \
    --out "$FINAL_APK" "$ALIGNED_APK"

rm -f "$ALIGNED_APK"
echo "=== 10. Verifying Signed APK ==="
"$APKSIGNER" verify --verbose "$FINAL_APK"

echo "=== BUILD COMPLETED SUCCESSFULLY: $FINAL_APK ==="
