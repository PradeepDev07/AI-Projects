import Foundation

enum AnimationSheet {
    case original
    case interactions
    case emotions
    case rewards
}

struct AnimationClip {
    let sheet: AnimationSheet
    let row: Int
    let frameCount: Int
    let framesPerSecond: Double
    let loops: Bool
    /// Actual sprite-cell indices in playback order. This supports reverse
    /// transitions such as waking up from the sleeping pose.
    let frameIndices: [Int]
    /// Loop target is an index into frameIndices, not the atlas row.
    let loopStartFrame: Int

    var playbackDuration: TimeInterval {
        Double(max(0, frameIndices.count - 1)) / framesPerSecond
    }

    init(
        sheet: AnimationSheet = .original,
        row: Int,
        frameCount: Int,
        framesPerSecond: Double,
        loops: Bool = true,
        loopStartFrame: Int = 0,
        frameIndices: [Int]? = nil
    ) {
        self.sheet = sheet
        let validFrameCount = max(1, frameCount)
        self.row = row
        self.frameCount = validFrameCount
        self.framesPerSecond = max(0.1, framesPerSecond)
        self.loops = loops
        let validSequence = (frameIndices ?? Array(0..<validFrameCount))
            .filter { $0 >= 0 && $0 < validFrameCount }
        self.frameIndices = validSequence.isEmpty ? [0] : validSequence
        self.loopStartFrame = min(max(0, loopStartFrame), self.frameIndices.count - 1)
    }
}

/// Main sheet: 4 columns x 6 rows (128px cells).
/// Interaction atlas: 8 columns x 5 rows (128px cells):
/// scruff carry, body support, fall, dizzy recovery, landing.
enum AnimationLibrary {
    static func clip(for state: CharacterState, hasRewardsAtlas: Bool = true) -> AnimationClip {
        switch state {
        case .idle:        return AnimationClip(row: 0, frameCount: 4, framesPerSecond: 0.85)
        case .walk:        return AnimationClip(row: 1, frameCount: 4, framesPerSecond: 7)
        case .run, .chase: return AnimationClip(row: 2, frameCount: 4, framesPerSecond: 8)
        case .jump:        return AnimationClip(row: 3, frameCount: 4, framesPerSecond: 4.5, loops: false)
        // Frame 0 sits down, frame 1 lowers into the bed, then only the two
        // resting poses (frames 2–3) loop as a subtle breathing cycle.
        case .sleep:       return AnimationClip(row: 4, frameCount: 4, framesPerSecond: 0.75, loops: true, loopStartFrame: 2)
        // Reverse the sleep row once for a soft wake-up gesture.
        case .wake:        return AnimationClip(row: 4, frameCount: 4, framesPerSecond: 3, loops: false, frameIndices: [3, 2, 1, 0])
        case .happy:       return AnimationClip(row: 5, frameCount: 4, framesPerSecond: 6, loops: false)
        case .scruffCarry: return AnimationClip(sheet: .interactions, row: 0, frameCount: 8, framesPerSecond: 8, loops: false)
        case .bodyGrab:    return AnimationClip(sheet: .interactions, row: 1, frameCount: 8, framesPerSecond: 8, loops: false)
        // Falling is a one-shot tumble. Hold the final pre-impact pose until
        // physics reaches the floor instead of snapping back to frame zero.
        case .fall:        return AnimationClip(sheet: .interactions, row: 2, frameCount: 8, framesPerSecond: 9, loops: false)
        case .dizzy:       return AnimationClip(sheet: .interactions, row: 3, frameCount: 8, framesPerSecond: 7, loops: false)
        case .land:        return AnimationClip(sheet: .interactions, row: 4, frameCount: 8, framesPerSecond: 10, loops: false)
        case .windowWalk:  return AnimationClip(row: 1, frameCount: 4, framesPerSecond: 6)
        case .windowHop:   return AnimationClip(row: 3, frameCount: 4, framesPerSecond: 5, loops: false)
        case .perch:       return AnimationClip(row: 0, frameCount: 4, framesPerSecond: 0.85)
        // Punctuation/attention marks are a one-time reaction, not an idle loop.
        case .curious:     return AnimationClip(sheet: .emotions, row: 0, frameCount: 8, framesPerSecond: 5, loops: false)
        case .excited:     return AnimationClip(sheet: .emotions, row: 1, frameCount: 8, framesPerSecond: 6, loops: false)
        case .pouty:       return AnimationClip(sheet: .emotions, row: 2, frameCount: 8, framesPerSecond: 4, loops: false)
        case .startled:    return AnimationClip(sheet: .emotions, row: 3, frameCount: 8, framesPerSecond: 6, loops: false)
        // Optional reward atlas rows: eat, gold gift, level-up, heart burst.
        // Before the new artwork is installed, use the existing excited reaction.
        case .eat, .goldGift, .levelUp, .heartBurst:
            if hasRewardsAtlas {
                let row: Int
                switch state {
                case .eat: row = 0
                case .goldGift: row = 1
                case .levelUp: row = 2
                case .heartBurst: row = 3
                default: row = 0
                }
                return AnimationClip(sheet: .rewards, row: row, frameCount: 8, framesPerSecond: 7, loops: false)
            }
            return AnimationClip(sheet: .emotions, row: 1, frameCount: 8, framesPerSecond: 6, loops: false)
        }
    }
}
