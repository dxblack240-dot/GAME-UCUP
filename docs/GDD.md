# Embervale — Game Design Document (GDD)

## 1. Overview
- **Title:** Embervale
- **Genre:** 2D Pixel Art Platformer Adventure
- **Platform:** Android (Landscape, Multi-touch)
- **Engine:** Godot 4.4+ (Mobile Renderer, GDScript 2.0)
- **Native Resolution:** 480x270 (16:9 integer pixel-art base, `viewport` stretch with `expand` aspect)
- **Target Performance:** 60 FPS (with 30 FPS fallback toggle in Settings)

## 2. World & Level Progression
1. **World 1 — Green Forest**
   - `1-1 Green Forest`: Introduces platforming, wooden one-way platforms, coins, checkpoints, and Ground Patrol Slimes.
   - `1-2 Deep Woods`: Vertical platforming, elevated routes, Slimes, and Flying Bats.
2. **World 2 — Dark Cave**
   - `2-1 Crystal Cavern`: Underground cavern with glowing crystals, moving platforms, spike hazards, Bats, and Ranged Crystal Archers.
   - `2-2 Abyssal Depths`: Multi-platform chasm crossings, spike traps, Heavy Stone Golems, Bats, and Archers.
3. **World 3 — Lava Castle**
   - `3-1 Lava Keep`: Fortress over lava, moving platforms, timed Fire Traps, Heavy Golems, Archers, and Bats.
   - `3-2 Obsidian Throne (Boss Arena)`: Enclosed arena featuring the **Lava Lord** boss with 2 phases and 3 attack patterns (Fireball Volley, Dash Charge, Leap Slam Shockwave). Defeating the boss triggers the Quest Complete ending.

## 3. Player Mechanics (`CharacterBody2D`)
- **Movement:** Responsive ground acceleration (`1350 px/s^2`), air control (`900 px/s^2`), max speed `135 px/s`.
- **Jump Feel:** Tuned via `jump_tuner.py` at 60 Hz (`-320 px/s` launch, `914.29 px/s^2` rise gravity, `1645.71 px/s^2` fall gravity, variable jump release cut, 6-tick coyote time, 7-tick jump buffer, apex hang).
- **Double Jump:** 1 air jump (`-290 px/s`) resetting on floor contact.
- **Combat:** Directional sword slash (`AttackHitbox` `Area2D`), knockback + 1.0s invulnerability frames on hurt.
- **Animations (10 states):** `idle`, `walk`, `run`, `jump`, `double_jump`, `fall`, `land`, `attack`, `hurt`, `death`.

## 4. Enemy Roster (6-State AI + Screen Culling)
All enemies inherit `EnemyBase` (`IDLE`, `PATROL`, `CHASE`, `ATTACK`, `HURT`, `DEATH`) with `VisibleOnScreenNotifier2D` culling:
- **Ground Patrol (`ground_patrol_enemy.tscn`):** Patrols with wall/ledge raycast turnaround, chases and lunges.
- **Flying (`flying_enemy.tscn`):** Sine-wave hover patrol, swoops toward player.
- **Ranged (`ranged_enemy.tscn`):** Fires `enemy_projectile.tscn` on cooldown when player is in range.
- **Heavy (`heavy_enemy.tscn`):** 4 HP, 2.5x knockback resistance, heavy charge.
- **Boss (`lava_boss.tscn`):** 20 HP, Phase 2 speed-up below 50% HP, Volley / Dash / Leap Slam patterns.

## 5. Controls, UI, Audio & Save System
- **Android Touch Controls:** Multi-touch `TouchScreenButton`s (`passby_press` on Left/Right, Jump, Attack, Pause) anchored to screen corners.
- **UI:** Main Menu, Level Select, Settings, In-Game HUD (5 Hearts, Coins, Lives, Level Name, Boss HP Bar), Pause Menu, Game Over, Victory.
- **Audio:** `Master`, `Music`, and `SFX` buses with looping WAV BGM per world and polyphonic SFX.
- **Save System:** Crash-safe atomic JSON write (`user://embervale_save.json.tmp` -> `.bak` -> `embervale_save.json`) storing unlocked levels, last level, total coins, high score, audio volumes, and FPS cap.
