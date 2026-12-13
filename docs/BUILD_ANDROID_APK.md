# Panduan Build & Instalasi Android APK — Embervale

> **Catatan Lingkungan:** Proyek ini telah selesai dibangun dan divalidasi secara struktural untuk **Godot 4.4+** (`config/features=PackedStringArray("4.4", "Mobile")`). Karena binary Godot Editor dan Android SDK tidak tersedia di sandbox VM ini, proses kompilasi akhir menjadi file `.apk` dilakukan di komputer Anda menggunakan Godot 4.x.

## Prasyarat
1. **Godot Engine 4.4+** (Standard, bukan .NET) — unduh dari https://godotengine.org/download
2. **Godot Export Templates** sesuai versi Godot yang terpasang (*Editor > Manage Export Templates > Download and Install*).
3. **Android SDK & OpenJDK 17** (atau Android Studio) untuk membangun APK.
   - Di Godot: *Editor > Editor Settings > Export > Android*:
     - Isi **Android SDK Path**
     - Isi **Java SDK Path**
     - Isi **Debug Keystore** (atau biarkan Godot membuat debug keystore otomatis).

## Langkah Export APK (GUI)
1. Ekstrak arsip proyek `Embervale_Godot4_Project.zip`.
2. Buka **Godot 4.x**, klik **Import**, lalu pilih `project.godot`.
3. Tunggu proses import aset selesai (semua sprite `.png` dan audio `.wav` akan terimport otomatis dengan filter Nearest-Neighbor).
4. Buka menu **Project > Export...**.
5. Preset **Android** sudah tersedia dari `export_presets.cfg` (Landscape, `arm64-v8a` + `armeabi-v7a`, package `com.embervale.platformer`).
6. Klik **Export Project...**, simpan sebagai `Embervale.apk`.

## Langkah Export APK (CLI / Headless)
```bash
godot --headless --path . --import
mkdir -p build/android
godot --headless --path . --export-debug "Android" build/android/Embervale.apk
```
*(Gunakan `--export-release` jika Anda sudah menyiapkan release keystore di `export_presets.cfg`.)*

## Instalasi ke Perangkat Android
```bash
adb install -r build/android/Embervale.apk
```
Atau salin file `Embervale.apk` ke HP Android dan instal melalui File Manager (aktifkan *Install unknown apps*).

## Troubleshooting: `Cannot export project with preset "Android" due to configuration errors`
Error ini muncul jika lingkungan build belum lengkap (bukan karena isi proyek). Periksa:
1. **Export templates** versi sama dengan Godot (mis. 4.4.1) terpasang.
2. **Android SDK Path** & **Java SDK Path** (JDK 17) terisi di Editor Settings > Export > Android.
3. SDK memiliki `platform-tools`, `build-tools;35.0.0`, `cmdline-tools;latest`, `platforms;android-35`, dan CMake/NDK tidak wajib untuk build non-gradle.
4. **Debug keystore** valid (`package/signed=true` membutuhkannya).

Cara otomatis: `ANDROID_SDK_ROOT=... JAVA_HOME=... GODOT=/path/godot ./tools/build_android.sh`
Jika Godot mencetak daftar error kosong, jalankan `./tools/diagnose_android.sh` untuk melihat prasyarat mana yang kurang (paling sering: export templates belum terpasang di `~/.local/share/godot/export_templates/<versi>/`).
