import SwiftUI

enum SpectrumAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    // The window and both controls use one device preference across account changes.
    static let preferences: UserDefaults = {
        if ProcessInfo.processInfo.arguments.contains("-spectrumUITesting"),
            let isolated = UserDefaults(suiteName: "Spectrum.UIAutomation")
        {
            return isolated
        }
        return .standard
    }()

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var icon: String {
        switch self {
        case .system: return "iphone"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
}
