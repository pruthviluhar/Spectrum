import SwiftData
import SwiftUI

extension View {
    func studioCard(_ inset: CGFloat = 16) -> some View {
        padding(inset).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 22))
            .overlay { RoundedRectangle(cornerRadius: 22).stroke(.primary.opacity(0.055)) }
    }
    func studioAction() -> some View {
        font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
    }
}

struct StudioPage<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22, content: content)
                .frame(maxWidth: 780).padding(20).padding(.bottom, 30).frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .scrollDismissesKeyboard(.interactively)
    }
}

struct Swatches: View {
    let colors: [String]
    var height: CGFloat = 92
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, hex in Color(hex: hex) }
        }
        .frame(height: height).clipShape(.rect(cornerRadius: 16))
        .overlay { RoundedRectangle(cornerRadius: 16).stroke(.primary.opacity(0.08)) }
        .accessibilityElement().accessibilityLabel(colors.map { Ink($0).name }.joined(separator: ", "))
    }
}

struct CopyValue: View {
    let value: String
    var title: String? = nil
    @State private var copied = false
    @AppStorage("spectrumHapticsEnabled") private var haptics = true
    var body: some View {
        Button {
            UIPasteboard.general.string = value
            copied = true
        } label: {
            HStack {
                if let title { Text(copied ? "Copied" : title) }
                Image(systemName: copied ? "checkmark" : "doc.on.doc").contentTransition(.symbolEffect(.replace))
            }.frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel(copied ? "Copied" : "Copy " + (title ?? value))
        .sensoryFeedback(.success, trigger: copied) { _, new in haptics && new }
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(1.4))
            if !Task.isCancelled { copied = false }
        }
    }
}

struct ColorRow: View {
    let hex: String
    @AppStorage("spectrumColorFormat") private var format = "HEX"
    @AppStorage("spectrumShowHex") private var showHex = true
    @AppStorage("spectrumShowColorNames") private var names = true
    var body: some View {
        let ink = Ink(hex)
        HStack {
            NavigationLink {
                ColorDetailView(hex: hex)
            } label: {
                HStack(spacing: 12) {
                    Swatches(colors: [hex], height: 54).frame(width: 54)
                    VStack(alignment: .leading, spacing: 4) {
                        if names { Text(ink.name).font(.headline) }
                        Text(ink.formatted(!showHex && format == "HEX" ? "RGB" : format))
                            .font(.subheadline.monospaced()).foregroundStyle(.secondary)
                        if showHex && format != "HEX" { Text("#" + hex).font(.caption.monospaced()) }
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                }.contentShape(Rectangle())
            }.buttonStyle(.plain)
            CopyValue(value: ink.formatted(format))
        }
    }
}

struct ToolTile<Destination: View>: View {
    let title: String
    let symbol: String
    let tint: String
    @ViewBuilder var destination: () -> Destination
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: symbol).font(.title3.bold()).foregroundStyle(Color(hex: tint))
                        .frame(width: 42, height: 42).background(
                            Color(hex: tint).opacity(0.13), in: .rect(cornerRadius: 13))
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.caption.bold()).foregroundStyle(.secondary)
                }
                Text(title).font(.headline).minimumScaleFactor(0.8)
            }.studioCard()
        }.buttonStyle(.plain)
    }
}

struct ToolGrid: View {
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
            ToolTile(title: "From photo", symbol: "photo.on.rectangle.angled", tint: "0D9888") {
                PhotoExtractionView()
            }
            ToolTile(title: "Contrast", symbol: "circle.lefthalf.filled", tint: "7964EC") { ContrastCheckerView() }
            ToolTile(title: "Harmonies", symbol: "circle.hexagongrid.fill", tint: "D54D83") {
                HarmonyGeneratorView()
            }
            ToolTile(title: "Gradients", symbol: "rectangle.righthalf.inset.filled", tint: "387CE8") {
                GradientGeneratorView()
            }
        }
    }
}
