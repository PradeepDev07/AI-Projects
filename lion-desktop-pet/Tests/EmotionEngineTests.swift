import Foundation

@main
struct EmotionEngineTests {
    static func main() {
        let engine = EmotionEngine()
        precondition(engine.current == .calm, "New pet should start calm")

        engine.cursorEnteredPersonalSpace()
        precondition(engine.current == .curious, "Nearby cursor should trigger curiosity")
        engine.cursorLeftPersonalSpace()
        engine.advance(by: 2)
        precondition(engine.current == .calm, "Curiosity should settle after its timer")

        let nearbyPet = EmotionEngine()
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

        let gentleRelease = EmotionEngine()
        gentleRelease.petReleased(afterFallDistance: 300)
        precondition(gentleRelease.current == .curious,
                     "A moderate lift should not trigger an exaggerated dizzy reaction")

        let ignored = EmotionEngine()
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

        let tired = EmotionEngine()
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

        let leveling = EmotionEngine()
        for _ in 0..<9 { leveling.petTapped() }
        precondition(leveling.level >= 2, "Repeated positive interaction should level up the pet")
        precondition(leveling.experienceToNextLevel == leveling.level * 100, "XP threshold should scale with level")
        precondition(leveling.snapshot().affection > 0.5, "Personality snapshot should expose affection")
        print("LionPet emotion engine and progression tests passed.")
    }
}
