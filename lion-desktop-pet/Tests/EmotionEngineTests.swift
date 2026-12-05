import Foundation

@main
struct EmotionEngineTests {
    static func main() {
        let engine = EmotionEngine(persistenceEnabled: false)
        precondition(engine.current == .calm, "New pet should start calm")

        engine.cursorEnteredPersonalSpace()
        precondition(engine.current == .curious, "Nearby cursor should trigger curiosity")
        engine.cursorLeftPersonalSpace()
        engine.advance(by: 2)
        precondition(engine.current == .calm, "Curiosity should settle after its timer")

        let nearbyPet = EmotionEngine(persistenceEnabled: false)
        nearbyPet.cursorEnteredPersonalSpace()
        nearbyPet.advance(by: 2.0)
        precondition(nearbyPet.current == .curious,
                     "The pet should remain curious while the cursor stays nearby")
        nearbyPet.cursorLeftPersonalSpace()
        precondition(nearbyPet.current == .calm,
                     "The pet should settle after the cursor leaves")

        engine.petTapped()
        precondition(engine.current == .happy, "First pet should make the pet happy")
        precondition(engine.affection > 0.5, "Petting should increase affection")
        precondition(engine.boredom < 0.1, "Petting should reduce boredom")

        engine.petGrabbed()
        precondition(engine.current == .startled, "Grabbing should startle the pet")
        engine.petReleased(afterFallDistance: 450)
        precondition(engine.current == .dizzy, "A high fall should make the pet dizzy")

        let gentleRelease = EmotionEngine(persistenceEnabled: false)
        gentleRelease.petReleased(afterFallDistance: 300)
        precondition(gentleRelease.current == .curious,
                     "A moderate lift should not trigger an exaggerated dizzy reaction")

        let ignored = EmotionEngine(persistenceEnabled: false)
        for _ in 0..<10 {
            ignored.petWasIgnored()
        }
        precondition(ignored.current == .pouty, "Repeatedly ignoring the pet should cause a pout")
        ignored.advance(by: 4)
        precondition(ignored.current == .calm,
                     "A pout should end instead of becoming a permanent mood")
        ignored.advance(by: 1)
        precondition(ignored.current == .calm,
                     "A high boredom value must respect the pout reaction cooldown")

        let tired = EmotionEngine(persistenceEnabled: false)
        tired.advance(by: 700)
        tired.advance(by: 4)
        precondition(tired.current == .sleepy,
                     "Low energy should settle into the sleepy mood")
        let boredomBeforeRest = tired.boredom
        let happinessBeforeRest = tired.happiness
        tired.beginSleeping()
        tired.recoverWhileSleeping(by: 60)
        precondition(tired.energy >= 0.80,
                     "A full rest interval should restore low energy")
        precondition(tired.boredom < boredomBeforeRest,
                     "Boredom should decrease while sleeping")
        precondition(tired.happiness > happinessBeforeRest,
                     "Happiness should recover during sleep")
        precondition(tired.current == .sleepy,
                     "The pet should remain sleepy until the controller wakes it")
        tired.finishSleeping()
        precondition(tired.current == .calm,
                     "The pet should wake with a settled mood after recovering")

        // Thousands of rapid taps must not mint XP or happiness.
        let antiSpam = EmotionEngine(persistenceEnabled: false)
        for index in 0..<1_000 {
            _ = antiSpam.petTapped(at: 1_000 + Double(index) / 1_000)
        }
        precondition(antiSpam.experience == 3, "Rapid clicks must earn only the first tap reward")
        precondition(antiSpam.level == 1, "Rapid clicks must not power-level the pet")
        precondition(antiSpam.gold == 26, "Rapid clicks must not mint extra gold")
        precondition(!antiSpam.petTapped(at: 1_004.9), "Tap cooldown must reject early rewards")
        precondition(antiSpam.petTapped(at: 1_005), "Tap reward should become available after cooldown")
        precondition(antiSpam.petTapped(at: 1_010), "Third daily tap reward should be available")
        precondition(antiSpam.petTapped(at: 1_015), "Fourth daily tap reward should be available")
        precondition(!antiSpam.petTapped(at: 1_020), "Daily tap XP cap must stop repeated rewards")
        precondition(antiSpam.experience == 12, "Tap rewards must respect the daily XP cap")

        // Moving the cursor in and out repeatedly must not farm mood stats or XP.
        let cursorAntiSpam = EmotionEngine(persistenceEnabled: false)
        for index in 0..<1_000 {
            let timestamp = 3_000 + Double(index) / 1_000
            cursorAntiSpam.cursorEnteredPersonalSpace(at: timestamp)
            cursorAntiSpam.cursorLeftPersonalSpace()
        }
        precondition(cursorAntiSpam.experience == 1,
                     "Cursor enter/leave spam must earn only one XP during the cooldown")
        precondition(cursorAntiSpam.happiness <= 0.66,
                     "Cursor toggling must not repeatedly raise happiness")

        let care = EmotionEngine(persistenceEnabled: false)
        let initialXP = care.experience
        let initialHunger = care.hunger
        precondition(care.feed(.milk), "Milk should be purchasable with starting gold")
        precondition(care.gold == 20, "Feeding should deduct the milk cost")
        precondition(care.hunger < initialHunger, "Food should reduce hunger")
        precondition(care.experience == initialXP, "Food purchases must not grant XP")
        precondition(care.giveGoldGift(), "A gold gift should be accepted when affordable")
        precondition(care.gold == 0, "Gold gift should deduct its full cost")
        precondition(care.happiness > 0.65, "Gold gift should increase happiness")
        precondition(!care.giveGoldGift(), "An unaffordable gold gift should be rejected")

        let playRewards = EmotionEngine(persistenceEnabled: false)
        precondition(playRewards.markPlaySession(at: 2_000), "First play session should grant a reward")
        precondition(!playRewards.markPlaySession(at: 2_020), "Play reward cooldown should reject farming")
        precondition(playRewards.markPlaySession(at: 2_045), "Play reward should return after cooldown")
        precondition(playRewards.experience == 8, "Play rewards should grant bounded XP")
        precondition(playRewards.gold == 31, "Play rewards should grant bounded gold")

        let unlocks = EmotionEngine(persistenceEnabled: false).snapshot()
        precondition(unlocks.unlockedAnimations.contains("Happy bounce"),
                     "Base animations should be available at level one")
        precondition(unlocks.nextUnlockDescription.contains("Level 2"),
                     "Snapshot should explain the next animation unlock")
        precondition(EmotionEngine.unlockedAnimations(for: 5).contains("Level-up victory"),
                     "Level five should unlock the victory animation")
        precondition(EmotionEngine.unlockedAnimations(for: 7).contains("Heart burst"),
                     "Level seven should unlock the heart animation")

        precondition(care.snapshot().hunger >= 0 && care.snapshot().gold == 0,
                     "Snapshot should expose hunger and wallet state")

        let suiteName = "LionPet.Progression.Persistence.Tests"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        testDefaults.removePersistentDomain(forName: suiteName)
        let savedPet = EmotionEngine(defaults: testDefaults)
        let saveTimestamp = Date().timeIntervalSince1970
        precondition(savedPet.petTapped(at: saveTimestamp), "Persisted pet should accept its first tap")
        let reopenedPet = EmotionEngine(defaults: testDefaults)
        precondition(reopenedPet.experience == 3 && reopenedPet.gold == 26,
                     "XP and gold must survive app relaunch")
        precondition(!reopenedPet.petTapped(at: saveTimestamp + 1),
                     "Tap cooldown must survive app relaunch")
        testDefaults.removePersistentDomain(forName: suiteName)
        print("LionPet anti-farming, care economy, persistence, unlock and emotion tests passed.")
    }
}
