import Foundation

/// Opaque sRGB. All storage and interchange uses six uppercase digits.
nonisolated struct Ink: Equatable, Sendable {
    let r: Double, g: Double, b: Double

    static func normalized(_ input: String) -> String? {
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.first == "#" { text.removeFirst() }
        guard text.utf8.count == 6, UInt32(text, radix: 16) != nil, text.allSatisfy(\.isHexDigit) else {
            return nil
        }
        return text.uppercased()
    }

    init(_ hex: String) {
        let bits = UInt32(Self.normalized(hex) ?? "000000", radix: 16) ?? 0
        r = Double(bits >> 16) / 255
        g = Double((bits >> 8) & 255) / 255
        b = Double(bits & 255) / 255
    }

    init(hue: Double, saturation: Double, brightness: Double) {
        let h = (hue - floor(hue)) * 6
        func channel(_ n: Double) -> Double {
            let k = (n + h).truncatingRemainder(dividingBy: 6)
            return brightness * (1 - saturation * max(0, min(k, 4 - k, 1)))
        }
        r = channel(5)
        g = channel(3)
        b = channel(1)
    }

    var bytes: [Int] { [r, g, b].map { Int((255 * min(1, max(0, $0))).rounded()) } }
    var hex: String { bytes.map { String(format: "%02X", $0) }.joined() }

    var hsb: (h: Double, s: Double, v: Double) {
        let v = max(r, g, b)
        let d = v - min(r, g, b)
        guard d > 0 else { return (0, 0, v) }
        let h = v == r ? (g - b) / d : (v == g ? 2 + (b - r) / d : 4 + (r - g) / d)
        return ((h + 6).truncatingRemainder(dividingBy: 6) / 6, d / v, v)
    }

    var luminance: Double {
        func linear(_ x: Double) -> Double { x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    func contrast(_ other: Ink) -> Double {
        let a = luminance
        let b = other.luminance
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    var name: String {
        let (h, s, v) = hsb
        if v < 0.09 { return "Black" }
        if s < 0.07 { return v > 0.95 ? "White" : "Gray" }
        let family = [
            "Red", "Orange", "Yellow", "Lime", "Green", "Mint", "Cyan", "Azure", "Blue", "Violet", "Magenta",
            "Rose",
        ][Int((h * 12).rounded()) % 12]
        return (v < 0.5 ? "Dark " : s < 0.4 ? "Soft " : "") + family
    }

    func formatted(_ format: String) -> String {
        let (h, s, v) = hsb
        let degrees = Int((h * 360).rounded()) % 360
        func percent(_ x: Double) -> String { "\(Int((x*100).rounded()))%" }
        switch format {
        case "RGB": return "rgb(" + bytes.map(String.init).joined(separator: ", ") + ")"
        case "HSB": return "\(degrees)°, \(percent(s)), \(percent(v))"
        case "HSL":
            let l = v * (1 - s / 2)
            let sat = l == 0 || l == 1 ? 0 : (v - l) / min(l, 1 - l)
            return "hsl(\(degrees), \(percent(sat)), \(percent(l)))"
        default: return "#" + hex
        }
    }
}

nonisolated enum Harmony: String, CaseIterable {
    case complementary = "Complementary"
    case analogous = "Analogous"
    case triadic = "Triadic"
    case split = "Split-complementary"
    case tetradic = "Tetradic"
    case mono = "Monochromatic"

    func colors(_ base: Ink) -> [String] {
        let (h, s, v) = base.hsb
        let angles: [Double]
        switch self {
        case .complementary: angles = [0, 180]
        case .analogous: angles = [0, -30, 30]
        case .triadic: angles = [0, 120, 240]
        case .split: angles = [0, 150, 210]
        case .tetradic: angles = [0, 60, 180, 240]
        case .mono:
            return [base.hex]
                + [0.25, 0.5, 0.75, 1].map { Ink(hue: h, saturation: s, brightness: $0).hex }.filter {
                    $0 != base.hex
                }
        }
        return angles.map { Ink(hue: h + $0 / 360, saturation: s, brightness: v).hex }
    }
}
