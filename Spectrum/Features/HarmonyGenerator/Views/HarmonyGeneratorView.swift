import SwiftUI

struct HarmonyGeneratorView: View {
    @State private var base: String
    @State private var mode = Harmony.analogous
    init(hex: String = "7046EA") { _base = State(initialValue: hex) }
    private var colors: [String] { mode.colors(Ink(base)) }
    var body: some View {
        StudioPage {
            Swatches(colors: colors, height: 165)
            PickInk(title: "Base color", hex: $base).studioCard()
            VStack(spacing: 4) {
                ForEach(Harmony.allCases, id: \.self) { option in
                    Button {
                        mode = option
                    } label: {
                        HStack {
                            Image(systemName: mode == option ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(mode == option ? Color.accentColor : .secondary)
                            Text(option.rawValue).font(.subheadline.bold())
                            Spacer()
                            Swatches(colors: option.colors(Ink(base)), height: 22).frame(width: 65)
                        }.frame(minHeight: 44).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(mode == option ? .isSelected : [])
                }
            }.studioCard()
            if Set(colors).count < colors.count {
                Text("Increase saturation and brightness to see distinct hues.").foregroundStyle(.secondary)
            } else {
                VStack(spacing: 12) { ForEach(colors, id: \.self) { ColorRow(hex: $0) } }.studioCard()
                NavigationLink {
                    PaletteCreatorView(name: mode.rawValue, colors: colors)
                } label: {
                    Label("Use palette", systemImage: "plus").studioAction()
                }.buttonStyle(.borderedProminent).tint(Color(hex: "6041CE"))
                CopyValue(value: colors.map { "#" + $0 }.joined(separator: "\n"), title: "Copy colors")
            }
        }.navigationTitle("Harmonies").navigationBarTitleDisplayMode(.inline)
    }
}
