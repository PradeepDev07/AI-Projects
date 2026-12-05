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

        engine.petTapped()
        precondition(engine.current == .happy, "First pet should make the pet happy")
        precondition(engine.affection > 0.5, "Petting should increase affection")
        precondition(engine.boredom < 0.1, "Petting should reduce boredom")

        engine.petGrabbed()
        precondition(engine.current == .startled, "Grabbing should startle the pet")
        engine.petReleased(afterFallDistance: 300)
        precondition(engine.current == .dizzy, "A high fall should make the pet dizzy")

        let ignored = EmotionEngine()
        for _ in 0..<10 {
            ignored.petWasIgnored()
        }
        precondition(ignored.current == .pouty, "Repeatedly ignoring the pet should cause a pout")

        print("LionPet emotion engine tests passed.")
    }
}
