import SwiftData
import SwiftUI

struct PaletteDetailView: View {
    let palette: SpectrumPalette
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var edit = false
    @State private var confirm = false
    @State private var failure: String?
    var body: some View {
        StudioPage {
            Swatches(colors: palette.colors, height: 168)
            Text(([palette.category] + palette.tags.map { "#" + $0 }).joined(separator: "   ")).foregroundStyle(
                .secondary)
            HStack {
                NavigationLink {
                    ExportPaletteView(name: palette.name, colors: palette.colors)
                } label: {
                    Label("Export", systemImage: "square.and.arrow.up").studioAction()
                }.buttonStyle(.borderedProminent).tint(Color(hex: "6041CE"))
                CopyValue(value: palette.colors.map { "#" + $0 }.joined(separator: "\n"), title: "Copy HEX")
            }
            VStack(spacing: 14) {
                ForEach(Array(palette.colors.enumerated()), id: \.offset) { _, hex in ColorRow(hex: hex) }
            }.studioCard()
            NavigationLink {
                ContrastCheckerView(colors: palette.colors)
            } label: {
                Label("Check contrast", systemImage: "circle.lefthalf.filled").studioCard()
            }
            Button("Delete palette", systemImage: "trash", role: .destructive) { confirm = true }
        }
        .navigationTitle(palette.name).navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button(
                palette.isFavorite ? "Remove favorite" : "Favorite",
                systemImage: palette.isFavorite ? "heart.fill" : "heart"
            ) {
                palette.isFavorite.toggle()
                palette.updatedAt = .now
                persist()
            }
            Button("Edit") { edit = true }
        }
        .sheet(isPresented: $edit) { NavigationStack { PaletteCreatorView(existing: palette) } }
        .confirmationDialog("Delete this palette permanently?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                context.delete(palette)
                persist(close: true)
            }
        }
        .alert("Couldn’t save changes", isPresented: Binding(get: { failure != nil }, set: { _ in failure = nil }))
        {
            Button("OK") {}
        } message: {
            Text(failure ?? "")
        }
    }
    private func persist(close: Bool = false) {
        do {
            try context.save()
            if close { dismiss() }
        } catch {
            context.rollback()
            failure = error.localizedDescription
        }
    }
}
