
import SwiftUI

struct SpectrumGlass: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    .regular,
                    in: RoundedRectangle(
                        cornerRadius: cornerRadius,
                        style: .continuous
                    )
                )
        } else {
            content
                .background(.ultraThinMaterial)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: cornerRadius,
                        style: .continuous
                    )
                )
                .overlay {
                    RoundedRectangle(
                        cornerRadius: cornerRadius,
                        style: .continuous
                    )
                    .strokeBorder(
                        Color.primary.opacity(0.08),
                        lineWidth: 1
                    )
                }
        }
    }
}

extension View {
    func spectrumGlass(
        cornerRadius: CGFloat = 22
    ) -> some View {
        modifier(SpectrumGlass(cornerRadius: cornerRadius))
    }
}
