# LionPet 🦁

A lightweight native macOS desktop pet built with Swift and AppKit for Apple Silicon.

## Features
- Transparent, always-on-top pet window
- 24-frame sprite animation (4 columns × 6 rows)
- Idle/blink, walk, run, jump, sleep and happy states
- Optional cursor chasing
- Drag to reposition; click for a happy reaction
- Menu-bar controls for chase, sleep, jump, reset and quit

## Requirements
- macOS 13 or later
- Xcode Command Line Tools (xcode-select --install)
- Python 3 and Pillow (python3 -m pip install Pillow)

## Prepare the sprite sheet
Copy the uploaded image into this directory and name it:
Pixel Lion Cub Animation Sprite Sheet.png

Run:
    python3 -m pip install Pillow
    python3 prepare_sprites.py

The script removes only edge-connected near-white background pixels, divides the image into 4 × 6 frames, scales each frame consistently, and writes Resources/spritesheet.png.

## Build and launch
    chmod +x build_app.sh
    ./build_app.sh

This creates and opens build/LionPet.app.

## Controls
- Click the lion to trigger its happy animation.
- Drag to reposition it.
- Use the 🦁 menu-bar item to toggle Chase Cursor, Sleep, Jump, Reset Position or Quit.

## Notes
The source artwork is not included in this repository. Add your copy of the uploaded sprite sheet using the exact filename above, then run the preparation script. The generated transparent sprite sheet is ignored by Git.
