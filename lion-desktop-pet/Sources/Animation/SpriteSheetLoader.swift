import AppKit

enum SpriteSheetError: Error, LocalizedError {
    case unreadableImage
    case invalidGrid
    case invalidDimensions

    var errorDescription: String? {
        switch self {
        case .unreadableImage: return "The sprite sheet could not be opened."
        case .invalidGrid: return "Sprite sheet rows and columns must be positive."
        case .invalidDimensions: return "The sprite sheet dimensions must divide evenly into its grid."
        }
    }
}

struct SpriteSheetLoader {
    /// Crops each cell slightly inside its grid boundary. This protects
    /// against sprite generators placing stray neighboring pixels on a seam.
    /// The same inset is applied to every cell, so the animation scale stays stable.
    static func load(url: URL, columns: Int, rows: Int, edgeInset: Int = 3) throws -> [[CGImage]] {
        guard columns > 0, rows > 0 else { throw SpriteSheetError.invalidGrid }
        guard let image = NSImage(contentsOf: url),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            throw SpriteSheetError.unreadableImage
        }
        guard cgImage.width % columns == 0, cgImage.height % rows == 0 else {
            throw SpriteSheetError.invalidDimensions
        }

        let cellWidth = cgImage.width / columns
        let cellHeight = cgImage.height / rows
        let inset = max(0, edgeInset)
        guard cellWidth > inset * 2, cellHeight > inset * 2 else {
            throw SpriteSheetError.invalidDimensions
        }
        var result: [[CGImage]] = []

        for row in 0..<rows {
            var frames: [CGImage] = []
            for column in 0..<columns {
                let rect = CGRect(
                    x: column * cellWidth + inset,
                    y: row * cellHeight + inset,
                    width: cellWidth - inset * 2,
                    height: cellHeight - inset * 2
                )
                guard let frame = cgImage.cropping(to: rect) else {
                    throw SpriteSheetError.invalidDimensions
                }
                frames.append(frame)
            }
            result.append(frames)
        }
        return result
    }
}
