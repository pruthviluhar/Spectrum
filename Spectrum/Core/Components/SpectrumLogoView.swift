
import SwiftUI

struct SpectrumLogoView: View {

    var size: CGFloat = 88

    var body: some View {
        ZStack {
            RoundedRectangle(
                cornerRadius: size * 0.28,
                style: .continuous
            )
            .fill(SpectrumColors.gradient)

            Image(systemName: "swatchpalette.fill")
                .font(
                    .system(
                        size: size * 0.46,
                        weight: .medium
                    )
                )
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(
            color: SpectrumColors.accent.opacity(0.25),
            radius: size * 0.18,
            x: 0,
            y: size * 0.09
        )
        .accessibilityElement()
        .accessibilityLabel("Spectrum app logo")
    }
}

#Preview {
    VStack(spacing: 24) {
        SpectrumLogoView(size: 88)
        SpectrumLogoView(size: 56)
        SpectrumLogoView(size: 36)
    }
    .padding(40)
    .background(Color(uiColor: .systemBackground))
}
