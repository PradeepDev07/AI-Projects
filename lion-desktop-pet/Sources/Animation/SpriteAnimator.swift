import Foundation

/// Deterministic frame clock. It never changes character state or position.
final class SpriteAnimator {
    private(set) var currentFrame = 0
    private var activeState: CharacterState?
    private var elapsed: TimeInterval = 0

    func reset(for state: CharacterState) {
        activeState = state
        currentFrame = 0
        elapsed = 0
    }

    @discardableResult
    func advance(state: CharacterState, by deltaTime: TimeInterval) -> Int {
        if activeState != state {
            reset(for: state)
        }

        let clip = AnimationLibrary.clip(for: state)
        elapsed += max(0, deltaTime)
        let frameDuration = 1.0 / clip.framesPerSecond

        while elapsed >= frameDuration {
            elapsed -= frameDuration
            if currentFrame + 1 < clip.frameCount {
                currentFrame += 1
            } else if clip.loops {
                currentFrame = clip.loopStartFrame
            } else {
                currentFrame = clip.frameCount - 1
                elapsed = 0
                break
            }
        }
        return currentFrame
    }
}
