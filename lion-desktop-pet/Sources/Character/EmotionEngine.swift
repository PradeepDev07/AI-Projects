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
    private var elapsedTime: TimeInterval = 0
    private var nextPoutyReactionAt: TimeInterval = 0
    private var nextCursorRewardAt: TimeInterval = 0

    private let sleepyThreshold = 0.25
    private let restedThreshold = 0.80
    private let boredomThreshold = 0.75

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

    /// Advances needs and temporary reactions while the pet is awake.
    func advance(by deltaTime: TimeInterval) {
        let dt = max(0, deltaTime)
        guard dt > 0 else { return }

        elapsedTime += dt
        boredom = clamp01(boredom + dt / 240)
        energy = max(0.15, energy - dt / 900)
        happiness = max(0, happiness - dt / 1800)

        if emotionTimeRemaining > 0 {
            emotionTimeRemaining = max(0, emotionTimeRemaining - dt)
            if emotionTimeRemaining == 0 {
                settleMood()
            }
        }

        // Pouting is a short personality reaction with a cooldown. It should
        // not become a permanent mood simply because boredom remains elevated.
        if current == .calm,
           boredom >= boredomThreshold,
           elapsedTime >= nextPoutyReactionAt {
            nextPoutyReactionAt = elapsedTime + 45
            set(.pouty, for: 3.5)
        }

        if current == .calm && energy <= sleepyThreshold {
            set(.sleepy, for: 0)
        }
    }

    func cursorEnteredPersonalSpace() {
        guard !cursorIsNearby else { return }
        cursorIsNearby = true
        // Notice the cursor, but do not wake or change the mood while asleep.
        if current == .sleepy { return }
        boredom = max(0, boredom - 0.12)
        happiness = clamp01(happiness + 0.02)

        // Prevent XP farming by repeatedly moving the cursor in and out.
        if elapsedTime >= nextCursorRewardAt {
            awardExperience(2)
            nextCursorRewardAt = elapsedTime + 20
        }

        set(.curious, for: 1.8)
    }

    func cursorLeftPersonalSpace() {
        guard cursorIsNearby else { return }
        cursorIsNearby = false
        if emotionTimeRemaining == 0 && current == .curious {
            settleMood()
        }
    }

    func petTapped() {
        affection = clamp01(affection + 0.08)
        boredom = max(0, boredom - 0.35)
        energy = clamp01(energy + 0.04)
        happiness = clamp01(happiness + 0.12)
        awardExperience(12)
        set(affection >= 0.8 ? .excited : .happy, for: 2.2)
    }

    func petGrabbed() {
        awardExperience(3)
        set(.startled, for: 0.9)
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
        boredom = clamp01(boredom + 0.08)
        happiness = max(0, happiness - 0.04)
        if boredom >= boredomThreshold && elapsedTime >= nextPoutyReactionAt {
            nextPoutyReactionAt = elapsedTime + 45
            set(.pouty, for: 3.5)
        }
    }

    func markPlaySession() {
        boredom = max(0, boredom - 0.18)
        energy = max(0.15, energy - 0.06)
        happiness = clamp01(happiness + 0.1)
        awardExperience(4)
        set(.excited, for: 2.0)
    }

    /// Called when the controller actually enters the sleep state. It clears
    /// stale short-lived reactions so they do not resume after waking.
    func beginSleeping() {
        emotionTimeRemaining = 0
        current = .sleepy
    }

    /// Rest restores energy and mood. Boredom does not increase while asleep.
    func recoverWhileSleeping(by deltaTime: TimeInterval) {
        let dt = max(0, deltaTime)
        guard dt > 0 else { return }

        elapsedTime += dt
        energy = clamp01(energy + dt / 100)
        boredom = max(0, boredom - dt / 180)
        happiness = clamp01(happiness + dt / 240)
        emotionTimeRemaining = 0

        current = .sleepy
    }

    /// Called by the controller when the minimum rest time has elapsed and
    /// energy is high enough to wake naturally.
    func finishSleeping() {
        settleMood()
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
        if energy <= sleepyThreshold {
            current = .sleepy
        } else if cursorIsNearby {
            current = .curious
        } else {
            current = .calm
        }
        emotionTimeRemaining = 0
    }

    private func clamp01(_ value: Double) -> Double {
        min(1, max(0, value))
    }
}
