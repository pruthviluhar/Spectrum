import SwiftUI

struct GradientGeneratorView: View {
    @State private var start = "3682F6"
    @State private var end = "9B5CFF"
    @State private var angle = 135.0
    private let presets = [
        ("Ocean", "3682F6", "20C6D7"), ("Sunset", "FF7A59", "FFCB70"), ("Orchid", "9B5CFF", "F18AFF"),
        ("Forest", "11998E", "38EF7D"), ("Rose", "FF5F8F", "FF9A8B"), ("Night", "141E30", "536976"),
    ]

    // CSS angles increase clockwise from vertical. Project the corners onto the
    // gradient line to give the SwiftUI square the same endpoints as CSS.
    private func point(_ sign: Double) -> UnitPoint {
        let radians = angle * .pi / 180
        let x = sin(radians)
        let y = -cos(radians)
        let half = (abs(x) + abs(y)) * sign / 2
        return UnitPoint(x: 0.5 + x * half, y: 0.5 + y * half)
    }

    private var code: String {
        func color(_ hex: String) -> String {
            let c = Ink(hex).bytes
            return "Color(.sRGB, red: \(c[0]).0/255, green: \(c[1]).0/255, blue: \(c[2]).0/255, opacity: 1)"
        }
        let a = point(-1)
        let b = point(1)
        return """
            LinearGradient(
                colors: [\(color(start)), \(color(end))],
                startPoint: UnitPoint(x: \(a.x), y: \(a.y)),
                endPoint: UnitPoint(x: \(b.x), y: \(b.y))
            )
            """
    }

    var body: some View {
        StudioPage {
            LinearGradient(
                colors: [Color(hex: start), Color(hex: end)], startPoint: point(-1), endPoint: point(1)
            )
            .aspectRatio(1, contentMode: .fit).frame(maxWidth: 380).clipShape(.rect(cornerRadius: 28)).frame(
                maxWidth: .infinity)
            VStack(spacing: 14) {
                PickInk(title: "Start", hex: $start)
                PickInk(title: "End", hex: $end)
                HStack {
                    Text("\(Int(angle))°").monospacedDigit()
                    Slider(value: $angle, in: 0...359, step: 1).accessibilityLabel("Angle")
                    Button("Swap", systemImage: "arrow.up.arrow.down") { (start, end) = (end, start) }.labelStyle(
                        .iconOnly
                    ).buttonStyle(.bordered)
                }
            }.studioCard()
            HStack {
                CopyValue(value: code, title: "SwiftUI")
                Spacer()
                CopyValue(
                    value: "background: linear-gradient(\(Int(angle))deg, #\(start), #\(end));", title: "CSS")
            }.studioCard()
            Text("Presets").font(.title2.bold())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))]) {
                ForEach(presets, id: \.0) { name, a, b in
                    Button {
                        start = a
                        end = b
                    } label: {
                        VStack(alignment: .leading) {
                            LinearGradient(
                                colors: [Color(hex: a), Color(hex: b)], startPoint: .leading, endPoint: .trailing
                            ).frame(height: 62).clipShape(.rect(cornerRadius: 14))
                            Text(name).font(.subheadline.bold())
                        }.studioCard(10)
                    }.buttonStyle(.plain)
                }
            }
        }.navigationTitle("Gradients").navigationBarTitleDisplayMode(.inline)
    }
}
