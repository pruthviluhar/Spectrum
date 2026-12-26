import SwiftData
import SwiftUI

struct PaletteLink: View {
    let palette: SpectrumPalette
    var body: some View {
        NavigationLink {
            PaletteDetailView(palette: palette)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Swatches(colors: palette.colors, height: 108)
                HStack {
                    Text(palette.name).font(.headline).lineLimit(2)
                    Spacer(minLength: 0)
                    if palette.isFavorite {
                        Image(systemName: "heart.fill").foregroundStyle(.pink).accessibilityLabel("Favorite")
                    }
                }
                Text(([palette.category] + palette.tags.map { "#" + $0 }).joined(separator: "  ")).font(.caption)
                    .foregroundStyle(.secondary).lineLimit(2)
            }.studioCard(10)
        }.buttonStyle(.plain).accessibilityIdentifier("palette." + palette.name)
    }
}

struct PaletteLibraryView: View {
    @Query(sort: \SpectrumPalette.updatedAt, order: .reverse) private var palettes: [SpectrumPalette]
    @State private var query = ""
    @State private var filter = "All"
    @State private var favorites = false
    @State private var create = false
    private var filters: [String] {
        ["All"] + Set(palettes.map(\.category)).sorted() + Set(palettes.flatMap(\.tags)).sorted().map { "#" + $0 }
    }
    private var results: [SpectrumPalette] {
        palettes.filter { palette in
            palette.matches(query) && (!favorites || palette.isFavorite)
                && (filter == "All" || palette.category == filter || palette.tags.contains { "#" + $0 == filter })
        }
    }
    var body: some View {
        StudioPage {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(filters, id: \.self) { option in
                        Button(option) { filter = option }
                            .buttonStyle(.bordered).tint(filter == option ? Color.accentColor : .secondary)
                            .accessibilityAddTraits(filter == option ? .isSelected : [])
                    }
                }
            }
            HStack {
                Text("\(results.count) saved").font(.headline)
                Spacer()
                Toggle(isOn: $favorites) { Label("Favorites", systemImage: favorites ? "heart.fill" : "heart") }
                    .toggleStyle(.button)
            }
            if results.isEmpty {
                ContentUnavailableView {
                    Label(palettes.isEmpty ? "Your first palette" : "No matches", systemImage: "swatchpalette")
                } description: {
                    Text(palettes.isEmpty ? "Create a palette to see it here." : "Try a different tag or search.")
                } actions: {
                    Button(palettes.isEmpty ? "Create palette" : "Reset filters") {
                        if palettes.isEmpty {
                            create = true
                        } else {
                            query = ""
                            filter = "All"
                            favorites = false
                        }
                    }
                }
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 14) {
                ForEach(results) { PaletteLink(palette: $0) }
            }
        }
        .navigationTitle("Library")
        .searchable(text: $query, prompt: "Name, tag or HEX")
        .toolbar { Button("Create palette", systemImage: "plus") { create = true } }
        .sheet(isPresented: $create) { NavigationStack { PaletteCreatorView() } }
        .onChange(of: filters) { _, options in if !options.contains(filter) { filter = "All" } }
    }
}
