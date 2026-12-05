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
    /// When looping, keep the opening frames as a one-time entrance, then loop
    /// from this frame onward. For normal clips this is zero.
    let loopStartFrame: Int

    /// Time from the first frame to the final frame (the final frame is then held).
    var playbackDuration: TimeInterval {
        Double(max(0, frameCount - 1)) / framesPerSecond
    }

    init(
        sheet: AnimationSheet = .original,
        row: Int,
        frameCount: Int,
        framesPerSecond: Double,
        loops: Bool = true,
        loopStartFrame: Int = 0
    ) {
        self.sheet = sheet
        self.row = row
        self.frameCount = max(1, frameCount)
        self.framesPerSecond = max(0.1, framesPerSecond)
        self.loops = loops
        self.loopStartFrame = min(max(0, loopStartFrame), self.frameCount - 1)
    }
}

/// Main sheet: 4 columns x 6 rows (128px cells).
/// Interaction atlas: 8 columns x 5 rows (128px cells):
/// scruff carry, body support, fall, dizzy recovery, landing.
enum AnimationLibrary {
    static func clip(for state: CharacterState) -> AnimationClip {
        switch state {
        case .idle:        return AnimationClip(row: 0, frameCount: 4, framesPerSecond: 0.85)
        case .walk:        return AnimationClip(row: 1, frameCount: 4, framesPerSecond: 7)
        case .run, .chase: return AnimationClip(row: 2, frameCount: 4, framesPerSecond: 8)
        case .jump:        return AnimationClip(row: 3, frameCount: 4, framesPerSecond: 4.5, loops: false)
        // Frame 0 sits down, frame 1 lowers into the bed, then only the two
        // resting poses (frames 2–3) loop as a subtle breathing cycle.
        case .sleep:       return AnimationClip(row: 4, frameCount: 4, framesPerSecond: 0.75, loops: true, loopStartFrame: 2)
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
        }
    }
}
