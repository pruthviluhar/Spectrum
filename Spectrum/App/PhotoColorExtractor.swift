import ImageIO
import UIKit

nonisolated enum PhotoColorExtractor {
    static func thumbnail(_ data: Data) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true, kCGImageSourceThumbnailMaxPixelSize: 1200,
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    static func extract(_ image: CGImage) -> [String] {
        let width = 96
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
            let ctx = CGContext(
                data: nil, width: width, height: width, bitsPerComponent: 8, bytesPerRow: 4 * width, space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue),
            let data = ctx.data
        else { return [] }
        ctx.interpolationQuality = .medium
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: width))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        var pixels = [KMeans.Pixel]()
        for offset in stride(from: 0, to: width * width * 4, by: 4) {
            let alpha = Double(bytes[offset + 3])
            guard alpha > 32 else { continue }
            let rgb = KMeans.Pixel(Double(bytes[offset]), Double(bytes[offset + 1]), Double(bytes[offset + 2]))
            pixels.append(rgb * (255 / alpha))
        }
        return KMeans.dominant(pixels)
    }
}
