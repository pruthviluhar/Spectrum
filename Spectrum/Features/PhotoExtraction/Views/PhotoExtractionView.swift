import PhotosUI
import SwiftUI

struct PhotoExtractionView: View {
    @State private var item: PhotosPickerItem?
    @State private var preview: UIImage?
    @State private var colors: [String] = []
    @State private var busy = false
    @State private var failure: String?
    var body: some View {
        StudioPage {
            if let preview {
                Image(uiImage: preview).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 320)
                    .clipShape(.rect(cornerRadius: 24))
            } else if busy {
                ProgressView("Finding dominant colors…").frame(maxWidth: .infinity, minHeight: 200)
            } else {
                VStack(alignment: .leading, spacing: 18) {
                    SunsetStudy().frame(height: 220).clipShape(.rect(cornerRadius: 20))
                    Text("Find a palette in a photo").font(.title2.bold())
                    Text("Choose an image to extract up to five dominant colors. Your photo stays on this device.")
                        .foregroundStyle(.secondary)
                    Button("Try this landscape", systemImage: "wand.and.stars") {
                        let renderer = ImageRenderer(content: SunsetStudy().frame(width: 600, height: 400))
                        if let sample = renderer.cgImage {
                            preview = UIImage(cgImage: sample)
                            colors = PhotoColorExtractor.extract(sample)
                            failure = nil
                        }
                    }
                }.studioCard()
            }
            PhotosPicker(selection: $item, matching: .images) {
                Label(preview == nil ? "Choose photo" : "Change photo", systemImage: "photo").studioAction()
            }.buttonStyle(.borderedProminent).tint(Color(hex: "6041CE")).disabled(busy)
            if let failure { Text(failure).foregroundStyle(.red) }
            if !colors.isEmpty {
                Swatches(colors: colors)
                NavigationLink {
                    PaletteCreatorView(name: "Photo palette", colors: colors)
                } label: {
                    Label("Customize and save", systemImage: "plus").studioAction()
                }.buttonStyle(.bordered)
                VStack(spacing: 12) {
                    ForEach(Array(colors.enumerated()), id: \.offset) { _, hex in ColorRow(hex: hex) }
                }.studioCard()
            }
        }.navigationTitle("Photo palette").navigationBarTitleDisplayMode(.inline)
            .task(id: item) {
                guard let item, preview == nil || item != loaded else { return }
                busy = true
                failure = nil
                colors = []
                preview = nil
                defer { busy = false }
                do {
                    guard let data = try await item.loadTransferable(type: Data.self) else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    let task = Task.detached(priority: .userInitiated) { () -> (CGImage, [String])? in
                        guard let image = PhotoColorExtractor.thumbnail(data) else { return nil }
                        return (image, PhotoColorExtractor.extract(image))
                    }
                    let output = await withTaskCancellationHandler {
                        await task.value
                    } onCancel: {
                        task.cancel()
                    }
                    try Task.checkCancellation()
                    guard let (image, hex) = output, !hex.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
                    preview = UIImage(cgImage: image)
                    colors = hex
                    loaded = item
                } catch {
                    if !Task.isCancelled {
                        failure = "No visible colors found. Try another photo."
                        self.item = nil
                    }
                }
            }
    }
    @State private var loaded: PhotosPickerItem?
}

private struct SunsetStudy: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "FFBD91")))
            ctx.fill(
                Path(ellipseIn: CGRect(x: w * 0.56, y: h * 0.12, width: h * 0.45, height: h * 0.45)),
                with: .color(Color(hex: "FFF0BB")))
            for (i, hex) in ["DF6784", "704797", "282353"].enumerated() {
                let y = h * (0.4 + 0.21 * CGFloat(i))
                let shift = i == 1 ? h * 0.33 : -h * 0.3
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addCurve(
                    to: CGPoint(x: w, y: y - 0.1 * h), control1: CGPoint(x: 0.36 * w, y: y + shift),
                    control2: CGPoint(x: 0.63 * w, y: y - shift))
                path.addLine(to: CGPoint(x: w, y: h))
                path.addLine(to: CGPoint(x: 0, y: h))
                path.closeSubpath()
                ctx.fill(path, with: .color(Color(hex: hex)))
            }
        }.accessibilityLabel("Sunset over purple hills")
    }
}
