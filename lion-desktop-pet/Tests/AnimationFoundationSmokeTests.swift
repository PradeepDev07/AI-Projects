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
        precondition(animator.advance(state: .sleep, by: 4.0) == 3, "Non-looping sleep animation must clamp")

        let carry = AnimationLibrary.clip(for: .scruffCarry)
        precondition(carry.sheet == .interactions && carry.row == 0 && carry.frameCount == 8,
                     "Scruff carry must map to interaction row 0")
        let bodyGrab = AnimationLibrary.clip(for: .bodyGrab)
        precondition(bodyGrab.sheet == .interactions && bodyGrab.row == 1 && bodyGrab.frameCount == 8,
                     "Body grab must map to interaction row 1")
        let falling = AnimationLibrary.clip(for: .fall)
        precondition(falling.sheet == .interactions && falling.row == 2,
                     "Falling must map to interaction row 2")
        let dizzy = AnimationLibrary.clip(for: .dizzy)
        precondition(dizzy.sheet == .interactions && dizzy.row == 3,
                     "Dizzy must map to interaction row 3")
        let landing = AnimationLibrary.clip(for: .land)
        precondition(landing.sheet == .interactions && landing.row == 4,
                     "Landing must map to interaction row 4")

        print("LionPet animation foundation and interaction atlas tests passed.")
    }
}
