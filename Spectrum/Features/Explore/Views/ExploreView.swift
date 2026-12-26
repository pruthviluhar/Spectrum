import SwiftUI

struct Sample: Identifiable {
    let name: String, colors: [String]
    var id: String { name }
    static let all = [
        Sample(name: "Afterglow", colors: ["28205A", "7057DB", "DD81CF", "FF917E", "FFD599"]),
        Sample(name: "Tidal pool", colors: ["093D48", "127E83", "3DBCA5", "A7E7CC", "F2E7BE"]),
        Sample(name: "Clay house", colors: ["54292A", "AE4735", "D97752", "FFCF99", "F8EAD4"]),
        Sample(name: "Blue hour", colors: ["0D153D", "284BB7", "498AFA", "A4DFFF", "E3F7FF"]),
        Sample(name: "Orchard", colors: ["253721", "5A7830", "ACBB56", "FCE7A3", "EF8C61"]),
        Sample(name: "Rosewater", colors: ["551438", "AC2766", "F06F91", "FFC0C8", "FFF1DF"]),
    ]
    static var today: Sample { all[abs(Int(Date.now.timeIntervalSince1970 / 86400)) % all.count] }
}

struct InspirationCard: View {
    let sample: Sample
    var body: some View {
        NavigationLink {
            PaletteCreatorView(name: sample.name, colors: sample.colors)
        } label: {
            VStack(spacing: 12) {
                Swatches(colors: sample.colors)
                HStack {
                    Text(sample.name).font(.headline)
                    Spacer()
                    Label("Customize", systemImage: "slider.horizontal.3").font(.subheadline).foregroundStyle(
                        .tint)
                }.padding(.horizontal, 4)
            }.studioCard(10)
        }.buttonStyle(.plain)
    }
}

struct ExploreView: View {
    var body: some View {
        StudioPage {
            ToolGrid()
            NavigationLink {
                ColorMixer()
            } label: {
                Label("Inspect a color", systemImage: "eyedropper").font(.headline).studioCard()
            }
            Text("Curated palettes").font(.title2.bold())
            ForEach(Sample.all) { InspirationCard(sample: $0) }
        }.navigationTitle("Explore")
    }
}
