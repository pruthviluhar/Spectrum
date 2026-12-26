import SwiftUI

struct ColorDetailView: View {
    let hex: String
    private var p3: String? {
        guard let space = CGColorSpace(name: CGColorSpace.displayP3),
            let rgb = UIColor(Color(hex: hex)).cgColor.converted(
                to: space, intent: .relativeColorimetric, options: nil)?.components,
            rgb.count >= 3
        else { return nil }
        return "color(display-p3 "
            + rgb.prefix(3).map { String(format: "%.5f", Double($0)) }.joined(separator: " ") + ")"
    }
    var body: some View {
        StudioPage {
            Swatches(colors: [hex], height: 186)
            VStack(spacing: 10) {
                ForEach(["HEX", "RGB", "HSB", "HSL", "Display P3"], id: \.self) { format in
                    let code = format == "Display P3" ? p3 : Ink(hex).formatted(format)
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(format).font(.caption.bold()).foregroundStyle(.secondary)
                            Text(code ?? "Unavailable").font(.body.monospaced()).textSelection(.enabled)
                        }
                        Spacer()
                        if let code { CopyValue(value: code) }
                    }
                    if format != "Display P3" { Divider() }
                }
            }.studioCard()
            NavigationLink {
                HarmonyGeneratorView(hex: hex)
            } label: {
                Label("Generate harmonies", systemImage: "circle.hexagongrid.fill").studioCard()
            }
            NavigationLink {
                ContrastCheckerView(colors: [hex])
            } label: {
                Label("Check contrast", systemImage: "circle.lefthalf.filled").studioCard()
            }
        }.navigationTitle(Ink(hex).name).navigationBarTitleDisplayMode(.inline)
    }
}

struct PickInk: View {
    let title: String
    @Binding var hex: String
    @State private var picker = false
    var body: some View {
        Button {
            picker = true
        } label: {
            HStack {
                Swatches(colors: [hex], height: 44).frame(width: 44)
                Text(title).font(.subheadline.bold())
                Spacer()
                Text("#" + hex).font(.subheadline.monospaced())
                Image(systemName: "slider.horizontal.3").foregroundStyle(.tint)
            }
        }.buttonStyle(.plain)
            .sheet(isPresented: $picker) { NavigationStack { ColorMixer(hex: hex) { hex = $0 } } }
    }
}
