# Animation VERSUS — Reference Research Catalog

Purpose: keep evidence for the recreation separate from assumptions. The 2025 reveal build and later public Steam-era material are different snapshots; do not merge them into one imagined version.

## Reference identity and version separation

| ID | Snapshot | Source | Use |
|---|---|---|---|
| R-001 | March 2025 reveal build | https://youtu.be/13kxMqp9PTg | Primary target for the existing recreation. Preserve its menu, HUD, stages, proportions, and match flow as a distinct snapshot. |
| R-002 | March 2025 public demo coverage | https://www.fgcast.com/2025/03/animationversuslaunches/ | Independent gameplay coverage and additional demo footage. Recorded March 25, 2025; published March 26, 2025. |
| R-003 | July 2025 Open Sauce developer build | https://www.youtube.com/watch?v=VxV36lfMB_8 | Later development snapshot; useful for controls, movement, combat and developer-build changes. |
| R-004 | April 2025 roster reveal | https://www.youtube.com/watch?v=8sQG_zRjntc | Character roster and identity reference; not proof that every character appeared in R-001. |
| R-005 | June 2026 official Steam gameplay trailer | https://store.steampowered.com/app/4624180/Animation_VERSUS/ | Later public Steam snapshot. SteamDB records the official trailer and public CDN media. |
| R-006 | June 2026 official teaser | https://store.steampowered.com/app/4624180/Animation_VERSUS/ | Later promotional visual reference; keep separate from R-001. |
| R-007 | June 2026 The Dark Lord showcase | https://www.youtube.com/watch?v=at9QPDOKMjk | Later character/moveset reference. |
| R-008 | February 2026 lead developer interview | https://www.youtube.com/watch?v=8ubj6D7HOPk | Developer statements about character creation and development process. |
| R-009 | Official Steam product description | https://store.steampowered.com/app/4624180/Animation_VERSUS/ | Confirms advertised game modes and high-level feature targets; does not prove they existed in the 2025 reveal build. |
| R-010 | Kickstarter campaign and updates | https://www.kickstarter.com/projects/animationversus/animation-versus | Official project updates and development timeline. |
| R-011 | Lead developer portfolio | https://bymuno.com/ | Public art, pixel-art, animation and UI portfolio; process reference, not a source of game assets. |

## Related public work by the lead developer

Muno's Rivals of Aether Yellow workshop item:
- https://steamcommunity.com/sharedfiles/filedetails/?id=3080756517
- Public page describes Yellow from Animator vs. Animation and a moveset based on Animation vs. Minecraft.
- The page reports an 11.652 MB workshop item and credits Muno.
- This is a predecessor/related mod, not the Animation VERSUS game itself. Do not substitute its assets or mechanics for R-001 without direct visual confirmation and appropriate permissions.

Public Chosen One Rivals workshop reference:
- https://steamcommunity.com/sharedfiles/filedetails/?id=3415083175
- Describes a fire stance, hover movement, thundercloud stage control and lightning attacks.
- Created by RuberCuber, not the Animation VERSUS developer. Treat as a community reference only, never as official game content.

## Existing repository-owned reference extraction

- Original 2025 video source: https://github.com/alroe2435-cell/animation-versus/releases/download/Fun/Our.NEW.GAME.EXCLUSIVE.FIRST.LOOK.Animation.VERSUS.13kxMqp9PTg.webm
- Existing extraction workflow: `.github/workflows/extract-reference-media.yml`
- Official Steam extraction workflow: `.github/workflows/extract-official-steam-reference.yml`
- Artifacts are temporary research outputs. Keep source URLs, extraction settings, metadata and SHA-256 records with each analysis.
- Do not commit extracted copyrighted video/audio or claim they are redistributable game assets.

## Evidence rules

1. Every visual/mechanical claim must identify a source ID and timestamp/frame.
2. Record which build/version a detail belongs to.
3. Mark evidence as confirmed, probable, or unknown.
4. Do not infer unseen menu pages, full animation cycles, hitboxes, frame data, or soundtrack ownership from a single screenshot.
5. Raw frames remain alongside any segmentation/cutout; automated background removal is provisional.
6. Music in creator videos may include commentary, edits, licensed library tracks or promotional music. Do not label it in-game music until verified.
7. Public screenshots and footage are references, not permission to redistribute original game assets.

## Current unresolved questions

- Whether the March 2025 demo/build is publicly downloadable anywhere.
- Whether the original pre-production game mod that led to the official project was the same build shown in R-001.
- Full list of stages and menus in the March 2025 build.
- Which soundtrack cues and sound effects are actually in-game.
- Exact character animation frame data, hitboxes, physics and match rules for R-001.

## Reconstruction status (2026-12-24)

- Engine: Godot 4.4.1; current scene is a single `Node2D` with UI/gameplay created in `scripts/main.gd`.
- Current playable scope is a basic local/CPU fighting prototype with 11 static WebP character images, a placeholder arena, health bars, a timer, touch buttons and keyboard input.
- This is not yet a faithful recreation of the 2025 demo: no verified source-derived animation sprite sheets, stage art, full menu/settings flow, original VFX/audio, or complete combat/mode implementation have been integrated.
- Latest known Browser Pages deployment succeeded on commit `79efea3a6be3d2b3729b2d50ba454344dab1e33e`.
- Android APK export, GDScript validation, ABI checks and APK signing succeeded on the same commit, but the emulator smoke test failed before connecting to `emulator-5554` (`device not found` / emulator boot timeout). This is an emulator infrastructure failure, not proof of an app crash. APK artifact was uploaded by that run.
- A follow-up Android workflow change on `main` enables software rendering and explicit low-resource emulator options to address emulator startup. Its result must be checked before treating Android testing as green.

## Required implementation milestones

1. Replace placeholder arena geometry with source-matched stage artwork built from reviewed, version-tagged reference frames; remove any streamer/webcam overlays.
2. Build actual per-character animation frame sets from verified source material. Never ship automated segmentation candidates without manual review.
3. Implement animation state machines (idle, run, jump, fall, attack, hit, KO, victory) and per-character move data.
4. Reconstruct the target build's menu, fighter selection, match HUD, round/result flow and settings from timestamped evidence.
5. Add verified sound effects/music only when their in-game provenance and usage rights are established.
6. Add repeatable gameplay tests for movement, collision, attack cooldown, hit registration, KO, pause/resume, rematch, touch input and different aspect ratios.
7. Publish Web and Android from the same `main` commit; verify a browser session and a real emulator/device session before calling a release playable.
