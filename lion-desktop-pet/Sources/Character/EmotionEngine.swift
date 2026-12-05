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

enum PetFood: String, CaseIterable {
    case milk
    case fish
    case roast

    var title: String {
        switch self {
        case .milk: return "Milk"
        case .fish: return "Fish"
        case .roast: return "Roast Meat"
        }
    }

    var goldCost: Int {
        switch self {
        case .milk: return 5
        case .fish: return 8
        case .roast: return 14
        }
    }

    var hungerReduction: Double {
        switch self {
        case .milk: return 0.18
        case .fish: return 0.30
        case .roast: return 0.48
        }
    }

    var energyRestore: Double {
        switch self {
        case .milk: return 0.08
        case .fish: return 0.06
        case .roast: return 0.12
        }
    }

    var happinessRestore: Double {
        switch self {
        case .milk: return 0.04
        case .fish: return 0.08
        case .roast: return 0.12
        }
    }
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
    let hunger: Double
    let gold: Int
    let unlockedAnimations: [String]
    let nextUnlockDescription: String
}

/// Owns mood, needs, wallet and progression. Kept independent of AppKit so it
/// can be tested without launching the desktop application.
final class EmotionEngine {
    private(set) var current: PetEmotion = .calm
    private(set) var affection: Double = 0.5
    private(set) var boredom: Double = 0
    private(set) var energy: Double = 1
    private(set) var happiness: Double = 0.65
    private(set) var hunger: Double = 0.35
    private(set) var gold: Int = 25
    private(set) var level: Int = 1
    private(set) var experience: Int = 0

    private var emotionTimeRemaining: TimeInterval = 0
    private var cursorIsNearby = false
    private var elapsedTime: TimeInterval = 0
    private var lastProgressPersistAt: TimeInterval = 0
    private var nextPoutyReactionAt: TimeInterval = 0

    private let persistenceEnabled: Bool
    private let defaults: UserDefaults
    private let storagePrefix = "LionPet.Progress."

    private var counterDayKey = ""
    private var tapExperienceToday = 0
    private var tapGoldToday = 0
    private var cursorExperienceToday = 0
    private var playExperienceToday = 0
    private var playGoldToday = 0
    private var lastTapRewardAt = -Double.greatestFiniteMagnitude
    private var lastCursorRewardAt = -Double.greatestFiniteMagnitude
    private var lastPlayRewardAt = -Double.greatestFiniteMagnitude
    private var lastDailyGiftDay = ""

    private let sleepyThreshold = 0.25
    private let restedThreshold = 0.80
    private let boredomThreshold = 0.75
    private let tapRewardCooldown: TimeInterval = 5
    private let tapExperienceDailyLimit = 12
    private let cursorExperienceDailyLimit = 5
    private let playExperienceDailyLimit = 16
    private let playGoldDailyLimit = 15
    private let tapGoldDailyLimit = 3

    var experienceToNextLevel: Int { level * 100 }

    init(persistenceEnabled: Bool = true, defaults: UserDefaults = .standard) {
        self.persistenceEnabled = persistenceEnabled
        self.defaults = defaults
        self.counterDayKey = EmotionEngine.dayKey()
        if persistenceEnabled {
            loadProgress()
            refreshDailyCounters()
            grantDailyGold()
        }
    }

    func snapshot() -> PetPersonalitySnapshot {
        PetPersonalitySnapshot(
            emotion: current,
            level: level,
            experience: experience,
            experienceToNextLevel: experienceToNextLevel,
            affection: affection,
            boredom: boredom,
            energy: energy,
            happiness: happiness,
            hunger: hunger,
            gold: gold,
            unlockedAnimations: Self.unlockedAnimations(for: level),
            nextUnlockDescription: Self.nextUnlockDescription(for: level)
        )
    }

    static func unlockedAnimations(for level: Int) -> [String] {
        var unlocked = ["Happy bounce", "Curious glance", "Sleep and wake"]
        if level >= 2 { unlocked.append("Eating animation") }
        if level >= 3 { unlocked.append("Golden gift celebration") }
        if level >= 5 { unlocked.append("Level-up victory") }
        if level >= 7 { unlocked.append("Heart burst") }
        return unlocked
    }

    static func nextUnlockDescription(for level: Int) -> String {
        if level < 2 { return "Level 2 — Eating animation" }
        if level < 3 { return "Level 3 — Golden gift celebration" }
        if level < 5 { return "Level 5 — Level-up victory" }
        if level < 7 { return "Level 7 — Heart burst" }
        return "All currently planned animations unlocked"
    }

