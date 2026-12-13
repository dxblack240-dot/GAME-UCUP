# QA & Testing Report — Embervale

## 1. Automated Static & Structural Verification (Executed)
- **Tool:** `check_godot_project.py --strict` (dari `godot-nodes-scenes`)
- **Result:** **PASS — 0 errors, 0 warnings in 57 files checked**
- **Verified Items:**
  - Seluruh path `res://` pada `.tscn`, `.tres`, `.gd`, dan `project.godot` valid (termasuk `main_scene` dan 3 autoload: `SaveManager`, `AudioManager`, `GameManager`).
  - Seluruh `ExtResource`, `SubResource`, `load_steps`, dan node parent path di `player.tscn`, 5 enemy scenes, `lava_boss.tscn`, 6 object scenes, 8 UI scenes, dan 6 level scenes tervalidasi tanpa error.

## 2. Platformer Physics Verification (Executed)
- **Tool:** `jump_tuner.py --height 3.5 --apex-time 0.35 --tile 16 --tick 60 --run-speed 8`
- **Verified Constants:**
  - `JUMP_VELOCITY = -320.0`, `RISE_GRAVITY = 914.29`, `FALL_GRAVITY = 1645.71`
  - Coyote time: `6 ticks` (0.10 s pada 60 Hz)
  - Jump buffer: `7 ticks` (0.12 s pada 60 Hz)
  - Gap reach pada kecepatan penuh: ~4.8 tiles (seluruh jurang wajib di level dirancang <= 3 tiles atau memakai MovingPlatform).

## 3. Runtime & Device Verification Checklist (Jalankan di Godot / Android)
Setelah membuka proyek di Godot 4.x, jalankan headless test berikut terlebih dahulu:
```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/run_headless_checks.gd
```
Lalu uji langsung di perangkat Android:
- [ ] **Touch Controls:** Multi-touch Left/Right + Jump + Attack + Pause berfungsi tanpa menutupi karakter.
- [ ] **World 1–3 & Boss:** Seluruh 6 level dapat diselesaikan hingga `QUEST COMPLETE!` setelah mengalahkan Lava Lord.
- [ ] **Save System:** Progres level, total koin, high score, dan pengaturan volume/FPS bertahan setelah aplikasi ditutup paksa.
- [ ] **Performance:** Stabil 60 FPS (atau 30 FPS saat toggle di Settings diaktifkan) pada perangkat Android target.
