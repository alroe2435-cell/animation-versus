# Animation VERSUS — Reference Research Catalog

Purpose: preserve evidence for the 2025 demo separately from later builds and keep every reconstructed feature traceable to a timecoded source.

## Reference identity
- Primary target (R-001): 2025 reveal/demo, https://youtu.be/13kxMqp9PTg
- Original release media: https://github.com/alroe2435-cell/animation-versus/releases/download/Fun/Our.NEW.GAME.EXCLUSIVE.FIRST.LOOK.Animation.VERSUS.13kxMqp9PTg.webm
- Independent 2025 coverage (R-002): https://www.fgcast.com/2025/03/animationversuslaunches/
- July 2025 developer build (R-003): https://www.youtube.com/watch?v=VxV36lfMB_8
- April 2025 roster reference (R-004): https://www.youtube.com/watch?v=8sQG_zRjntc
- Later 2026 Steam snapshot (R-005): https://store.steampowered.com/app/4624180/Animation_VERSUS/
- Later 2026 character showcase (R-006): https://www.youtube.com/watch?v=at9QPDOKMjk
- Developer interview (R-007): https://www.youtube.com/watch?v=8ubj6D7HOPk
- Kickstarter (R-008): https://www.kickstarter.com/projects/animationversus/animation-versus
- Lead developer portfolio (R-009): https://bymuno.com/

The 2025 demo is the target. Do not import 2026 Steam features into the 2025 reconstruction unless the user explicitly changes the target. Community mods and workshop characters are not official Animation VERSUS source assets.

## Evidence rules
1. Record source ID, timestamp, screenshot/frame filename and build snapshot for every confirmed visual or mechanic.
2. Mark each observation confirmed, probable or unknown.
3. A screenshot cannot establish a complete animation cycle, frame data, hitboxes or unseen UI.
4. Do not ship automatically segmented character cutouts without manual review against their source frames.
5. Keep original footage, webcam/commentary overlays and licensed music separate from game assets.
6. Never call extracted footage redistributable game assets; preserve provenance and hashes.

## Existing extraction pipeline
- The reference analysis workflow downloads the full 20:04 video, hashes it, samples up to 1300 frames at 1 fps and creates minute-by-minute contact sheets plus a timecoded CSV.
- The reference media workflow extracts selected full-resolution frame/audio ranges.
- The character extraction workflow produces provisional character candidates and review sheets only.
- The Steam extraction workflow is a separate later-build source and must not be mixed with R-001.

## Current implementation status (2026-12-25)
- Godot 4.4.1, one Node2D scene and GDScript-created UI/gameplay.
- 11 supplied character WebP illustrations are static images, not original animation atlases.
- Current playable foundation includes local/CPU fighting, a placeholder multi-level arena, basic health/timer HUD, keyboard/touch controls and rudimentary attacks.
- Still missing verified source-derived character animation cycles, authentic 2025 stage art, complete menu/settings, original effects/audio, exact move data and full match rules. This is not yet a faithful full recreation.
- Web deployment succeeded at commit 64cfc7ebed712d9723f4cb0aa133efa046c17311.
- Android GDScript validation, APK export, ABI packaging and APK signature verification succeeded at that commit. Emulator smoke test failed before running its script: API 35 emulator stayed offline and its ADB transport disconnected. This is an emulator boot/infrastructure failure, not evidence of a game crash. The APK artifact was uploaded.

## Completion gates
1. Review the entire 2025 video timeline, including all minute sheets, not just the opening minutes.
2. Manually approve source-derived character animation frames and separate HUD/stage layers from overlays.
3. Reconstruct character state machines and moves from confirmed reference sequences.
4. Rebuild the 2025 stage, roster/menu, HUD, round/results and settings using measured frame references.
5. Verify attack timing, hitboxes, movement, collisions, KO, round flow, rematch, pause/resume and touch controls.
6. Add only verified in-game sound and effects with clear provenance.
7. Publish Web and Android from the same main commit and verify browser plus emulator/device gameplay before calling the project complete.
