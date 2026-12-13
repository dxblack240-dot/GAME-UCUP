# GAME-UCUP Build Fix (Build Report 23)

## Diagnosis
Report 23 berakhir dalam 8 detik. `build.log` hanya berisi langkah "Detect Godot project";
tidak ada `android-sdk-install.log` maupun `godot-install.log`, dan `godot` serta `sdkmanager`
"command not found". Artinya job gagal SEBELUM Godot dipasang, yaitu di tahap setup
Java / Android SDK, bukan di kode game.

Selain itu, `BUILD_FIX_NOTES.md` versi sebelumnya menyebut perbaikan (resolusi sdkmanager,
retry download, layout template) yang ternyata TIDAK ada di `.github/workflows/build.yml`
di repo. Penyebab paling mungkin: `extract.yml` membuang folder `.github/workflows` dari ZIP
bila secret `EXTRACT_PAT` tidak ada, jadi workflow baru tidak pernah ter-commit.
=> File di `.github/workflows/` HARUS di-commit langsung (git push / upload lewat web GitHub),
   bukan lewat ZIP + extract.yml.

## Perubahan
- build.yml ditulis ulang:
  - Tidak lagi bergantung pada `android-actions/setup-android` / SDK bawaan runner. SDK dibuat
    sendiri di `~/android-sdk` (cmdline-tools + platform-tools + platforms;android-35 +
    build-tools 35.0.0, plus 35.0.1 dan 34.0.0 sebagai cadangan), lisensi diterima otomatis.
  - NDK dan CMake dihapus (tidak dibutuhkan untuk export non-Gradle; sebelumnya memperbesar
    risiko gagal).
  - Godot 4.4.1 + export templates: retry, 3 mirror, uji integritas zip, layout template
    dideteksi otomatis lewat `version.txt`, keempat file template Android diverifikasi.
  - Import dan scene check: exit code ditangkap, `SCRIPT ERROR` / `Parse Error` membuat build
    gagal dengan pesan jelas.
  - Export: gagal jelas bila APK tidak terbentuk, APK diuji dengan `unzip -t`.
  - Laporan: tabel hasil per langkah + 40 baris terakhir tiap log tahap, sehingga kegagalan
    berikutnya langsung terlihat penyebabnya.
- tools/diagnose_android.sh: versi build-tools/platform bisa dikonfigurasi, pengecekan apksigner dirapikan.
- extract.yml: `BUILD_WORKFLOW` diarahkan ke `build.yml` (sebelumnya `build-apk.yml` yang tidak ada).
- release.yml: SDK diselaraskan ke android-35 / build-tools 35.
- player.tscn: `load_steps` dikoreksi (16 -> 17).
- .gitignore ditambahkan.

## Build Report 25: dua perbaikan
1. **Report 1,29 GB**: `build.yml` mengunduh Godot + export templates ke `$REPORT_DIR/godot`, folder yang
   di-upload utuh sebagai artifact report. Sekarang diunduh ke `$RUNNER_TEMP/godot-download`, dan salinan
   APK tidak lagi digandakan ke report (APK sudah di-upload sebagai `Embervale-Android-APK`).
2. **Tanah tidak muncul, pemain jatuh terus sampai Game Over**: `level_controller.gd` tidak lagi memakai
   API TileSet/TileData runtime. Visual tile digambar lewat `_draw()`, collision dibuat dari
   `StaticBody2D` + `RectangleShape2D` (layer 2 "walls"; platform `-` one-way setinggi 6 px).
   Jika tileset_texture kosong, sekarang ada `push_error` yang terlihat di logcat.
