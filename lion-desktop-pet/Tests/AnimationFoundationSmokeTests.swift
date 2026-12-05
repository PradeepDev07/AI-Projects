import Foundation

@main
struct AnimationFoundationSmokeTests {
    static func main() {
        let machine = CharacterStateMachine()
        precondition(machine.current == .idle, "Initial state must be idle")

        _ = machine.transition(to: .walk, duration: 1.0)
        precondition(machine.current == .walk, "State transition failed")
        precondition(!machine.advance(by: 0.4), "Timed state expired too early")
        precondition(machine.advance(by: 0.6), "Timed state did not expire")

        let animator = SpriteAnimator()
        precondition(animator.advance(state: .walk, by: 0) == 0, "Animation must start at frame zero")
        precondition(animator.advance(state: .walk, by: 0.13) == 1, "Walk animation did not advance")
        precondition(animator.advance(state: .walk, by: 0.40) == 0, "Looping animation did not wrap")

        _ = animator.advance(state: .sleep, by: 0)
        let lastSleepFrame = animator.advance(state: .sleep, by: 4.0)
        precondition(lastSleepFrame == 3, "Non-looping sleep animation must clamp to its final frame")

        print("LionPet animation foundation smoke tests passed.")
    }
}
