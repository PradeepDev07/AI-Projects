import Foundation

enum CharacterState: String, CaseIterable {
    case idle, walk, run, jump, sleep, happy, chase, curious, excited, pouty, startled
    case scruffCarry, bodyGrab, fall, dizzy, land
    case windowWalk, windowHop, perch, wake
    case eat, goldGift, levelUp, heartBurst
}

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
