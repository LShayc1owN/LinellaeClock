import Foundation
import ImageIO
import PaletteColor

enum PhotoSeed {
    enum Error: Swift.Error { case unreadable }

    @concurrent
    static func extract(from data: Data) async throws -> MonetSeed {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 112
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { throw Error.unreadable }

        // Keep transparent margins out of the population scored by Monet.
        let count = image.width * image.height
        var rgba = [UInt8](repeating: 0, count: count * 4)
        try rgba.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                          bitsPerComponent: 8, bytesPerRow: image.width * 4, space: space,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
                throw Error.unreadable
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        var pixels = [UInt32]()
        pixels.reserveCapacity(count)
        for offset in stride(from: 0, to: rgba.count, by: 4) {
            let alpha = UInt32(rgba[offset + 3])
            guard alpha >= 128 else { continue }
            func channel(_ index: Int) -> UInt32 {
                min(255, (UInt32(rgba[offset + index]) * 255 + alpha / 2) / alpha)
            }
            pixels.append(channel(0) << 16 | channel(1) << 8 | channel(2))
        }
        guard !pixels.isEmpty else { throw Error.unreadable }
        try Task.checkCancellation()
        return MonetSeed(rgb: MediaArtworkScheme.seedColor(pixels: pixels).rgb)
    }
}
