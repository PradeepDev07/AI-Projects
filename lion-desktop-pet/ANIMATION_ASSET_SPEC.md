# LionPet animation asset production specification

All sprite sheets must be PNG with real RGBA transparency (alpha channel). Do not use a white, black, checkerboard, or colored background. Keep one frame per equally sized cell, with no labels, borders, gutters, grid lines, or shadows outside the sprite itself. Keep the lion's scale, proportions, palette, outline and facing direction consistent across every frame.

## 1. Core character sheet — already in use

- File: `Resources/spritesheet.png`
- Grid: **4 columns × 6 rows = 24 frames**
- Cell size: 128 × 128 px (512 × 768 px sheet)
- Facing: right
- Order (top to bottom):

| Row | Animation | Frames, left to right |
|---|---|---|
| 1 | Idle / blink | eyes open, blink begins, eyes closed, eyes reopen |
| 2 | Walk | contact, passing, opposite contact, opposite passing |
| 3 | Run / chase | four evenly spaced running-cycle poses |
| 4 | Jump | crouch, take-off, airborne, landing preparation |
| 5 | Sleep | relaxed lying pose, breathing, blink/yawn variation, settled sleep |
| 6 | Happy | happy start, smile, excited bounce, settle |

## 2. Physical interaction sheet — already in use

- File: `Resources/Animations/lionpet_interaction_atlas.png`
- Git-friendly source file: `Resources/Animations/lionpet_interaction_atlas.png.base64`
- Grid: **8 columns × 5 rows = 40 frames**
- Cell size: 40 × 40 px (320 × 200 px sheet)
- Facing: right; transparent RGBA
- Order (top to bottom):

| Row | Animation | Frames, left to right |
|---|---|---|
| 1 | Scruff carry | lifted by scruff, dangling, legs tuck, sway, blink, small wriggle, settle, held pose |
| 2 | Body grab / carry | hands approach body, lift, body supported, legs dangle, sway, blink, wriggle, held pose |
| 3 | Falling | startled fall start, tumble 1, tumble 2, rotate, paws out, rotate back, falling upright, near-ground pose |
| 4 | Dizzy / stunned | dazed start, wobble left, wobble right, blink, wobble, stars/dazed expression, recover, steady |
| 5 | Landing | contact, squash, rebound, paws settle, body rises, blink, recover, neutral |

## 3. Emotion sheet — program support added; artwork still needed

- Required filename: `lionpet_emotions_atlas.png`
- Save to: `Resources/Animations/lionpet_emotions_atlas.png`
- Optional Git-friendly source: `Resources/Animations/lionpet_emotions_atlas.png.base64`
- Grid: **8 columns × 4 rows = 32 frames**
- Cell size: 40 × 40 px (320 × 160 px sheet)
- Facing: right; transparent RGBA
- Order (top to bottom):

| Row | Emotion | Frames, left to right |
|---|---|---|
| 1 | Curious | neutral curious, glance left, glance right, ears perk, lean forward, blink, head tilt, settle |
| 2 | Excited | bright eyes, smile, open-mouth joy, bounce anticipation, bounce up, paws lift, happy blink, settle |
| 3 | Pouty | neutral pout, look away, lower head, ears droop, side-eye, blink, small sigh, return to pout |
| 4 | Startled | neutral, eyes widen, ears up, recoil, paws lift, hold surprise, blink, recover |

The app loads this atlas only when the file is present. Until then, emotion logic uses the existing base/interaction animations as fallbacks.

## 4. Actions that do not need separate artwork

- Cursor chase reuses the Run row (core sheet row 3).
- Calm mood reuses Idle (core sheet row 1).
- Happy mood reuses Happy (core sheet row 6).
- Sleepy mood reuses Sleep (core sheet row 5).
- Dizzy mood reuses interaction row 4.
- Walking and running around the desktop reuse core rows 2 and 3.
- Dragging the pet is handled by window movement and physics; the carry pose uses interaction rows 1 or 2.

## Export and naming rules

1. Export each sheet as a single PNG, not separate frame files.
2. Preserve alpha transparency; do not flatten onto a background.
3. Keep cells exactly equal-sized and the frame order unchanged.
4. Do not add text, numbering, margins, gutters or decorative effects.
5. Save using the exact filenames and folders above. If committing binary assets is undesirable, save a Base64 text companion with the same basename plus `.base64`; the build script can decode it.
