import Foundation

/// Runtime states supported by the current sprite sheet.
/// New interaction states will be added as their animation assets are introduced.
enum CharacterState: String, CaseIterable {
    case idle
    case walk
    case run
    case jump
    case sleep
    case happy
    case chase
}

/// Owns state transitions and state-duration timing.
/// Animation playback is deliberately handled by SpriteAnimator.
final class CharacterStateMachine {
    private(set) var current: CharacterState = .idle
    private(set) var timeRemaining: TimeInterval = 2.0

    @discardableResult
    func transition(to next: CharacterState, duration: TimeInterval? = nil) -> Bool {
        guard next != current else {
            if let duration { timeRemaining = max(0, duration) }
            return false
        }

        current = next
        timeRemaining = max(0, duration ?? 0)
        return true
    }

    /// Returns true when a timed state expires.
    @discardableResult
    func advance(by deltaTime: TimeInterval) -> Bool {
        guard timeRemaining > 0 else { return false }
        timeRemaining = max(0, timeRemaining - max(0, deltaTime))
        return timeRemaining == 0
    }

    func setDuration(_ duration: TimeInterval) {
        timeRemaining = max(0, duration)
    }
}
