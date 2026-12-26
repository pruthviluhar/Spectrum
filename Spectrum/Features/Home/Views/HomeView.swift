import SwiftData
import SwiftUI

struct HomeView: View {
    @Binding var create: Bool
    @Binding var tab: Int
    @Query(sort: \SpectrumPalette.updatedAt, order: .reverse) private var saved: [SpectrumPalette]
    @State private var search = ""
    @State private var filter = "All"
    @AppStorage("profileEmoji") private var emoji = ""
    @AppStorage("profileName") private var name = "Designer"
    private var results: [SpectrumPalette] {
        saved.filter { $0.matches(search) && (filter != "Favorites" || $0.isFavorite) }
    }
    var body: some View {
        StudioPage {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("COLOR STUDIO").tracking(2).font(.caption.bold()).foregroundStyle(.secondary)
                    Text("Spectrum").font(.largeTitle.bold())
                }
                Spacer()
                Button {
                    tab = 3
                } label: {
                    Text(emoji.isEmpty ? String((name.isEmpty ? "Designer" : name).prefix(1)).uppercased() : emoji)
                        .font(emoji.isEmpty ? .headline : .title2).frame(
                            width: 44, height: 44
                        )
                        .background(.tint.opacity(0.12), in: Circle())
                }.accessibilityLabel("Profile")
            }
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search palettes, tags or HEX", text: $search).autocorrectionDisabled()
                if !search.isEmpty {
                    Button("Clear", systemImage: "xmark.circle.fill") { search = "" }.labelStyle(.iconOnly)
                }
            }.studioCard(13)
            if search.isEmpty {
                Button {
                    create = true
                } label: {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("New palette").font(.title.bold())
                        Label("Create", systemImage: "plus").font(.headline).padding(.horizontal, 17).padding(
                            .vertical, 10
                        )
                        .foregroundStyle(Color(hex: "201747")).background(.white, in: Capsule())
                    }.padding(24).frame(maxWidth: .infinity, minHeight: 158, alignment: .leading)
                        .foregroundStyle(.white).background { RibbonArt() }.clipShape(.rect(cornerRadius: 26))
                }.buttonStyle(.plain).accessibilityIdentifier("createPalette")
                ToolGrid()
            }
            HStack {
                Text(search.isEmpty ? "Your palettes" : "Results").font(.title2.bold())
                Spacer()
                Button("Library") { tab = 1 }.font(.subheadline.bold())
            }
            if !saved.isEmpty {
                Picker("Filter", selection: $filter) {
                    ForEach(["All", "Favorites", "Recent"], id: \.self) { Text($0) }
                }.pickerStyle(.segmented)
            }
            if results.isEmpty {
                if saved.isEmpty && search.isEmpty {
                    Text("Start with a collection").foregroundStyle(.secondary)
                    InspirationCard(sample: Sample.today)
                } else {
                    ContentUnavailableView(
                        "No matches", systemImage: "magnifyingglass",
                        description: Text("Try another name, tag or filter."))
                }
            }
            ForEach(Array(results.prefix(filter == "Recent" ? 5 : results.count))) { palette in
                PaletteLink(palette: palette)
            }
            if !saved.isEmpty && search.isEmpty {
                Text("Daily inspiration").font(.title2.bold())
                InspirationCard(sample: Sample.today)
            }
        }.navigationBarTitleDisplayMode(.inline).toolbar(.hidden, for: .navigationBar)
    }
}

/// Draw the bands at the actual card size so the artwork also fills iPad layouts.
struct RibbonArt: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let bounds = CGRect(origin: .zero, size: size)
            context.fill(
                Path(bounds),
                with: .linearGradient(
                    Gradient(colors: [Color(hex: "211B4F"), Color(hex: "5E40C9")]), startPoint: .zero,
                    endPoint: CGPoint(x: w, y: h)))
            for (i, hex) in ["9381FF", "C999FE", "FF8BA9", "FFBB87", "FFE19D", "FA7899", "B558DB", "643EE3"]
                .enumerated()
            {
                let offset = CGFloat(i) * 0.078
                var p = Path()
                p.move(to: CGPoint(x: w * (0.19 + offset), y: h * 1.24))
                p.addCurve(
                    to: CGPoint(x: w * (0.71 + offset), y: -h * 0.24),
                    control1: CGPoint(x: w * (0.70 + offset), y: h * 0.87),
                    control2: CGPoint(x: w * (0.36 + offset), y: h * 0.16))
                p.addLine(to: CGPoint(x: w * 1.4, y: -h))
                p.addLine(to: CGPoint(x: w * 1.4, y: h * 1.3))
                p.closeSubpath()
                context.fill(
                    p,
                    with: .linearGradient(
                        Gradient(colors: [Color(hex: hex), Color(hex: hex).opacity(0.65)]),
                        startPoint: CGPoint(x: 0, y: h * 0.35), endPoint: CGPoint(x: 0, y: h)))
            }
            context.fill(
                Path(bounds),
                with: .linearGradient(
                    Gradient(colors: [Color(hex: "211B4F"), .clear]), startPoint: CGPoint(x: w * 0.18, y: 0),
                    endPoint: CGPoint(x: w * 0.62, y: 0)))
        }.accessibilityHidden(true)
    }
}
