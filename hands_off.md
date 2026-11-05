# Hands-Off Documentation: FullGame for AI Course (Godot Engine 4.7+)

## Overview
This document provides a comprehensive summary of the project architecture, features implemented, controls, and scripts for handover and reference.

---

## Project Structure
- **Root Scenes:**
  - `main_menu.tscn`: Main Menu UI (Background, Shivering Logo, Snow Particles, Play, Settings, and Quit buttons).
  - `settings.tscn`: Settings Menu (Music & SFX Toggle Checkboxes, Back Button).
  - `level_1.tscn`, `level_2.tscn`, `level_3.tscn`: Game Levels with TileMaps, Obstacles, Finish Areas, and Collectible Stars.
- **Assets:**
  - `Asset/UI/`: UI backgrounds, buttons (`Tombol Play Es Kristal.png`, `Tombol Pengaturan Es Kristal.png`, `Tombol Keluar Es Kristal.png`), logos, and icons (`Ikon Centang Es Bersalju.png`).
  - `Asset/Character/`: Spritesheets for Character (`SS_Pinguin_grid_wide_fade.png`, `Pinguin_Mati.png`) and Stars (`Bintang_Pickup.png`).
  - `Asset/Background/`: Tilemap background textures (`Lembar Peta Labirin Biru-Icy.png`).
- **Scripts (`Script/`):**
  - `player_controller.gd`: Handles 4-way movement, smooth rotation towards input, animated sprite states (walk, fall, death), death handling with particle burst, and level transitions.
  - `main_menu.gd`: Main menu logic, shiver animation, button hover/press effects, and navigation.
  - `settings.gd`: Audio settings toggles (Music/SFX boolean state and visual updates).
  - `saw_blade.gd`: Saw blade vertical/horizontal oscillation and player hit detection.
  - `star.gd`: Collectible star idle animation, pickup animation, particle burst, and auto-cleanup.

---

## Key Features Implemented
1. **Main Menu & UI:**
   - Animated shivering logo effect.
   - Gentle snow falling particle effect (`CPUParticles2D`) layered behind UI components.
   - Interactive Play, Settings, and Quit buttons with hover and press feedback.
   - Settings menu with functional Music and SFX toggle checkboxes using snowflake checkmark icons.
2. **Character & Animations (`AnimatedSprite2D`):**
   - 4-way movement (WASD / Arrow Keys) with smooth rotation towards movement direction.
   - Walking animation from spritesheet grid.
   - Death animation (`death`) playing once with rotation reset to `0` (upright) upon hitting traps.
   - One-hit protection (`is_dead` flag and collision disabling) preventing multi-trigger death bugs.
3. **Levels & Hazards:**
   - **Saw Blades:** Oscillating obstacles (vertical in Level 1 & 2, horizontal in Level 3) that deal damage and trigger the death sequence.
   - **Finish Areas:** Area2D nodes that trigger level transitions upon player overlap (Level 1 -> Level 2 -> Level 3).
   - **Collectible Stars:** 3 animated collectible stars per level featuring pickup animations and gold particle bursts.
4. **Death & Respawn:**
   - Character disappears/disables collider, plays upright death animation, spawns a 360-degree particle explosion (velocity 180, gravity 0), and reloads the current level.
