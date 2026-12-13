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
