import SwiftData
import SwiftUI

struct PaletteCreatorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let existing: SpectrumPalette?
    @State private var name: String
    @State private var colors: [String]
    @State private var category: String
    @State private var tags: String
    @State private var selection: Int?
    @State private var mixing = false
    @State private var errorText = ""
    @State private var failure = false

    init(
        existing: SpectrumPalette? = nil, name: String = "",
        colors: [String] = ["5141C7", "9274FA", "FF92AD", "FFD08A"]
    ) {
        self.existing = existing
        _name = State(initialValue: existing?.name ?? name)
        _colors = State(initialValue: existing?.colors ?? colors)
        _category = State(initialValue: existing?.category ?? "Personal")
        _tags = State(initialValue: existing?.tagList ?? "")
    }

    var body: some View {
        StudioPage {
            Swatches(colors: colors, height: 120)
            VStack(alignment: .leading, spacing: 12) {
                TextField("Palette name", text: $name).font(.title3.bold())
                Divider()
                HStack {
                    Text("Category")
                    Spacer()
                    Picker("Category", selection: $category) {
                        ForEach(["Personal", "Work", "Nature", "Brand", "Other"], id: \.self) { Text($0) }
                    }.pickerStyle(.menu)
                }
                Divider()
                TextField("Tags, separated by commas", text: $tags).textInputAutocapitalization(.never)
            }.studioCard()
            HStack {
                Text("Colors · \(colors.count)/10").font(.title2.bold())
                Spacer()
                Button("Add", systemImage: "plus") {
                    selection = nil
                    mixing = true
                }.buttonStyle(.bordered).disabled(colors.count >= 10)
            }
            VStack(spacing: 12) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, hex in
                    HStack {
                        Button {
                            selection = index
                            mixing = true
                        } label: {
                            HStack {
                                Swatches(colors: [hex], height: 52).frame(width: 60)
                                Text("#" + hex).font(.body.monospaced().bold())
                                Spacer()
                                Image(systemName: "pencil")
                            }.contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        Menu {
                            Button("Move up", systemImage: "arrow.up") { colors.swapAt(index, index - 1) }
                                .disabled(index == 0)
                            Button("Move down", systemImage: "arrow.down") { colors.swapAt(index, index + 1) }
                                .disabled(index == colors.count - 1)
                            Button("Remove", systemImage: "trash", role: .destructive) { colors.remove(at: index) }
                                .disabled(colors.count <= 1)
                        } label: {
                            Image(systemName: "ellipsis.circle").frame(width: 44, height: 44)
                        }.accessibilityLabel("Options for #" + hex)
                    }
                }
            }.studioCard()
            NavigationLink {
                ExportPaletteView(name: cleanName.isEmpty ? "Palette" : cleanName, colors: colors)
            } label: {
                Label("Preview export", systemImage: "square.and.arrow.up").studioAction()
            }.buttonStyle(.bordered)
        }
        .navigationTitle(existing == nil ? "Create palette" : "Edit palette").navigationBarTitleDisplayMode(
            .inline
        )
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.bold() }
        }
        .sheet(isPresented: $mixing) {
            NavigationStack {
                ColorMixer(
                    hex: selection.map { colors[$0] } ?? "7855EF",
                    excluded: colors.enumerated().compactMap { $0.offset == selection ? nil : $0.element }
                ) { value in
                    if let index = selection { colors[index] = value } else { colors.append(value) }
                }
            }
        }
        .alert("Couldn’t save palette", isPresented: $failure) {
            Button("OK") {}
        } message: {
            Text(errorText)
        }
    }
    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private func save() {
        guard !cleanName.isEmpty else {
            errorText = "Enter a name for your palette."
            failure = true
            return
        }
        let palette = existing ?? SpectrumPalette()
        palette.name = cleanName
        palette.colors = colors
        palette.category = category
        var seen = Set<String>()
        palette.tagList = tags.split(separator: ",").map {
            $0.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "#")))
        }
        .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }.joined(separator: ", ")
        palette.updatedAt = .now
        if existing == nil { context.insert(palette) }
        do {
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            errorText = error.localizedDescription
            failure = true
        }
    }
}
