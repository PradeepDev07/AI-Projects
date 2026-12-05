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
        let walkFPS = AnimationLibrary.clip(for: .walk).framesPerSecond
        precondition(animator.advance(state: .walk, by: 1.0 / walkFPS + 0.01) == 1,
                     "Walk animation did not advance")
        precondition(animator.advance(state: .walk, by: 3.0 / walkFPS + 0.01) == 0,
                     "Looping walk animation did not wrap")

        let sleepClipForPlayback = AnimationLibrary.clip(for: .sleep)
        let sleepAnimator = SpriteAnimator()
        _ = sleepAnimator.advance(state: .sleep, by: 0)
        let sleepFrameDuration = 1.0 / sleepClipForPlayback.framesPerSecond
        precondition(sleepClipForPlayback.loops, "Sleep breathing animation must loop")
        precondition(sleepClipForPlayback.loopStartFrame == 2,
                     "Sleep must play its sit-down frames once before resting")
        precondition(sleepAnimator.advance(state: .sleep, by: sleepFrameDuration + 0.001) == 1,
                     "Sleep sit-down transition did not advance")
        precondition(sleepAnimator.advance(state: .sleep, by: sleepFrameDuration + 0.001) == 2,
                     "Sleep did not reach its resting pose")
        precondition(sleepAnimator.advance(state: .sleep, by: sleepFrameDuration + 0.001) == 3,
                     "Sleep breathing animation did not reach its second resting pose")
        precondition(sleepAnimator.advance(state: .sleep, by: sleepFrameDuration + 0.001) == 2,
                     "Sleep must loop between resting frames, not replay sit-down")
        precondition(sleepAnimator.advance(state: .sleep, by: sleepFrameDuration + 0.001) == 3,
                     "Sleep breathing loop did not remain in its resting poses")

        let carry = AnimationLibrary.clip(for: .scruffCarry)
        precondition(carry.sheet == .interactions && carry.row == 0 && carry.frameCount == 8,
                     "Scruff carry must map to interaction row 0")
        precondition(!carry.loops, "Scruff carry must settle on its held pose")
        let bodyGrab = AnimationLibrary.clip(for: .bodyGrab)
        precondition(bodyGrab.sheet == .interactions && bodyGrab.row == 1 && bodyGrab.frameCount == 8,
                     "Body grab must map to interaction row 1")
        precondition(!bodyGrab.loops, "Body grab must not restart the lift gesture")
        let falling = AnimationLibrary.clip(for: .fall)
        precondition(falling.sheet == .interactions && falling.row == 2,
                     "Falling must map to interaction row 2")
        precondition(!falling.loops && falling.playbackDuration > 0.7,
                     "Falling must play once and hold its final pre-impact pose")
        let dizzy = AnimationLibrary.clip(for: .dizzy)
        precondition(dizzy.sheet == .interactions && dizzy.row == 3,
                     "Dizzy must map to interaction row 3")
        let landing = AnimationLibrary.clip(for: .land)
        precondition(landing.sheet == .interactions && landing.row == 4,
                     "Landing must map to interaction row 4")
        precondition(!landing.loops, "Landing must play once")
        precondition(abs(landing.playbackDuration - 0.7) < 0.0001,
                     "Landing timer must cover the complete eight-frame clip")

        let curious = AnimationLibrary.clip(for: .curious)
        precondition(curious.sheet == .emotions && curious.row == 0 && curious.frameCount == 8,
                     "Curious must map to emotion row 0")
        precondition(!curious.loops, "Curious punctuation reaction must play only once")
        let curiousAnimator = SpriteAnimator()
        _ = curiousAnimator.advance(state: .curious, by: 0)
        precondition(curiousAnimator.advance(state: .curious, by: 10) == 7,
                     "Curious reaction must settle on its final calm pose")
        precondition(curiousAnimator.advance(state: .curious, by: 1) == 7,
                     "Curious reaction must not restart after reaching its final pose")
        let excited = AnimationLibrary.clip(for: .excited)
        precondition(excited.sheet == .emotions && excited.row == 1,
                     "Excited must map to emotion row 1")
        let pouty = AnimationLibrary.clip(for: .pouty)
        precondition(pouty.sheet == .emotions && pouty.row == 2,
                     "Pouty must map to emotion row 2")
        precondition(!pouty.loops, "Pouty huff reaction must not repeat continuously")
        let startled = AnimationLibrary.clip(for: .startled)
        precondition(startled.sheet == .emotions && startled.row == 3,
                     "Startled must map to emotion row 3")


        let idleClip = AnimationLibrary.clip(for: .idle)
        precondition(idleClip.framesPerSecond <= 1,
                     "Idle blinking should be occasional, not constant")
        let windowWalk = AnimationLibrary.clip(for: .windowWalk)
        precondition(windowWalk.sheet == .original && windowWalk.row == 1 && windowWalk.loops,
                     "Window walking must reuse the regular walk cycle")
        let windowHop = AnimationLibrary.clip(for: .windowHop)
        precondition(windowHop.sheet == .original && windowHop.row == 3 && !windowHop.loops,
                     "Window hopping must reuse the one-shot jump cycle")
        let perch = AnimationLibrary.clip(for: .perch)
        precondition(perch.sheet == .original && perch.row == 0 && perch.framesPerSecond <= 1,
                     "Perching must reuse the calm, slow-blinking idle cycle")

        let runClip = AnimationLibrary.clip(for: .run)
        precondition(runClip.row == 2 && runClip.framesPerSecond == 8,
                     "Run animation must use its tuned four-frame cycle")
        let jumpClip = AnimationLibrary.clip(for: .jump)
        precondition(jumpClip.row == 3 && jumpClip.frameCount == 4 && !jumpClip.loops,
                     "Jump must use the dedicated one-shot jump row")
        let jumpAnimator = SpriteAnimator()
        _ = jumpAnimator.advance(state: .jump, by: 0)
        precondition(jumpAnimator.advance(state: .jump, by: jumpClip.playbackDuration + 1) == 3,
                     "Jump animation must hold its final descent frame")
        let sleepClip = AnimationLibrary.clip(for: .sleep)
        precondition(sleepClip.loops, "Sleep breathing animation must loop")
        let wakeClip = AnimationLibrary.clip(for: .wake)
        precondition(wakeClip.frameIndices == [3, 2, 1, 0] && !wakeClip.loops,
                     "Wake-up must reverse the sleeping row exactly once")
        let wakeAnimator = SpriteAnimator()
        precondition(wakeAnimator.advance(state: .wake, by: 0) == 3,
                     "Wake-up must start from the final sleeping pose")
        precondition(wakeAnimator.advance(state: .wake, by: 1.0 / wakeClip.framesPerSecond + 0.01) == 2,
                     "Wake-up must reverse the breathing frame order")
        precondition(wakeAnimator.advance(state: .wake, by: 10) == 0,
                     "Wake-up must finish in the curled pose and hold")
        let happyClip = AnimationLibrary.clip(for: .happy)
        precondition(!happyClip.loops, "Happy reaction must not loop its bounce repeatedly")

        let eating = AnimationLibrary.clip(for: .eat)
        precondition(eating.sheet == .rewards && eating.row == 0 && !eating.loops,
                     "Eating must use reward atlas row zero as a one-shot")
        let goldGift = AnimationLibrary.clip(for: .goldGift)
        precondition(goldGift.sheet == .rewards && goldGift.row == 1 && !goldGift.loops,
                     "Gold gift celebration must use reward atlas row one")
        let levelUp = AnimationLibrary.clip(for: .levelUp)
        precondition(levelUp.sheet == .rewards && levelUp.row == 2,
                     "Level-up victory must use reward atlas row two")
        let heartBurst = AnimationLibrary.clip(for: .heartBurst)
        precondition(heartBurst.sheet == .rewards && heartBurst.row == 3,
                     "Heart burst must use reward atlas row three")
        let rewardFallback = AnimationLibrary.clip(for: .eat, hasRewardsAtlas: false)
        precondition(rewardFallback.sheet == .emotions && rewardFallback.row == 1,
                     "Reward animations must gracefully fall back before the new atlas is installed")
        print("LionPet animation foundation, interaction, care and reward atlas tests passed.")
    }
}
