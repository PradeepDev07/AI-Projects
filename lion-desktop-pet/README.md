# LionPet 🦁

A native macOS desktop pet built with Swift and AppKit for Apple Silicon.

## Current foundation

- Transparent, always-on-top character window
- 24-frame sprite animation (4 columns × 6 rows)
- Separate character state machine, animation library, sprite animator and sprite-sheet loader
- Idle/blink, walk, run, jump, sleep and happy states
- Optional cursor chasing
- Click reactions and draggable positioning
- Cursor-proximity awareness with a testable emotion engine (curious, happy, excited, pouty, sleepy, startled and dizzy)
- Internal mood, affection, boredom and energy tracking; current mood is exposed in the menu bar menu
- Menu-bar controls for chase, sleep, jump, reset and quit

## Architecture

```
Sources/
├── main.swift
├── Character/
│   └── CharacterState.swift
└── Animation/
    ├── AnimationClip.swift
    ├── SpriteAnimator.swift
    └── SpriteSheetLoader.swift
```

Character state, emotion tracking, animation timing and sprite-sheet loading are independent components. Interaction physics and the internal emotion model are implemented independently of artwork. The current build uses fallback sprites for any emotion that does not yet have a dedicated animation atlas.

## Requirements

- macOS 13 or later
- Xcode Command Line Tools (`xcode-select --install`)
- Python 3 and Pillow (`python3 -m pip install Pillow`)

## Prepare the sprite sheet

Copy the uploaded source image into this directory and name it:

`Pixel Lion Cub Animation Sprite Sheet.png`

Then run:

```bash
python3 -m pip install Pillow
python3 prepare_sprites.py
```

The repository includes a compact prepared version of the original sprite sheet as `Resources/spritesheet.png.base64`. The build script decodes it automatically. To regenerate it from the original source, run `python3 prepare_sprites.py`.

## Build and launch

```bash
chmod +x build_app.sh
./build_app.sh
```

This creates and opens `build/LionPet.app`. Use `./build_app.sh --no-open` in CI.

## Controls

- Click the lion to trigger its happy animation.
- Drag to reposition it.
- Use the 🦁 menu-bar item to toggle Chase Cursor, Sleep, Jump, Reset Position or Quit.

## New artwork (currently removed / pending regeneration)

All previous committed sprite-sheet artwork has been removed from this branch. The application can launch without art and shows a temporary native lion symbol until new transparent PNG sheets are supplied.

Generate and install the three new sprite sheets exactly as described in [ANIMATION_ASSET_SPEC.md](ANIMATION_ASSET_SPEC.md):

- `Resources/spritesheet.png` — 4 columns × 6 rows, 128 px cells (512 × 768)
- `Resources/Animations/lionpet_interaction_atlas.png` — 8 columns × 5 rows, 128 px cells (1024 × 640)
- `Resources/Animations/lionpet_emotions_atlas.png` — 8 columns × 4 rows, 128 px cells (1024 × 512)

Use RGBA PNGs with real transparency. Keep exact filenames, dimensions, frame order and folders. The macOS build does not require any of these files while artwork is being generated.

## Build status

GitHub Actions compiles the modular Swift sources on a macOS runner and packages a downloadable application artifact. The workflow decodes the committed base sprite sheet and interaction atlas, then compiles and packages the app.

## Remaining program work

- Multi-display edge cases and movement bounds
- Configurable behavior (chase, proximity radius, idle frequency and reduced motion)
- Persist user preferences
- Final end-to-end QA with the completed transparent sprite sheets
