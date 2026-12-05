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

struct PetPersonalitySnapshot {
    let emotion: PetEmotion
    let level: Int
    let experience: Int
    let experienceToNextLevel: Int
    let affection: Double
    let boredom: Double
    let energy: Double
    let happiness: Double
}

/// Owns mood, needs, affection and progression. Kept independent of AppKit so it
/// can be tested without launching the desktop application.
final class EmotionEngine {
    private(set) var current: PetEmotion = .calm
    private(set) var affection: Double = 0.5
    private(set) var boredom: Double = 0
    private(set) var energy: Double = 1
    private(set) var happiness: Double = 0.65
    private(set) var level: Int = 1
    private(set) var experience: Int = 0

    private var emotionTimeRemaining: TimeInterval = 0
    private var cursorIsNearby = false
    private var timeSinceInteraction: TimeInterval = 0

    var experienceToNextLevel: Int { level * 100 }

    func snapshot() -> PetPersonalitySnapshot {
        PetPersonalitySnapshot(
            emotion: current,
            level: level,
            experience: experience,
            experienceToNextLevel: experienceToNextLevel,
            affection: affection,
            boredom: boredom,
            energy: energy,
            happiness: happiness
        )
    }

    func advance(by deltaTime: TimeInterval) {
        let dt = max(0, deltaTime)
        timeSinceInteraction += dt
        boredom = min(1, boredom + dt / 180)
        energy = max(0.15, energy - dt / 900)
        happiness = max(0, happiness - dt / 1500)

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
        happiness = min(1, happiness + 0.02)
        awardExperience(2)
        set(.curious, for: 1.8)
    }

    func cursorLeftPersonalSpace() {
        guard cursorIsNearby else { return }
        cursorIsNearby = false
        // If the curiosity timer already elapsed while the cursor was nearby,
        // settle immediately instead of leaving the pet curious indefinitely.
        if emotionTimeRemaining == 0 && current == .curious {
            settleMood()
        }
    }

    func petTapped() {
        affection = min(1, affection + 0.08)
        boredom = max(0, boredom - 0.35)
        energy = min(1, energy + 0.04)
        happiness = min(1, happiness + 0.12)
        timeSinceInteraction = 0
        awardExperience(12)
        set(affection >= 0.8 ? .excited : .happy, for: 2.2)
    }

    func petGrabbed() {
        awardExperience(3)
        set(.startled, for: 1.0)
    }

    func petReleased(afterFallDistance distance: Double) {
        if distance >= 380 {
            happiness = max(0, happiness - 0.08)
            set(.dizzy, for: 1.4)
        } else {
            set(.curious, for: 0.8)
        }
    }

    func petWasIgnored() {
        boredom = min(1, boredom + 0.08)
        happiness = max(0, happiness - 0.04)
        if boredom >= 0.72 {
            set(.pouty, for: 3.5)
        }
    }

    func markPlaySession() {
        boredom = max(0, boredom - 0.18)
        energy = max(0.15, energy - 0.06)
        happiness = min(1, happiness + 0.1)
        timeSinceInteraction = 0
        awardExperience(4)
        set(.excited, for: 2.0)
    }

    func recoverWhileSleeping(by deltaTime: TimeInterval) {
        let dt = max(0, deltaTime)
        energy = min(1, energy + dt / 120)
        boredom = min(1, boredom + dt / 600)
        if energy >= 0.8 {
            settleMood()
        }
    }

    private func awardExperience(_ amount: Int) {
        experience += max(0, amount)
        while experience >= experienceToNextLevel {
            experience -= experienceToNextLevel
            level += 1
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
        } else if boredom >= 0.72 {
            current = .pouty
        } else {
            current = .calm
        }
    }
}
