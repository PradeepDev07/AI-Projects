# LionPet 🦁

A native macOS desktop companion built with Swift and AppKit. LionPet lives above normal windows, reacts to mouse interactions, moves around the desktop and develops a personality through play and time.

> **Artwork status:** New transparent sprite sheets are being generated. The app can use a temporary native lion symbol when artwork is missing. See [ANIMATION_ASSET_SPEC.md](ANIMATION_ASSET_SPEC.md) for exact image prompts, dimensions, frame order and file paths.

## Current implementation

### Character and animation
- Borderless, transparent, floating desktop window
- Pixel-accurate sprite hit testing lets clicks pass through transparent areas to apps underneath
- Separate character state machine and sprite animator
- Idle, walk, run, jump, sleep, happy, carry, fall, dizzy and landing states
- Independent frame timing per animation clip
- Sleep plays its sit-down transition once, then loops only the two resting/breathing frames
- Waking reverses the sleep frames once before returning to the standing idle animation
- Falling plays once and holds its pre-impact pose until physics lands
- Sprite slicing trims a small transparent safety margin from each cell to suppress neighboring-frame edge fragments
- Horizontal movement during jumps and screen-edge clamping
- Drag-and-release fall physics
- Optional sprite atlases with fallback behavior when an atlas is missing
- Window Buddy Mode: notices active macOS apps and visible app windows
- Walks along a window edge or performs a small hop to perch on the active window
- Pauses on a window, occasionally glances around, and reacts to app switches
- Window Buddy Mode can be enabled or disabled from the menu-bar menu

### Personality and progression
- Moods: calm, curious, happy, excited, pouty, sleepy, startled and dizzy
- Affection, boredom, energy, hunger and happiness meters
- Experience points, persistent levels, a gold wallet and level-based animation unlocks
- Anti-farming click rewards: one rewarded pet every five seconds, capped at 12 tap XP per day
- Cursor and play rewards also use cooldowns and daily caps; carrying does not grant XP
- Milk, fish and roast meat can be bought and fed to restore hunger and other needs
- Gold gifts cost 20 gold and increase happiness and affection
- Daily gold allowance and earned gold/XP progress persist between launches
- Idle boredom can trigger pouting; low energy can trigger sleepiness
- Sleeping restores energy and gradually reduces boredom while restoring happiness
- Pouty reactions have a cooldown rather than becoming a permanent mood
- Cursor-proximity XP has a cooldown to prevent repeated enter/leave farming
- A live **Personality & Levels** dashboard is available from the menu-bar icon

The dashboard displays mood, level, XP progress, gold, affection, happiness, energy, hunger, boredom and unlocked animations. Progress and wallet values are stored with UserDefaults and survive app restarts. Care actions spend gold and do not grant XP, while tap, cursor and play rewards are bounded to stop simple interaction farming.

### Window Buddy Mode and privacy

Window Buddy uses macOS application activation notifications and the public on-screen window list to read only the active app's name and visible window geometry. It does not read window text, screenshots, keystrokes or document contents, and the first version does not request Accessibility permission. The lion moves its own transparent window; it does not resize, move or control other applications. Turn Window Buddy Mode off from the menu-bar menu at any time.

## Animation artwork

Generate four transparent RGBA PNG sheets. The optional reward atlas may be added after the three core sheets:

| Asset | Grid | Cell size | Full image size | Filename |
|---|---:|---:|---:|---|
| Main character | 4 × 6 | 128 × 128 px | 512 × 768 px | `spritesheet.png` |
| Carry / fall / landing | 8 × 5 | 128 × 128 px | 1024 × 640 px | `lionpet_interaction_atlas.png` |
| Emotions | 8 × 4 | 128 × 128 px | 1024 × 512 px | `lionpet_emotions_atlas.png` |
| Reward animations | 8 × 4 | 128 × 128 px | 1024 × 512 px | `lionpet_rewards_atlas.png` |

Save them here:

```text
Resources/
├── spritesheet.png
└── Animations/
    ├── lionpet_interaction_atlas.png
    ├── lionpet_emotions_atlas.png
    └── lionpet_rewards_atlas.png
```

Keep exact dimensions, frame order, filenames and folders. No backgrounds, labels, grid lines, gutters or borders. Full frame-by-frame prompts are in [ANIMATION_ASSET_SPEC.md](ANIMATION_ASSET_SPEC.md).

## Requirements

- macOS 13 or later
- Xcode Command Line Tools: `xcode-select --install`
- Swift compiler from the Command Line Tools

No Python or Pillow dependency is needed to build the app.

## Build and launch

From this directory:

```bash
chmod +x build_app.sh
./build_app.sh
```

This creates and opens `build/LionPet.app`. To build without launching:

```bash
./build_app.sh --no-open
```

## Controls

- **Click** the lion to pet it; rewarded taps have a five-second cooldown and a daily XP cap.
- Open **Care & Rewards** from the menu-bar icon to feed milk, fish or roast meat, or spend 20 gold on a gift.
- **Drag** the lion to carry it; release starts the fall/landing sequence.
- Move the cursor near the lion to trigger curiosity.
- **Window Buddy Mode** is enabled by default. The lion reacts when you switch apps and gently hops or walks to perch on the active app's visible window.
- Use the menu-bar lion icon to open Care & Rewards, toggle Window Buddy Mode and Chase Cursor, Sleep, Jump, Reset Position and Quit.
- Choose **Personality & Levels…** from the menu to inspect mood and progression.

## Project structure

```text
Sources/
├── main.swift
├── UI/
│   └── PersonalityDashboard.swift
├── Character/
│   ├── CharacterState.swift
│   ├── EmotionEngine.swift
│   └── WindowBuddyTracker.swift
└── Animation/
    ├── AnimationClip.swift
    ├── SpriteAnimator.swift
    └── SpriteSheetLoader.swift
Tests/
├── AnimationFoundationSmokeTests.swift
└── EmotionEngineTests.swift
```

## Automated checks

GitHub Actions on macOS compiles and runs the animation/state tests, emotion/progression tests and sprite-sheet edge-cropping test, builds the app, then packages a ZIP and SHA-256 checksum as a workflow artifact.

## Remaining work

- Generate and integrate the optional reward atlas for eating, gold gifts, level-up celebrations and heart bursts.
- Tune the animation timing and movement on the target Mac with the actual artwork.
- Add further progression milestones, collectible accessories and daily care challenges.
- Add configurable personality and movement settings.
- Improve multi-monitor movement and complete end-to-end visual QA.
- Add optional Accessibility-backed interactions only with explicit user consent.
