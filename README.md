# Animation VERSUS — Godot Edition

The active game project is **Godot 4.4.1 with GDScript**. The previous browser prototype remains in `index.html` as a historical reference and is no longer used for the published game.

## Export targets
- Android APK with both `armeabi-v7a` (ARM 32-bit) and `arm64-v8a` (ARM 64-bit).
- Godot Web export deployed to GitHub Pages.
- The Android workflow inspects the APK and fails unless both ABI libraries are present.

## Build
Open the repository in Godot 4.4.1 and import `project.godot`. Android export requires the matching Godot export templates and Android SDK/JDK. GitHub Actions installs the required tools automatically.

## Current migration status
This commit establishes the native Godot project, imports the supplied character illustrations into a playable 2D foundation, and adds automated Android/Web exports. This is not yet a verified one-to-one recreation of the reference. The available character files are single illustrations, not complete frame-by-frame sprite atlases. Exact animation cycles, moves, hitboxes, stages, Story mode, online multiplayer, and original UI still require reference analysis and implementation.

## Controls
- Player 1: A/D move, W jump, F attack.
- Player 2: Left/Right move, Up jump, Enter attack.
- Touch controls appear during a match.
