import Foundation

nonisolated enum PaletteFormat: String, CaseIterable {
    case css = "CSS"
    case swift = "SwiftUI"
    case android = "Android XML"
    case json = "JSON"
    case png = "PNG"
    var suffix: String {
        switch self {
        case .css: return "css"
        case .swift: return "swift"
        case .android: return "xml"
        case .json: return "json"
        case .png: return "png"
        }
    }
    func code(name: String, colors: [String]) throws -> String {
        let values = colors.map { Ink($0) }
        switch self {
        case .css:
            let lines = values.enumerated().map { "  --color-\($0.offset+1): #\($0.element.hex);" }
            return ":root {\n" + lines.joined(separator: "\n") + "\n}"
        case .swift:
            let lines = values.enumerated().map { i, ink in
                let c = ink.bytes
                return
                    "    static let swatch\(i+1) = Color(.sRGB, red: \(c[0]).0/255, green: \(c[1]).0/255, blue: \(c[2]).0/255, opacity: 1)"
            }
            return "import SwiftUI\n\nextension Color {\n" + lines.joined(separator: "\n") + "\n}"
        case .android:
            let lines = values.enumerated().map {
                "    <color name=\"swatch_\($0.offset+1)\">#\($0.element.hex)</color>"
            }
            return "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<resources>\n" + lines.joined(separator: "\n")
                + "\n</resources>"
        case .json:
            let data = try JSONSerialization.data(
                withJSONObject: ["name": name, "colors": values.map { "#" + $0.hex }] as [String: Any],
                options: [.prettyPrinted, .sortedKeys])
            return String(decoding: data, as: UTF8.self)
        case .png: throw CocoaError(.fileWriteUnsupportedScheme)
        }
    }
}
