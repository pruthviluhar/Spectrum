import SwiftUI

struct SplashView: View {
    @State private var revealed = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.verticalSizeClass) private var heightClass

    var body: some View {
        ZStack {
            Color(hex: "070C23").ignoresSafeArea()
            RadialGradient(
                colors: [Color(hex: "432784").opacity(0.52), .clear], center: UnitPoint(x: 0.5, y: 0.42),
                startRadius: 0, endRadius: 375
            )
            .ignoresSafeArea()
            SpectrumWaves()
                .scaleEffect(x: revealed ? 1 : 1.18, y: 1, anchor: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: heightClass == .compact ? 12 : 24) {
                Image("StudioMark").resizable().scaledToFit()
                    .frame(width: heightClass == .compact ? 88 : 144)
                    .clipShape(.rect(cornerRadius: heightClass == .compact ? 22 : 36, style: .continuous))
                    .shadow(color: Color(hex: "6652FF").opacity(0.32), radius: 34, y: 8)
                    .scaleEffect(revealed ? 1 : 0.83)
                    .accessibilityHidden(true)
                VStack(spacing: 10) {
                    Text("Spectrum").font(
                        .system(size: heightClass == .compact ? 38 : 52, weight: .bold, design: .rounded)
                    )
                    .tracking(-1.8).foregroundStyle(.white)
                    Text("COLOR PALETTE STUDIO").font(.caption2.bold()).tracking(2.5)
                        .foregroundStyle(Color(hex: "CAC8F5"))
                }
                .lineLimit(1).minimumScaleFactor(0.65)
                .offset(y: revealed ? 0 : 9)
            }
            .padding(.horizontal, 24)
            .offset(y: heightClass == .compact ? -10 : -35)
        }
        .onAppear {
            withAnimation(reduced ? nil : .easeOut(duration: 0.78)) { revealed = true }
        }
    }
}

private struct SpectrumWaves: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let bands = ["5247D8", "8660F3", "BB60F5", "FA72AB", "FFB470", "FF856D", "C446BC", "6242C8", "2C236A"]
            for (index, hex) in bands.enumerated() {
                let t = Double(index) / Double(bands.count - 1)
                var curve = Path()
                curve.move(to: CGPoint(x: 0, y: h * (0.79 + t * 0.21)))
                curve.addCurve(
                    to: CGPoint(x: w, y: h * (0.67 + t * 0.25)),
                    control1: CGPoint(x: w * 0.44, y: h * (0.66 + t * 0.4)),
                    control2: CGPoint(x: w * 0.58, y: h * (1.11 - t * 0.29)))
                curve.addLine(to: CGPoint(x: w, y: h))
                curve.addLine(to: CGPoint(x: 0, y: h))
                curve.closeSubpath()
                let tint = Color(hex: hex)
                ctx.fill(
                    curve,
                    with: .linearGradient(
                        Gradient(colors: [tint, Color(hex: "19154C"), tint]), startPoint: CGPoint(x: 0, y: h),
                        endPoint: CGPoint(x: w, y: h * 0.76)))
            }
        }.accessibilityHidden(true)
    }
}

#Preview { SplashView() }
