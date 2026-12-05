import AppKit

@main
struct SpriteSheetLoaderTests {
    static func main() throws {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: 16,
            pixelsHigh: 8,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            fatalError("Could not create synthetic sprite sheet")
        }

        let red = NSColor(calibratedRed: 1, green: 0, blue: 0, alpha: 1)
        let blue = NSColor(calibratedRed: 0, green: 0, blue: 1, alpha: 1)

        // Fill the sheet red and place blue noise directly on the first cell's
        // outer border. A safe inset must remove this border noise.
        for y in 0..<8 {
            for x in 0..<16 {
                bitmap.setColor(red, atX: x, y: y)
            }
        }
        for y in 0..<8 {
            bitmap.setColor(blue, atX: 0, y: y)
            bitmap.setColor(blue, atX: 1, y: y)
        }

        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            fatalError("Could not encode synthetic sprite sheet")
        }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("lionpet-sprite-loader-test-\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: url) }
        try png.write(to: url)

        let frames = try SpriteSheetLoader.load(url: url, columns: 2, rows: 1, edgeInset: 2)
        precondition(frames.count == 1 && frames[0].count == 2,
                     "Loader must return the requested grid")
        precondition(frames[0][0].width == 4 && frames[0][0].height == 4,
                     "Inset crop must remove the same edge margin from every cell")

        let firstFrame = NSBitmapImageRep(cgImage: frames[0][0])
        guard let sampled = firstFrame.colorAt(x: 0, y: 2)?.usingColorSpace(.deviceRGB) else {
            fatalError("Could not sample the cropped sprite frame")
        }
        precondition(sampled.redComponent > 0.8 && sampled.blueComponent < 0.2,
                     "Border fragments must not leak into the cropped frame")

        print("LionPet sprite-sheet edge-cropping tests passed.")
    }
}
