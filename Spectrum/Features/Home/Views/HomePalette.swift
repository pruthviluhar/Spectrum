
import SwiftUI

struct HomePalette: Identifiable, Hashable {
    let id: UUID
    var name: String
    var colors: [Color]

    init(
        id: UUID = UUID(),
        name: String,
        colors: [Color]
    ) {
        self.id = id
        self.name = name
        self.colors = colors
    }
}
