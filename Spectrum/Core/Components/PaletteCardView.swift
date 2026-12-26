
import SwiftUI

struct PaletteCardView: View {

    let name: String
    let colors: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // MARK: - Color Preview

            HStack(spacing: 0) {
                ForEach(
                    Array(colors.enumerated()),
                    id: \.offset
                ) { item in

                    item.element
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 140)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )

            // MARK: - Palette Information

            HStack {
                VStack(alignment: .leading, spacing: 5) {

                    Text(name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text("\(colors.count) colors")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(
            Color(uiColor: .secondarySystemBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 22)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(
                    Color.primary.opacity(0.06),
                    lineWidth: 1
                )
        }
    }
}

// MARK: - Preview

#Preview {
    PaletteCardView(
        name: "Sunset Dreams",
        colors: [
            Color(hex: "F97316"),
            Color(hex: "FB7185"),
            Color(hex: "C084FC"),
            Color(hex: "6366F1"),
            Color(hex: "312E81")
        ]
    )
    .padding()
    .preferredColorScheme(.dark)
}
