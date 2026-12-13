#!/usr/bin/env bash
# Build APK debug Embervale (Godot 4.4+) secara non-interaktif.
# Wajib: GODOT (path binary), ANDROID_SDK_ROOT, JAVA_HOME (JDK 17), export templates terpasang.
set -euo pipefail
cd "$(dirname "$0")/.."

GODOT="${GODOT:-godot}"
: "${ANDROID_SDK_ROOT:?Set ANDROID_SDK_ROOT ke folder Android SDK}"
: "${JAVA_HOME:?Set JAVA_HOME ke JDK 17}"
command -v "$GODOT" >/dev/null || { echo "Godot tidak ditemukan. Set GODOT=/path/ke/godot"; exit 1; }
[ -d "$ANDROID_SDK_ROOT/platform-tools" ] || { echo "platform-tools tidak ada di $ANDROID_SDK_ROOT"; exit 1; }
[ -d "$ANDROID_SDK_ROOT/build-tools" ] || { echo "build-tools tidak ada di $ANDROID_SDK_ROOT (sdkmanager 'build-tools;34.0.0')"; exit 1; }
[ -d "$ANDROID_SDK_ROOT/cmdline-tools" ] || { echo "cmdline-tools tidak ada di $ANDROID_SDK_ROOT (sdkmanager 'cmdline-tools;latest')"; exit 1; }

# Debug keystore (dibuat otomatis jika belum ada)
KS="${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:-$HOME/.android/debug.keystore}"
if [ ! -f "$KS" ]; then
  mkdir -p "$(dirname "$KS")"
  "$JAVA_HOME/bin/keytool" -genkeypair -v -keystore "$KS" -storepass android -alias androiddebugkey \
    -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
fi
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$KS"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER="${GODOT_ANDROID_KEYSTORE_DEBUG_USER:-androiddebugkey}"
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD="${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:-android}"

# Debug keystore sudah siap; jalankan diagnosis prasyarat
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$KS"
"$(dirname "$0")/diagnose_android.sh"

# Buat editor settings jika belum ada, lalu isi path SDK/JDK
"$GODOT" --headless --path . --editor --quit >/dev/null 2>&1 || true
CFG="$(ls "${XDG_CONFIG_HOME:-$HOME/.config}"/godot/editor_settings-4*.tres "$HOME/Library/Application Support/Godot/editor_settings-4"*.tres 2>/dev/null | head -n1 || true)"
if [ -n "$CFG" ]; then
  sed -i.bak -e '/^export\/android\/\(android_sdk_path\|java_sdk_path\|debug_keystore\|debug_keystore_user\|debug_keystore_pass\) /d' "$CFG"
  printf 'export/android/android_sdk_path = "%s"\nexport/android/java_sdk_path = "%s"\nexport/android/debug_keystore = "%s"\nexport/android/debug_keystore_user = "androiddebugkey"\nexport/android/debug_keystore_pass = "android"\n' \
    "$ANDROID_SDK_ROOT" "$JAVA_HOME" "$KS" >> "$CFG"
else
  echo "Peringatan: editor_settings tidak ditemukan; atur SDK/JDK lewat Editor > Editor Settings > Export > Android."
fi

"$GODOT" --headless --path . --import
mkdir -p build/android
"$ANDROID_SDK_ROOT/platform-tools/adb" start-server >/dev/null 2>&1 || true
"$GODOT" --headless --path . --export-debug "Android" build/android/Embervale.apk
echo "Selesai: build/android/Embervale.apk"
