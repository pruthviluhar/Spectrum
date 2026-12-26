import Foundation
import SwiftData

@Model
final class SpectrumPalette {
    var id: UUID
    var name: String
    var colors: [String]
    var category: String
    var tagList: String = ""

    var tags: [String] { tagList.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }

    func matches(_ text: String) -> Bool {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return true }
        let term = query.hasPrefix("#") ? String(query.dropFirst()) : query
        return ([name, category] + colors + tags).contains { $0.localizedCaseInsensitiveContains(term) }
    }
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        name: String = "My New Palette",
        colors: [String] = [
            "6366F1",
            "818CF8",
            "A5B4FC",
        ],
        category: String = "Personal",
        isFavorite: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.colors = colors
        self.category = category
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
