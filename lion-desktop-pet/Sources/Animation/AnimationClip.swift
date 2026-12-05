import Foundation

enum AnimationSheet {
    case original
    case interactions
    case emotions
}

struct AnimationClip {
    let sheet: AnimationSheet
    let row: Int
    let frameCount: Int
    let framesPerSecond: Double
    let loops: Bool

    init(sheet: AnimationSheet = .original, row: Int, frameCount: Int, framesPerSecond: Double, loops: Bool = true) {
        self.sheet = sheet
        self.row = row
        self.frameCount = max(1, frameCount)
        self.framesPerSecond = max(0.1, framesPerSecond)
        self.loops = loops
    }
}

/// Original sheet: 4 columns x 6 rows.
/// Interaction atlas: 8 columns x 5 rows, 40px frames, in this exact order:
/// scruff carry, body grab, fall, dizzy, landing.
enum AnimationLibrary {
    static func clip(for state: CharacterState) -> AnimationClip {
        switch state {
        case .idle:       return AnimationClip(row: 0, frameCount: 4, framesPerSecond: 4)
        case .walk:       return AnimationClip(row: 1, frameCount: 4, framesPerSecond: 8)
        case .run, .chase: return AnimationClip(row: 2, frameCount: 4, framesPerSecond: 12)
        case .jump:       return AnimationClip(row: 3, frameCount: 4, framesPerSecond: 8, loops: false)
        case .sleep:      return AnimationClip(row: 4, frameCount: 4, framesPerSecond: 2, loops: false)
        case .happy:      return AnimationClip(row: 5, frameCount: 4, framesPerSecond: 8)
        case .scruffCarry: return AnimationClip(sheet: .interactions, row: 0, frameCount: 8, framesPerSecond: 10)
        case .bodyGrab:    return AnimationClip(sheet: .interactions, row: 1, frameCount: 8, framesPerSecond: 10)
        case .fall:        return AnimationClip(sheet: .interactions, row: 2, frameCount: 8, framesPerSecond: 12)
        case .dizzy:       return AnimationClip(sheet: .interactions, row: 3, frameCount: 8, framesPerSecond: 6, loops: false)
        case .land:        return AnimationClip(sheet: .interactions, row: 4, frameCount: 8, framesPerSecond: 12, loops: false)
        case .curious:     return AnimationClip(sheet: .emotions, row: 0, frameCount: 8, framesPerSecond: 6)
        case .excited:     return AnimationClip(sheet: .emotions, row: 1, frameCount: 8, framesPerSecond: 10)
        case .pouty:       return AnimationClip(sheet: .emotions, row: 2, frameCount: 8, framesPerSecond: 5)
        case .startled:    return AnimationClip(sheet: .emotions, row: 3, frameCount: 8, framesPerSecond: 8, loops: false)
        }
    }
}
