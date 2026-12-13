#!/usr/bin/env bash
# Pemeriksaan prasyarat ekspor Android. Godot 4.4 kadang mencetak daftar
# "configuration errors" kosong; skrip ini menampilkan penyebab sebenarnya.
GODOT="${GODOT:-godot}"
ok=1; bad(){ echo "GAGAL: $1"; ok=0; }; good(){ echo "OK   : $1"; }

VER="$("$GODOT" --version 2>/dev/null | sed -E 's/^([0-9]+\.[0-9]+(\.[0-9]+)?)\.([a-z0-9]+)\..*/\1.\3/')"
[ -n "$VER" ] || bad "Godot tidak dapat dijalankan (GODOT=$GODOT)"
echo "Versi Godot: $VER"

for base in "${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates" "$HOME/Library/Application Support/Godot/export_templates" "$APPDATA/Godot/export_templates"; do
  [ -d "$base/$VER" ] && TPL="$base/$VER" && break
done
if [ -n "${TPL:-}" ]; then
  for f in android_debug.apk android_release.apk android_source.zip version.txt; do
    [ -f "$TPL/$f" ] && good "template $f" || bad "template $f tidak ada di $TPL"
  done
else
  bad "folder export templates untuk $VER tidak ditemukan (Editor > Manage Export Templates, atau unduh Godot_v${VER%%.stable}-stable_export_templates.tpz dan ekstrak ke .../export_templates/$VER)"
fi

[ -n "${ANDROID_SDK_ROOT:-}" ] && [ -d "$ANDROID_SDK_ROOT" ] && good "ANDROID_SDK_ROOT=$ANDROID_SDK_ROOT" || bad "ANDROID_SDK_ROOT belum diset/valid"
for d in platform-tools build-tools/35.0.0 cmdline-tools/latest platforms/android-35; do
  [ -d "${ANDROID_SDK_ROOT:-/nonexistent}/$d" ] && good "SDK/$d" || bad "SDK/$d tidak ada"
done
[ -x "${ANDROID_SDK_ROOT:-/x}/cmdline-tools/latest/bin/apksigner" ] || ls "${ANDROID_SDK_ROOT:-/x}"/build-tools/*/apksigner >/dev/null 2>&1 && good "apksigner" || bad "apksigner tidak ada (sdkmanager 'build-tools;35.0.0')"
[ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/keytool" ] && good "JAVA_HOME=$JAVA_HOME" || bad "JAVA_HOME belum diset ke JDK 17"
"${JAVA_HOME:-/x}/bin/java" -version 2>&1 | grep -q 'version "17' && good "JDK 17" || bad "JDK harus versi 17"
KS="${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:-$HOME/.android/debug.keystore}"
[ -f "$KS" ] && good "debug keystore $KS" || bad "debug keystore tidak ada: $KS"
[ $ok = 1 ] && echo "Semua prasyarat terpenuhi." || { echo "Perbaiki item GAGAL di atas, lalu ulangi."; exit 1; }
