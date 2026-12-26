import Foundation

nonisolated enum KMeans {
    typealias Pixel = SIMD3<Double>
    /// Weight farthest-first seeds by local frequency so a few edge pixels
    /// do not displace a prominent region. Lloyd iterations use the original RGB values.
    static func dominant(_ pixels: [Pixel], count: Int = 5) -> [String] {
        guard !pixels.isEmpty, count > 0 else { return [] }
        let bins = pixels.map { pixel in
            (Int(pixel.x) >> 4) * 256 + (Int(pixel.y) >> 4) * 16 + (Int(pixel.z) >> 4)
        }
        var frequency = [Int: Int]()
        for bin in bins { frequency[bin, default: 0] += 1 }
        let weights = bins.map { sqrt(Double(frequency[$0, default: 1])) }
        guard let first = weights.indices.max(by: { weights[$0] < weights[$1] }) else { return [] }
        var centers = [pixels[first]]
        func distance(_ a: Pixel, _ b: Pixel) -> Double {
            let d = a - b
            return (d * d).sum()
        }
        var distances = Array(repeating: Double.infinity, count: pixels.count)
        while centers.count < count, let last = centers.last {
            var best = 0
            for i in pixels.indices {
                distances[i] = min(distances[i], distance(pixels[i], last))
                if distances[i] * weights[i] > distances[best] * weights[best] { best = i }
            }
            guard distances[best] > 0 else { break }
            centers.append(pixels[best])
        }
        var populations = [Int]()
        for _ in 0..<20 {
            if Task.isCancelled { return [] }
            var sums = Array(repeating: Pixel.zero, count: centers.count)
            populations = Array(repeating: 0, count: centers.count)
            for pixel in pixels {
                var nearest = 0
                var minimum = Double.infinity
                for i in centers.indices {
                    let d = distance(pixel, centers[i])
                    if d < minimum {
                        minimum = d
                        nearest = i
                    }
                }
                sums[nearest] += pixel
                populations[nearest] += 1
            }
            var movement = 0.0
            for i in centers.indices where populations[i] > 0 {
                let next = sums[i] / Double(populations[i])
                movement += distance(centers[i], next)
                centers[i] = next
            }
            if movement < 0.01 { break }
        }
        return centers.indices.filter { populations[$0] > 0 }.sorted { populations[$0] > populations[$1] }.map {
            index in
            let c = centers[index]
            return [c.x, c.y, c.z].map { String(format: "%02X", Int($0.rounded())) }.joined()
        }
    }
}
