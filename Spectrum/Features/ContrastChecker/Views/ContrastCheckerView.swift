import SwiftUI

struct ContrastCheckerView: View {
    @State private var foreground: String
    @State private var background: String
    let colors: [String]
    init(colors: [String] = []) {
        self.colors = colors
        let first = colors.first ?? "FFFFFF"
        _foreground = State(initialValue: first)
        _background = State(
            initialValue: colors.dropFirst().first
                ?? (colors.isEmpty ? "5435BA" : (Ink(first).luminance > 0.179 ? "000000" : "FFFFFF")))
    }
    private var ratio: Double { Ink(foreground).contrast(Ink(background)) }
    var body: some View {
        StudioPage {
            VStack(spacing: 10) {
                Text("Aa").font(.system(size: 64, weight: .bold, design: .serif))
                Text("The quick brown fox").font(.body)
            }.foregroundStyle(Color(hex: foreground)).frame(maxWidth: .infinity, minHeight: 168)
                .background(Color(hex: background), in: .rect(cornerRadius: 24))
            VStack(spacing: 14) {
                choice("Foreground", $foreground)
                Divider()
                choice("Background", $background)
            }.studioCard()
            HStack {
                Text(String(format: "%.2f:1", ratio)).font(.largeTitle.bold().monospacedDigit())
                Spacer()
                Button("Swap", systemImage: "arrow.up.arrow.down") {
                    (foreground, background) = (background, foreground)
                }.buttonStyle(.bordered)
            }
            VStack(spacing: 16) {
                ForEach([false, true], id: \.self) { large in
                    Text(large ? "Large text" : "Normal text").font(.headline).frame(
                        maxWidth: .infinity, alignment: .leading)
                    HStack {
                        rating("AA", large ? 3 : 4.5)
                        rating("AAA", large ? 4.5 : 7)
                    }
                    if !large { Divider() }
                }
            }.studioCard()
            Text("Large text starts at 18 pt regular or 14 pt bold. WCAG results use the unrounded ratio.").font(
                .footnote
            ).foregroundStyle(.secondary)
        }.navigationTitle("Contrast").navigationBarTitleDisplayMode(.inline)
    }
    private func choice(_ title: String, _ value: Binding<String>) -> some View {
        VStack {
            PickInk(title: title, hex: value)
            if colors.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(Array(colors.enumerated()), id: \.offset) { _, hex in
                            Button {
                                value.wrappedValue = hex
                            } label: {
                                Circle().fill(Color(hex: hex)).frame(width: 36, height: 36).overlay(
                                    Circle().stroke(.secondary.opacity(0.4))
                                )
                                .padding(4).overlay(
                                    Circle().stroke(
                                        value.wrappedValue == hex ? Color.accentColor : .clear, lineWidth: 2))
                            }.accessibilityLabel(title + " #" + hex)
                        }
                    }.padding(2)
                }
            }
        }
    }
    private func rating(_ level: String, _ minimum: Double) -> some View {
        let pass = ratio >= minimum
        return VStack {
            Label(
                level + (pass ? " Pass" : " Fail"),
                systemImage: pass ? "checkmark.circle.fill" : "xmark.circle.fill"
            ).font(.subheadline.bold())
            Text(String(format: "%g:1", minimum)).font(.caption)
        }.frame(maxWidth: .infinity).padding(.vertical, 10)
            .background((pass ? Color.green : Color.red).opacity(0.15), in: .rect(cornerRadius: 12))
    }
}
