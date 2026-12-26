import SwiftUI
import UniformTypeIdentifiers

private struct PaletteDocument: FileDocument {
    static var readableContentTypes: [UTType] {
        PaletteFormat.allCases.compactMap { UTType(filenameExtension: $0.suffix) }
    }
    let bytes: Data
    init(_ data: Data) { bytes = data }
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        bytes = data
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: bytes)
    }
}

struct ExportPaletteView: View {
    let name: String
    let colors: [String]
    @State private var format = PaletteFormat.css
    @State private var exporting = false
    @State private var message = ""
    @State private var code = ""
    @State private var image: UIImage?
    @State private var document: PaletteDocument?
    private var filename: String {
        let stem = name.components(separatedBy: CharacterSet(charactersIn: "/:\n")).joined(separator: "-")
        return String(stem.prefix(48)) + "." + format.suffix
    }
    var body: some View {
        StudioPage {
            Swatches(colors: colors, height: 80)
            Picker("Format", selection: $format) {
                ForEach(PaletteFormat.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.menu).accessibilityIdentifier("formatPicker").studioCard(10)
            if let image {
                Image(uiImage: image).resizable().scaledToFit().clipShape(.rect(cornerRadius: 18))
                    .accessibilityLabel("Swatch sheet for " + name)
                ShareLink(item: Image(uiImage: image), preview: SharePreview(name, image: Image(uiImage: image))) {
                    Label("Share sheet", systemImage: "square.and.arrow.up")
                }
            } else if !code.isEmpty {
                VStack(alignment: .leading) {
                    HStack {
                        Text(format.rawValue).font(.headline)
                        Spacer()
                        CopyValue(value: code, title: "Copy")
                    }
                    Text(code).font(.footnote.monospaced()).textSelection(.enabled)
                }.studioCard()
                ShareLink(item: code) { Label("Share code", systemImage: "square.and.arrow.up") }
            }
            Button {
                exporting = true
            } label: {
                Label("Save ." + format.suffix + " file", systemImage: "arrow.down.doc").studioAction()
            }.buttonStyle(.borderedProminent).tint(Color(hex: "6041CE")).disabled(document == nil)
            if !message.isEmpty { Text(message).font(.callout) }
        }.navigationTitle("Export").navigationBarTitleDisplayMode(.inline)
            .onChange(of: format, initial: true) { _, _ in prepare() }
            .fileExporter(
                isPresented: $exporting, document: document,
                contentType: UTType(filenameExtension: format.suffix) ?? .data, defaultFilename: filename
            ) { result in
                switch result {
                case .success(let url): message = "Saved " + url.lastPathComponent
                case .failure(let error): message = error.localizedDescription
                }
            }
    }
    private func prepare() {
        message = ""
        image = nil
        code = ""
        document = nil
        do {
            if format == .png {
                let rendered = SwatchSheetRenderer.render(name: name, colors: colors)
                guard let data = rendered.pngData() else { throw CocoaError(.fileWriteUnknown) }
                image = rendered
                document = PaletteDocument(data)
            } else {
                code = try format.code(name: name, colors: colors)
                document = PaletteDocument(Data(code.utf8))
            }
        } catch { message = error.localizedDescription }
    }
}
