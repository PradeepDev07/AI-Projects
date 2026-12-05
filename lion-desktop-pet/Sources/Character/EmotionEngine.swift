import Foundation

enum PetEmotion: String, CaseIterable {
    case calm
    case curious
    case happy
    case excited
    case pouty
    case sleepy
    case startled
    case dizzy
}

/// Tracks the pet's internal mood independently from movement and sprite playback.
/// This makes emotion behavior testable even before the final emotion atlas exists.
final class EmotionEngine {
    private(set) var current: PetEmotion = .calm
    private(set) var affection: Double = 0.5
    private(set) var boredom: Double = 0
    private(set) var energy: Double = 1

    private var emotionTimeRemaining: TimeInterval = 0
    private var cursorIsNearby = false
    private var timeSinceInteraction: TimeInterval = 0

    func advance(by deltaTime: TimeInterval) {
        let dt = max(0, deltaTime)
        timeSinceInteraction += dt
        boredom = min(1, boredom + dt / 180)
        energy = max(0.15, energy - dt / 900)

        if emotionTimeRemaining > 0 {
            emotionTimeRemaining = max(0, emotionTimeRemaining - dt)
            if emotionTimeRemaining == 0 {
                settleMood()
            }
        } else if current == .calm, boredom >= 0.72 {
            set(.pouty, for: 3.5)
        } else if current == .calm, energy <= 0.28 {
            set(.sleepy, for: 5)
        }
    }

    func cursorEnteredPersonalSpace() {
        guard !cursorIsNearby else { return }
        cursorIsNearby = true
        boredom = max(0, boredom - 0.12)
        set(.curious, for: 1.8)
    }

    func cursorLeftPersonalSpace() {
        cursorIsNearby = false
    }

    func petTapped() {
        affection = min(1, affection + 0.08)
        boredom = max(0, boredom - 0.35)
        energy = min(1, energy + 0.04)
        timeSinceInteraction = 0
        set(affection >= 0.8 ? .excited : .happy, for: 2.2)
    }

    func petGrabbed() {
        set(.startled, for: 1.0)
    }

    func petReleased(afterFallDistance distance: Double) {
        if distance >= 260 {
            set(.dizzy, for: 1.4)
        } else {
            set(.curious, for: 0.8)
        }
    }

    func petWasIgnored() {
        boredom = min(1, boredom + 0.08)
        if boredom >= 0.72 {
            set(.pouty, for: 3.5)
        }
    }

    private func set(_ emotion: PetEmotion, for duration: TimeInterval) {
        current = emotion
        emotionTimeRemaining = max(0, duration)
    }

    private func settleMood() {
        if energy <= 0.28 {
            current = .sleepy
        } else if cursorIsNearby {
            current = .curious
        } else {
            current = .calm
        }
    }
}
