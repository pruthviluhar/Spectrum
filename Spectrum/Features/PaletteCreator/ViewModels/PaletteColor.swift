
import SwiftUI

struct PaletteColor: Identifiable, Hashable {

    let id: UUID
    var hex: String

    init(
        id: UUID = UUID(),
        hex: String
    ) {
        self.id = id
        self.hex = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .uppercased()
    }

    var color: Color {
        Color(hex: hex)
    }
}
