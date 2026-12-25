# Animation VERSUS — 2025 Demo Reconstruction Specification

## Primary source and scope
- Target: the 2025 Animation VERSUS demo, not the later 2026 Steam build.
- Original release video: https://github.com/alroe2435-cell/animation-versus/releases/download/Fun/Our.NEW.GAME.EXCLUSIVE.FIRST.LOOK.Animation.VERSUS.13kxMqp9PTg.webm
- Runtime: 1,204.248 seconds (20:04.248), 1920×1080, 60 fps, AV1 video + Opus audio, 367,643,468 bytes.
- Full-video audit: 1,204 frames sampled at 1 fps, 21 minute-by-minute contact sheets, timecoded CSV, scene-change candidates. Artifact: https://github.com/alroe2435-cell/animation-versus/actions/runs/51789953590

## Visual timeline observations
These are observations from the sampled 2025 footage; scene names are descriptive labels, not official stage names.
- 00:00–00:30: title/intro, store page and short gameplay cuts.
- 00:33–01:31: forest/river stage gameplay; KO and area transition cards such as File 4 and FIGHT.
- 01:36–01:47: title and two-player character-select screen. The visible roster is six characters: Red, Orange, Yellow, Green, Blue and Purple. The screen has two player slots, a horizontal character strip and a Back action.
- 01:49–05:13: nighttime city-street stage, with several character matchups and visible hit effects.
- 05:17–06:13: blue motion-line transition/gameplay segment.
- 06:17–11:00: grey multi-level desktop/window-like arena over a blue background; Red and Purple are visible in this sequence.
- 12:06–13:30: character-select screen again, followed by city-stage gameplay and KO transition.
- 13:33–15:00: File 2 / FIGHT transition and more city-stage combat.
- 16:00–19:00: forest/river gameplay with Blue and Green, further KO effects and transitions.
- 19:30–20:04: presenter/outro material.

## Game content versus broadcast overlays
- Exclude presenter webcam boxes, Muno logo overlay, subscription/YouTube graphics, mouse pointers and commentary overlays.
- Keep the game itself: pixel-art stage backgrounds, player characters, bottom HUD, player portraits, score, meter/danger indicators, attack effects, KO and file-transition cards.
- Never ship a complete broadcast frame as a game background.

## Confirmed 2025 roster roles from the official campaign
- Red: fastest close-range specialist.
- Orange: all-rounder; pencil tool creates varied props and rotating projectiles.
- Yellow: long-range zoner using a laptop and computer-world effects.
- Green: mid-range specialist with fishing rod, zip-line movement and pull/tipper behavior; guitar shockwave.
- Blue: evasive zoner/combo character with potion throws, mist and portal teleport.
- Purple: aerial specialist with an extra midair jump, glide and air combos.
The roster list in the game must remain these six characters. Other supplied cutouts are not automatically playable roster entries.

## Confirmed campaign-level gameplay requirements
The 2025 campaign description documents the intended design. These mechanics must be checked against the actual demo footage before assigning exact values:
- 10 normal attacks and 10 special attacks per character, accessed through simple directional/context controls.
- Free arena movement, high jumps, air dashes, automatic facing and cancel-based combos.
- Walled stages; no bottomless-pit ring-outs.
- KO by reducing HP to zero, or an early wall-break KO; KOs transition the fight to another stage area.
- Node Meter powers up special attacks.
- Horizontal blocking; Node Guard can be angled for overhead defense and combo escape.
- Damage in a short window can stun an opponent and temporarily deny Node Guard, dashes and double jumps.

## HUD and transitions observed
- Bottom-left and bottom-right player status panels, colored health/damage bars and character icons.
- Central match score.
- Danger state appears on player status panels.
- Visible transitions include File 1, File 2, File 3, File 4, FIGHT and large KO cards.
- The current prototype's top-of-screen generic health bars and invented blue/grey arena are not faithful to the primary 2025 presentation.

## Implementation status and completion gates
- Current source uses Godot 4.4.1 and a single GDScript-driven scene.
- The playable foundation has local/CPU fighting, basic jumping/attacks, touch controls and pause.
- The roster has been corrected to the six visible 2025 characters and now includes their documented combat archetypes.
- Still missing: reviewed high-frame-rate animation sequences, authentic stage art and stage transitions, bottom HUD, character-specific move systems, full normal/special move sets, Node Meter/Guard, wall-break/KO flow, original effects/audio and verified end-to-end playtests.
- Do not call the project complete until Web and Android are built from the same commit and real gameplay, menus, transitions and controls are verified.