    /// Advances needs and temporary reactions while the pet is awake.
    func advance(by deltaTime: TimeInterval) {
        let dt = max(0, deltaTime)
        guard dt > 0 else { return }

        elapsedTime += dt
        hunger = clamp01(hunger + dt / 1200)
        boredom = clamp01(boredom + dt / 240)
        energy = max(0.15, energy - dt / 900)
        happiness = max(0, happiness - dt / 1800)

        if hunger > 0.78 {
            happiness = max(0, happiness - (hunger - 0.78) * dt / 900)
        }

        if emotionTimeRemaining > 0 {
            emotionTimeRemaining = max(0, emotionTimeRemaining - dt)
            if emotionTimeRemaining == 0 {
                settleMood()
            }
        }

        if current == .calm,
           (boredom >= boredomThreshold || hunger >= 0.88),
           elapsedTime >= nextPoutyReactionAt {
            nextPoutyReactionAt = elapsedTime + 45
            set(.pouty, for: 3.5)
        }

        if current == .calm && energy <= sleepyThreshold {
            set(.sleepy, for: 0)
        }

        if elapsedTime - lastProgressPersistAt >= 30 {
            lastProgressPersistAt = elapsedTime
            persistProgress()
        }
    }

    func cursorEnteredPersonalSpace(at timestamp: TimeInterval = Date().timeIntervalSince1970) {
        guard !cursorIsNearby else { return }
        cursorIsNearby = true
        if current == .sleepy { return }

        refreshDailyCounters()
        if timestamp - lastCursorRewardAt >= 60,
           cursorExperienceToday < cursorExperienceDailyLimit {
            boredom = max(0, boredom - 0.08)
            happiness = clamp01(happiness + 0.01)
            awardExperience(1)
            cursorExperienceToday += 1
            lastCursorRewardAt = timestamp
            persistProgress()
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

    /// A click is a petting interaction, not an unlimited XP button.
    /// Only one reward can be earned every five seconds, with a small daily cap.
    @discardableResult
    func petTapped(at timestamp: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        refreshDailyCounters()
        guard timestamp - lastTapRewardAt >= tapRewardCooldown,
              tapExperienceToday + 3 <= tapExperienceDailyLimit else {
            return false
        }

        lastTapRewardAt = timestamp
        tapExperienceToday += 3
        awardExperience(3)

        if tapGoldToday < tapGoldDailyLimit {
            gold += 1
            tapGoldToday += 1
        }

        affection = clamp01(affection + 0.02)
        boredom = max(0, boredom - 0.10)
        happiness = clamp01(happiness + 0.04)
        set(affection >= 0.8 ? .excited : .happy, for: 2.2)
        persistProgress()
        return true
    }

    /// Grabbing is a physical interaction and reaction, not a progression exploit.
    func petGrabbed() {
        set(.startled, for: 0.9)
    }

    func petReleased(afterFallDistance distance: Double) {
        if distance >= 380 {
            happiness = max(0, happiness - 0.08)
            set(.dizzy, for: 1.4)
        } else {
            set(.curious, for: 0.8)
        }
        persistProgress()
    }

    func petWasIgnored() {
        boredom = clamp01(boredom + 0.08)
        happiness = max(0, happiness - 0.04)
        if (boredom >= boredomThreshold || hunger >= 0.88) && elapsedTime >= nextPoutyReactionAt {
            nextPoutyReactionAt = elapsedTime + 45
            set(.pouty, for: 3.5)
        }
    }

    /// Jump/play rewards are cooldown- and daily-limited independently of clicks.
    @discardableResult
    func markPlaySession(at timestamp: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        refreshDailyCounters()
        guard timestamp - lastPlayRewardAt >= 45,
              playExperienceToday + 4 <= playExperienceDailyLimit else {
            set(.excited, for: 1.2)
            return false
        }

        lastPlayRewardAt = timestamp
        playExperienceToday += 4
        awardExperience(4)
        if playGoldToday + 3 <= playGoldDailyLimit {
            gold += 3
            playGoldToday += 3
        }
        boredom = max(0, boredom - 0.18)
        energy = max(0.15, energy - 0.06)
        happiness = clamp01(happiness + 0.1)
        set(.excited, for: 2.0)
        persistProgress()
        return true
    }

    /// Food is bought and fed immediately. It restores hunger/needs but does not
    /// grant XP, so repeatedly purchasing food cannot be used to power-level.
    @discardableResult
    func feed(_ food: PetFood) -> Bool {
        guard gold >= food.goldCost, hunger > 0.03 else { return false }
        gold -= food.goldCost
        hunger = max(0, hunger - food.hungerReduction)
        energy = clamp01(energy + food.energyRestore)
        happiness = clamp01(happiness + food.happinessRestore)
        boredom = max(0, boredom - 0.08)
        set(.happy, for: 2.0)
        persistProgress()
        return true
    }

    /// A gold gift is a deliberate currency sink with a happiness/affection boost.
    @discardableResult
    func giveGoldGift() -> Bool {
        let giftCost = 20
        guard gold >= giftCost else { return false }
        gold -= giftCost
        happiness = clamp01(happiness + 0.20)
        affection = clamp01(affection + 0.06)
        energy = clamp01(energy + 0.02)
        set(.excited, for: 2.8)
        persistProgress()
        return true
    }

    /// Called when the controller actually enters the sleep state.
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
        if elapsedTime - lastProgressPersistAt >= 30 {
            lastProgressPersistAt = elapsedTime
            persistProgress()
        }
    }

    func finishSleeping() {
        settleMood()
        persistProgress()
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

    private func refreshDailyCounters() {
        let today = Self.dayKey()
        guard counterDayKey != today else { return }
        counterDayKey = today
        tapExperienceToday = 0
        tapGoldToday = 0
        cursorExperienceToday = 0
        playExperienceToday = 0
        playGoldToday = 0
        persistProgress()
    }

    private func grantDailyGold() {
        let today = Self.dayKey()
        guard lastDailyGiftDay != today else { return }
        if !lastDailyGiftDay.isEmpty {
            gold += 10
        }
        lastDailyGiftDay = today
        persistProgress()
    }

    private func loadProgress() {
        guard defaults.object(forKey: storagePrefix + "level") != nil else {
            lastDailyGiftDay = Self.dayKey()
            persistProgress()
            return
        }

        level = max(1, defaults.integer(forKey: storagePrefix + "level"))
        experience = max(0, defaults.integer(forKey: storagePrefix + "experience"))
        affection = clamp01(defaults.double(forKey: storagePrefix + "affection"))
        boredom = clamp01(defaults.double(forKey: storagePrefix + "boredom"))
        energy = clamp01(defaults.double(forKey: storagePrefix + "energy"))
        happiness = clamp01(defaults.double(forKey: storagePrefix + "happiness"))
        hunger = clamp01(defaults.double(forKey: storagePrefix + "hunger"))
        gold = max(0, defaults.integer(forKey: storagePrefix + "gold"))
        counterDayKey = defaults.string(forKey: storagePrefix + "counterDayKey") ?? Self.dayKey()
        tapExperienceToday = defaults.integer(forKey: storagePrefix + "tapExperienceToday")
        tapGoldToday = defaults.integer(forKey: storagePrefix + "tapGoldToday")
        cursorExperienceToday = defaults.integer(forKey: storagePrefix + "cursorExperienceToday")
        playExperienceToday = defaults.integer(forKey: storagePrefix + "playExperienceToday")
        playGoldToday = defaults.integer(forKey: storagePrefix + "playGoldToday")
        lastTapRewardAt = defaults.object(forKey: storagePrefix + "lastTapRewardAt") == nil
            ? -Double.greatestFiniteMagnitude
            : defaults.double(forKey: storagePrefix + "lastTapRewardAt")
        lastCursorRewardAt = defaults.object(forKey: storagePrefix + "lastCursorRewardAt") == nil
            ? -Double.greatestFiniteMagnitude
            : defaults.double(forKey: storagePrefix + "lastCursorRewardAt")
        lastPlayRewardAt = defaults.object(forKey: storagePrefix + "lastPlayRewardAt") == nil
            ? -Double.greatestFiniteMagnitude
            : defaults.double(forKey: storagePrefix + "lastPlayRewardAt")
        lastDailyGiftDay = defaults.string(forKey: storagePrefix + "lastDailyGiftDay") ?? ""
    }

    private func persistProgress() {
        guard persistenceEnabled else { return }
        defaults.set(level, forKey: storagePrefix + "level")
        defaults.set(experience, forKey: storagePrefix + "experience")
        defaults.set(affection, forKey: storagePrefix + "affection")
        defaults.set(boredom, forKey: storagePrefix + "boredom")
        defaults.set(energy, forKey: storagePrefix + "energy")
        defaults.set(happiness, forKey: storagePrefix + "happiness")
        defaults.set(hunger, forKey: storagePrefix + "hunger")
        defaults.set(gold, forKey: storagePrefix + "gold")
        defaults.set(counterDayKey, forKey: storagePrefix + "counterDayKey")
        defaults.set(tapExperienceToday, forKey: storagePrefix + "tapExperienceToday")
        defaults.set(tapGoldToday, forKey: storagePrefix + "tapGoldToday")
        defaults.set(cursorExperienceToday, forKey: storagePrefix + "cursorExperienceToday")
        defaults.set(playExperienceToday, forKey: storagePrefix + "playExperienceToday")
        defaults.set(playGoldToday, forKey: storagePrefix + "playGoldToday")
        if lastTapRewardAt.isFinite { defaults.set(lastTapRewardAt, forKey: storagePrefix + "lastTapRewardAt") }
        if lastCursorRewardAt.isFinite { defaults.set(lastCursorRewardAt, forKey: storagePrefix + "lastCursorRewardAt") }
        if lastPlayRewardAt.isFinite { defaults.set(lastPlayRewardAt, forKey: storagePrefix + "lastPlayRewardAt") }
        defaults.set(lastDailyGiftDay, forKey: storagePrefix + "lastDailyGiftDay")
    }

    private static func dayKey(for date: Date = Date()) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    private func clamp01(_ value: Double) -> Double {
        min(1, max(0, value))
    }
}
