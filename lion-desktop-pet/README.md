# LionPet 🦁

A native macOS desktop pet built with Swift and AppKit for Apple Silicon.

## Current foundation

- Transparent, always-on-top character window
- 24-frame sprite animation (4 columns × 6 rows)
- Separate character state machine, animation library, sprite animator and sprite-sheet loader
- Idle/blink, walk, run, jump, sleep and happy states
- Optional cursor chasing
- Click reactions and draggable positioning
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

Character state, animation timing and sprite-sheet loading are independent components. New grab, carry, fall, landing and emotion states will be introduced alongside their matching animation assets in later phases.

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

The preparation script removes only edge-connected near-white background pixels, divides the image into 4 × 6 frames, scales each frame consistently, and writes `Resources/spritesheet.png`.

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

## Interaction animation atlas

The generated interaction atlas is an 8-column × 5-row PNG (48 × 48 pixels per frame), stored at:

`Resources/Animations/lionpet_interaction_atlas.png`

Rows, in order:
1. Scruff carry
2. Body grab
3. Falling
4. Dizzy / stunned
5. Landing

The application loads this atlas when present. Until the PNG is added, the original pet remains usable and interaction states use the idle-frame fallback. The build script automatically bundles the atlas when the file exists.

Download the prepared atlas from the conversation attachment and place it at the path above before building.

## Build status

GitHub Actions compiles the modular Swift sources on a macOS runner and packages a downloadable application artifact. The workflow needs `Resources/spritesheet.png` or the original sprite sheet in the project folder.

## Planned next phases

1. Scruff/body grab and carry interactions
2. Gravity, falling, dizzy and landing animation states
3. Emotion engine and idle-time pouting
4. Desktop awareness and character progression
