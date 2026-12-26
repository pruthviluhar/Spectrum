
import SwiftUI

// MARK: - Spectrum Colors

enum SpectrumColors {

    // MARK: Backgrounds

    static let background = Color(uiColor: .systemBackground)
    static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
    static let card = Color(uiColor: .tertiarySystemBackground)

    // MARK: Accent Colors

    static let accent = Color(hex: "8B7CFF")
    static let accentBlue = Color(hex: "3B82F6")
    static let accentPink = Color(hex: "EC4899")
    static let accentGreen = Color(hex: "10B981")
    static let accentOrange = Color(hex: "F59E0B")

    // MARK: Text Colors

    static let primaryText = Color.primary
    static let secondaryText = Color.secondary

    // MARK: Border

    static let border = Color.primary.opacity(0.10)

    // MARK: Gradient

    static let gradient = LinearGradient(
        colors: [
            Color(hex: "A99BFF"),
            Color(hex: "8B7CFF"),
            Color(hex: "7060E8")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Shared HEX Color Initializer

extension Color {

    init(hex: String) {
        let cleaned = hex
            .trimmingCharacters(
                in: CharacterSet.alphanumerics.inverted
            )
            .uppercased()

        let normalized: String

        if cleaned.count == 3 {
            normalized = cleaned
                .map { "\($0)\($0)" }
                .joined()
        } else {
            normalized = cleaned
        }

        let value = UInt64(normalized, radix: 16) ?? 0

        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255.0,
            green: Double((value >> 8) & 0xFF) / 255.0,
            blue: Double(value & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}
