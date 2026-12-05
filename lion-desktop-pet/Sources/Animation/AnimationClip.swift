import Foundation

struct AnimationClip {
    let row: Int
    let frameCount: Int
    let framesPerSecond: Double
    let loops: Bool

    init(row: Int, frameCount: Int, framesPerSecond: Double, loops: Bool = true) {
        self.row = row
        self.frameCount = max(1, frameCount)
        self.framesPerSecond = max(0.1, framesPerSecond)
        self.loops = loops
    }
}

/// Maps logical character states to rows in the currently available 4x6 sheet.
/// Future animation sheets can register independent clips without changing the state machine.
enum AnimationLibrary {
    static func clip(for state: CharacterState) -> AnimationClip {
        switch state {
        case .idle:  return AnimationClip(row: 0, frameCount: 4, framesPerSecond: 4)
        case .walk:  return AnimationClip(row: 1, frameCount: 4, framesPerSecond: 8)
        case .run:   return AnimationClip(row: 2, frameCount: 4, framesPerSecond: 12)
        case .chase: return AnimationClip(row: 2, frameCount: 4, framesPerSecond: 12)
        case .jump:  return AnimationClip(row: 3, frameCount: 4, framesPerSecond: 8, loops: false)
        case .sleep: return AnimationClip(row: 4, frameCount: 4, framesPerSecond: 2, loops: false)
        case .happy: return AnimationClip(row: 5, frameCount: 4, framesPerSecond: 8)
        }
    }
}
