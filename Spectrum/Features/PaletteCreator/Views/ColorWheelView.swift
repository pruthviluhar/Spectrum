import SwiftUI

struct ColorWheelView: View {
    @Binding var hue: Double
    @Binding var saturation: Double
    let brightness: Double
    var body: some View {
        GeometryReader { geometry in
            let radius = min(geometry.size.width, geometry.size.height) / 2
            let angle = hue * 2 * Double.pi
            let tones = (0...72).map { Color(hue: Double($0) / 72, saturation: 1, brightness: 1) }
            ZStack {
                Circle().fill(AngularGradient(colors: tones, center: .center))
                Circle().fill(
                    RadialGradient(
                        colors: [.white, .white.opacity(0)], center: .center, startRadius: 0, endRadius: radius))
                Circle().fill(.black.opacity(1 - brightness))
                Circle().stroke(.white, lineWidth: 4).frame(width: 24, height: 24).shadow(radius: 2)
                    .offset(x: cos(angle) * saturation * radius, y: sin(angle) * saturation * radius)
            }.contentShape(Circle()).gesture(
                DragGesture(minimumDistance: 0).onChanged { value in
                    let x = value.location.x - radius
                    let y = value.location.y - radius
                    hue = (atan2(y, x) / (2 * .pi) + 1).truncatingRemainder(dividingBy: 1)
                    saturation = min(1, hypot(x, y) / radius)
                })
        }.aspectRatio(1, contentMode: .fit).frame(maxWidth: 240).accessibilityHidden(true)
    }
}

struct ColorMixer: View {
    @Environment(\.dismiss) private var dismiss
    @State private var h: Double
    @State private var s: Double
    @State private var v: Double
    @State private var input: String
    let excluded: [String]
    let apply: ((String) -> Void)?
    init(hex: String = "7653EC", excluded: [String] = [], apply: ((String) -> Void)? = nil) {
        let values = Ink(hex).hsb
        _h = State(initialValue: values.h)
        _s = State(initialValue: values.s)
        _v = State(initialValue: values.v)
        _input = State(initialValue: hex)
        self.excluded = excluded
        self.apply = apply
    }
    private var result: String { Ink(hue: h, saturation: s, brightness: v).hex }
    private var valid: Bool { Ink.normalized(input) != nil && !excluded.contains(result) }
    private var entry: Binding<String> {
        Binding(
            get: { input },
            set: { text in
                input = text
                guard let hex = Ink.normalized(text) else { return }
                (h, s, v) = Ink(hex).hsb
            })
    }
    private func component(_ binding: Binding<Double>) -> Binding<Double> {
        Binding(
            get: { binding.wrappedValue },
            set: { value in
                binding.wrappedValue = value
                input = result
            })
    }
    var body: some View {
        StudioPage {
            HStack {
                Swatches(colors: [result], height: 58).frame(width: 74)
                Text("#").foregroundStyle(.secondary)
                TextField("RRGGBB", text: entry).font(.title3.monospaced().bold()).autocorrectionDisabled()
                    .textInputAutocapitalization(.characters).submitLabel(.done)
                CopyValue(value: "#" + result)
            }.studioCard()
            if !valid {
                Text(
                    Ink.normalized(input) == nil
                        ? "Enter six HEX digits." : "This color is already in the palette."
                ).foregroundStyle(.red)
            }
            ColorWheelView(hue: component($h), saturation: component($s), brightness: v)
                .frame(maxWidth: .infinity).padding(10)
            VStack(spacing: 14) {
                slider("Hue", component($h), 360, "°")
                slider("Saturation", component($s), 100, "%")
                slider("Brightness", component($v), 100, "%")
            }.studioCard()
            if apply == nil {
                NavigationLink {
                    ColorDetailView(hex: result)
                } label: {
                    Label("Color values", systemImage: "eyedropper").studioAction()
                }.buttonStyle(.borderedProminent).tint(Color(hex: "6041CE")).disabled(!valid)
            }
        }
        .navigationTitle(apply == nil ? "Inspect color" : "Mix color").navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let apply {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Use color") {
                        apply(result)
                        dismiss()
                    }.disabled(!valid)
                }
            }
        }
    }
    private func slider(_ name: String, _ value: Binding<Double>, _ scale: Double, _ suffix: String) -> some View {
        VStack(spacing: 3) {
            HStack {
                Text(name)
                Spacer()
                Text("\(Int((value.wrappedValue*scale).rounded()))" + suffix).monospacedDigit()
            }.font(.subheadline)
            Slider(value: value, in: 0...1).accessibilityLabel(name)
        }
    }
}
