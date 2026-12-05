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
    static func load(url: URL, columns: Int, rows: Int) throws -> [[CGImage]] {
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
        var result: [[CGImage]] = []

        for row in 0..<rows {
            var frames: [CGImage] = []
            for column in 0..<columns {
                let rect = CGRect(
                    x: column * cellWidth,
                    y: row * cellHeight,
                    width: cellWidth,
                    height: cellHeight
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
