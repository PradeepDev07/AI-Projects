# LionPet 🦁

A native macOS desktop companion built with Swift and AppKit. LionPet is designed to live above normal windows, react to mouse interactions, move around the desktop, and express a changing personality.

> **Artwork status:** Previous sprite-sheet assets have been removed from this branch so new artwork can be generated cleanly. The app is being prepared to build without artwork; a temporary native lion symbol is shown until the new PNG sheets are added.

## Current implementation

### Desktop pet foundation
- Borderless, transparent, floating macOS character window
- Menu-bar controls for cursor chasing, sleep, jump, reset position and quit
- Click reaction and mouse dragging
- Separate character state machine and animation timing components
- Optional sprite-sheet loading with a fallback when an atlas is unavailable
- Basic movement, jumping, falling, landing and dizzy-state handling

### Personality and emotions
- Emotion states: calm, curious, happy, excited, pouty, sleepy, startled and dizzy
- Affection, boredom and energy values
- Cursor-proximity reactions
- Petting/click reactions and grab reactions
- Boredom-driven pouting and low-energy sleepy mood
- Current mood exposed through the menu-bar item tooltip/menu

The emotion model is separate from the artwork. The code can track a mood even while its dedicated animation frames are not yet available. Emotion persistence across app restarts and user-configurable personality settings are not implemented yet.

## Animation artwork — regenerate from scratch

All previous sprite-sheet files and Base64 artwork copies have been removed from this feature branch. Do not restore the old sheets. Generate three new transparent PNG sprite sheets using the exact prompts, grids, frame orders and folder names in [ANIMATION_ASSET_SPEC.md](ANIMATION_ASSET_SPEC.md).

| Asset | Grid | Cell size | Full image size | Required filename |
|---|---:|---:|---:|---|
| Main character | 4 columns × 6 rows | 128 × 128 px | 512 × 768 px | `spritesheet.png` |
| Carry / fall / landing | 8 columns × 5 rows | 128 × 128 px | 1024 × 640 px | `lionpet_interaction_atlas.png` |
| Emotions | 8 columns × 4 rows | 128 × 128 px | 1024 × 512 px | `lionpet_emotions_atlas.png` |

### Exact asset locations

```text
lion-desktop-pet/
└── Resources/
    ├── spritesheet.png
    └── Animations/
        ├── lionpet_interaction_atlas.png
        └── lionpet_emotions_atlas.png
```

All files must be PNG images with genuine RGBA transparency. Preserve the exact dimensions, grid, row order and filenames. Do not add labels, grid lines, gutters, borders or a background. The complete generation instructions and frame-by-frame order are in [ANIMATION_ASSET_SPEC.md](ANIMATION_ASSET_SPEC.md).

## Requirements

- macOS 13 or later
- Xcode Command Line Tools: `xcode-select --install`
- Swift compiler provided by the Command Line Tools

No Python or Pillow dependency is required to build the macOS app.

## Build and launch

From the project directory:

```bash
chmod +x build_app.sh
./build_app.sh
```

This creates `build/LionPet.app` and opens it.

For a build without launching the app:

```bash
./build_app.sh --no-open
```

The source code is designed to tolerate missing animation sheets while artwork is being prepared. Once the new images are installed in the exact paths above, the build script bundles them into the app.

## Controls

- **Click** the lion to trigger a happy/petting reaction.
- **Drag** the lion to move it around the desktop; release invokes the fall/landing behavior.
- Use the **🦁 menu-bar item** to toggle Chase Cursor, Sleep, Jump, Reset Position or Quit.
- Move the pointer near the lion to trigger a curious reaction.

Some visual reactions currently use fallback artwork until the new animation sheets are supplied.

## Project structure

```text
lion-desktop-pet/
├── Sources/
│   ├── main.swift
│   ├── Character/
│   │   ├── CharacterState.swift
│   │   └── EmotionEngine.swift
│   └── Animation/
│       ├── AnimationClip.swift
│       ├── SpriteAnimator.swift
│       └── SpriteSheetLoader.swift
├── Resources/
│   └── Animations/
├── Tests/
│   ├── AnimationFoundationSmokeTests.swift
│   └── EmotionEngineTests.swift
├── ANIMATION_ASSET_SPEC.md
├── build_app.sh
└── README.md
```

## Automated checks and CI

GitHub Actions uses a macOS runner to:
1. Compile and run the animation foundation smoke tests.
2. Compile and run the emotion-engine smoke tests.
3. Build the macOS app.
4. Package the app as `LionPet-macOS-arm64.zip`.
5. Upload the ZIP and SHA-256 checksum as a workflow artifact.

Run the workflow from the repository's **Actions** tab or push a change to the project. A successful workflow run is required before treating the packaged app as verified.

## Remaining work

- Finish and validate the new three sprite sheets.
- Verify every frame mapping against the final artwork.
- Improve multi-display positioning and screen-edge behavior.
- Add user-configurable behavior settings, including chase and idle behavior.
- Persist user preferences between launches.
- Complete end-to-end visual and interaction testing on the target Mac.

## Links

- [Animation asset generation specification](ANIMATION_ASSET_SPEC.md)
- [GitHub Actions workflow](../.github/workflows/lionpet-macos.yml)
