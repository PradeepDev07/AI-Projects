import Foundation

/// Deterministic frame clock. It never changes character state or position.
final class SpriteAnimator {
    private(set) var currentFrame = 0
    private var activeState: CharacterState?
    private var playbackIndex = 0
    private var elapsed: TimeInterval = 0

    func reset(for state: CharacterState) {
        activeState = state
        playbackIndex = 0
        currentFrame = AnimationLibrary.clip(for: state).frameIndices[0]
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
            if playbackIndex + 1 < clip.frameIndices.count {
                playbackIndex += 1
                currentFrame = clip.frameIndices[playbackIndex]
            } else if clip.loops {
                playbackIndex = clip.loopStartFrame
                currentFrame = clip.frameIndices[playbackIndex]
            } else {
                playbackIndex = clip.frameIndices.count - 1
                currentFrame = clip.frameIndices[playbackIndex]
                elapsed = 0
                break
            }
        }
        return currentFrame
    }
}
