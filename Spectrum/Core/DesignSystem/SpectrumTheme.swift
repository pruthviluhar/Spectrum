
import SwiftUI

enum SpectrumTheme {
    static let accent = Color(hex: "7667F5")
    static let accentLight = Color(hex: "A99FFF")

    static let background = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.035, green: 0.055, blue: 0.10, alpha: 1)
                : UIColor(red: 0.965, green: 0.970, blue: 0.985, alpha: 1)
        }
    )

    static let surface = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.075, green: 0.095, blue: 0.15, alpha: 1)
                : UIColor.white
        }
    )

    static let elevatedSurface = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.105, green: 0.125, blue: 0.19, alpha: 1)
                : UIColor(red: 0.93, green: 0.935, blue: 0.96, alpha: 1)
        }
    )

    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let separator = Color(uiColor: .separator)
}
