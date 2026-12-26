
import SwiftUI

struct ColorInputView: View {

    @Binding var hex: String

    @State private var selectedColor: Color = .purple
    @State private var showingColorPicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Choose a color")
                .font(.headline)
                .foregroundStyle(.white)

            HStack(spacing: 14) {

                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: hex.isEmpty ? "8B5CF6" : hex))
                    .frame(width: 64, height: 64)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                Color.white.opacity(0.2),
                                lineWidth: 1
                            )
                    }

                VStack(alignment: .leading, spacing: 8) {

                    Text("HEX color")
                        .font(.caption)
                        .foregroundStyle(
                            SpectrumColors.secondaryText
                        )

                    HStack(spacing: 8) {

                        Text("#")
                            .foregroundStyle(
                                SpectrumColors.secondaryText
                            )

                        TextField("8B5CF6", text: $hex)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .font(.system(
                                .body,
                                design: .monospaced
                            ))
                            .foregroundStyle(.white)
                            .onChange(of: hex) { _, newValue in
                                let cleaned = String(
                                    newValue
                                        .filter {
                                            $0.isHexDigit
                                        }
                                        .prefix(6)
                                )

                                if cleaned != newValue {
                                    hex = cleaned.uppercased()
                                }
                            }
                    }
                    .padding(12)
                    .background(
                        SpectrumColors.card
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }

                Button {
                    showingColorPicker = true
                } label: {
                    Image(systemName: "eyedropper")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(
                            SpectrumColors.accent
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(isPresented: $showingColorPicker) {
            ColorPickerSheet(hex: $hex)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Native Color Picker

private struct ColorPickerSheet: View {

    @Binding var hex: String

    @State private var selectedColor: Color = .purple

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {

                ColorPicker(
                    "Select color",
                    selection: $selectedColor,
                    supportsOpacity: false
                )
                .padding()

                RoundedRectangle(cornerRadius: 20)
                    .fill(selectedColor)
                    .frame(height: 100)
                    .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 20)
            .background(
                SpectrumColors.background
                    .ignoresSafeArea()
            )
            .navigationTitle("Color Picker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        hex = selectedColor.hexString
                        // Close the sheet through the environment.
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            selectedColor = Color(hex: hex.isEmpty ? "8B5CF6" : hex)
        }
    }

    @Environment(\.dismiss) private var dismiss
}

// MARK: - Color to HEX

private extension Color {

    var hexString: String {
        let uiColor = UIColor(self)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0

        uiColor.getRed(
            &red,
            green: &green,
            blue: &blue,
            alpha: nil
        )

        return String(
            format: "%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }
}
