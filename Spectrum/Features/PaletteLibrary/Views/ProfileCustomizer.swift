import PhotosUI
import SwiftUI

enum ProfilePart: String, Identifiable, CaseIterable {
    case background = "Background"
    case avatar = "Avatar"
    var id: String { rawValue }
}

enum CoverStyle: String, CaseIterable {
    case spectrum = "Spectrum"
    case ocean = "Ocean"
    case sunset = "Sunset"
    case forest = "Forest"
    case rose = "Rose"
    case sky = "Sky"
    case photo = "Photo"

    @ViewBuilder func artwork(_ image: UIImage?) -> some View {
        switch self {
        case .photo:
            if let image {
                GeometryReader { proxy in
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height).clipped()
                }
            } else {
                RibbonArt()
            }
        case .spectrum: RibbonArt()
        case .ocean: RibbonArt().hueRotation(.degrees(-126))
        case .sunset: landscape(["FFB176", "FFE5A1", "EF6B78", "A73B76", "472265"])
        case .forest: landscape(["BFEACF", "FFF6BE", "63BA91", "177C70", "123F4B"])
        case .rose: RibbonArt().hueRotation(.degrees(52))
        case .sky: landscape(["7393EF", "EEF6FF", "A1BDFF", "535AC1", "34246D"])
        }
    }

    private func landscape(_ colors: [String]) -> some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: colors[0])))
            ctx.fill(
                Path(ellipseIn: CGRect(x: w * 0.55, y: h * 0.12, width: h * 0.55, height: h * 0.55)),
                with: .color(Color(hex: colors[1])))
            for i in 0..<3 {
                let y = h * (0.45 + Double(i) * 0.2)
                let shift = h * (i == 1 ? 0.42 : -0.54)
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addCurve(
                    to: CGPoint(x: w, y: y - 0.1 * h), control1: CGPoint(x: w * 0.35, y: y + shift),
                    control2: CGPoint(x: w * 0.64, y: y - shift))
                path.addLine(to: CGPoint(x: w, y: h))
                path.addLine(to: CGPoint(x: 0, y: h))
                path.closeSubpath()
                ctx.fill(path, with: .color(Color(hex: colors[i + 2])))
            }
        }
    }
}

struct CoverStorage {
    let url: URL
    static let current = CoverStorage(
        url: URL.applicationSupportDirectory.appending(
            path:
                ProcessInfo.processInfo.arguments.contains("-spectrumUITesting")
                ? "UITestCover.jpg" : "ProfileCover.jpg"))
    func load() -> UIImage? { UIImage(contentsOfFile: url.path) }
    func save(_ image: UIImage?) throws {
        let manager = FileManager.default
        if let image {
            try manager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            guard let bytes = image.jpegData(compressionQuality: 0.88) else { throw CocoaError(.fileWriteUnknown) }
            try bytes.write(to: url, options: .atomic)
        } else if manager.fileExists(atPath: url.path) {
            try manager.removeItem(at: url)
        }
    }
}

struct ProfileBanner: View {
    let initials: String
    let emoji: String
    let cover: CoverStyle
    let photo: UIImage?
    let select: (ProfilePart) -> Void
    private var paper: Color { Color(uiColor: .secondarySystemGroupedBackground) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button {
                select(.background)
            } label: {
                cover.artwork(photo).frame(height: 112).contentShape(Rectangle())
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "camera.fill").font(.subheadline.bold()).foregroundStyle(.white)
                            .frame(width: 36, height: 36).background(.black.opacity(0.52), in: Circle()).padding(
                                12)
                    }
            }.buttonStyle(.plain).accessibilityLabel("Change background").accessibilityValue(cover.rawValue)
                .accessibilityIdentifier("profile.background")
            Button {
                select(.avatar)
            } label: {
                Text(emoji.isEmpty ? initials : emoji)
                    .font(.system(size: emoji.isEmpty ? 28 : 41, weight: .bold, design: .rounded))
                    .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: 76, height: 76)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "9671F9"), Color(hex: "5134BC")], startPoint: .topLeading,
                            endPoint: .bottomTrailing), in: Circle()
                    )
                    .overlay(Circle().stroke(paper, lineWidth: 5))
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "pencil").font(.caption.bold()).foregroundStyle(.primary)
                            .frame(width: 25, height: 25).background(paper, in: Circle())
                            .overlay(Circle().stroke(.secondary.opacity(0.2)))
                    }
            }.buttonStyle(.plain).accessibilityLabel("Change avatar").accessibilityValue(
                emoji.isEmpty ? initials : emoji
            )
            .accessibilityIdentifier("profile.avatar").padding(.leading, 22).padding(.top, 68)
        }
    }
}

struct ProfileCustomizer: View {
    @Environment(\.dismiss) private var dismiss
    @State var part: ProfilePart
    let initials: String
    @State var emoji: String
    @State var cover: CoverStyle
    @State var photo: UIImage?
    let storage: CoverStorage
    let save: (String, CoverStyle, UIImage?) -> Void
    @State private var item: PhotosPickerItem?
    @State private var loading = false
    @State private var newPhoto = false
    @State private var failure: String?
    private let icons = [
        "", "🎨", "🦊", "🐼", "🐱", "🐶", "🐸", "🦋", "🌸", "🌈", "🌞", "🌙", "🪐", "🍓", "🥑", "👾", "🚀", "💎", "🎧", "✨",
    ]

    var body: some View {
        NavigationStack {
            StudioPage {
                ProfileBanner(initials: initials, emoji: emoji, cover: cover, photo: photo) { part = $0 }
                    .padding(.bottom, 14).studioCard(0).clipShape(.rect(cornerRadius: 24))
                Picker("Customize", selection: $part) {
                    ForEach(ProfilePart.allCases) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                if part == .avatar { avatars } else { backgrounds }
                if let failure { Text(failure).foregroundStyle(.red) }
            }
            .navigationTitle("Customize profile").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        do {
                            if cover != .photo || newPhoto {
                                try storage.save(cover == .photo ? photo : nil)
                            }
                            save(emoji, cover, cover == .photo ? photo : nil)
                            dismiss()
                        } catch { failure = error.localizedDescription }
                    }.disabled(loading)
                }
            }
        }
        .task(id: item) {
            guard let item else { return }
            loading = true
            failure = nil
            defer {
                loading = false
                self.item = nil
            }
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                    let image = await Task.detached(
                        priority: .userInitiated, operation: { PhotoColorExtractor.thumbnail(data) }
                    ).value
                else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                try Task.checkCancellation()
                photo = UIImage(cgImage: image)
                newPhoto = true
                cover = .photo
            } catch {
                if !Task.isCancelled { failure = "Couldn’t load this photo. Try another image." }
            }
        }
    }

    private var avatars: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Initials and emoji").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 54), spacing: 10)], spacing: 14) {
                ForEach(icons, id: \.self) { icon in
                    Button {
                        emoji = icon
                    } label: {
                        Text(icon.isEmpty ? initials : icon).font(icon.isEmpty ? .headline : .system(size: 32))
                            .frame(width: 54, height: 54).background(
                                Color(uiColor: .secondarySystemGroupedBackground), in: Circle()
                            )
                            .overlay(Circle().stroke(emoji == icon ? Color.accentColor : .clear, lineWidth: 3))
                    }.buttonStyle(.plain).accessibilityLabel(icon.isEmpty ? "Use initials" : icon)
                        .accessibilityIdentifier("avatar." + (icon.isEmpty ? "initials" : icon))
                        .accessibilityAddTraits(emoji == icon ? .isSelected : [])
                }
            }
        }
    }

    private var backgrounds: some View {
        VStack(alignment: .leading, spacing: 16) {
            PhotosPicker(selection: $item, matching: .images) {
                Label(loading ? "Loading photo…" : "Choose from Photos", systemImage: "photo.on.rectangle")
                    .studioAction()
            }.buttonStyle(.borderedProminent).tint(Color(hex: "6041CE")).disabled(loading)
            Text("Backgrounds").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 14)], spacing: 16) {
                ForEach(CoverStyle.allCases.filter { $0 != .photo || photo != nil }, id: \.self) { style in
                    Button {
                        cover = style
                        failure = nil
                    } label: {
                        VStack(alignment: .leading, spacing: 7) {
                            style.artwork(photo).frame(height: 72).clipShape(.rect(cornerRadius: 15))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 15).stroke(
                                        cover == style ? Color.accentColor : .clear, lineWidth: 3)
                                }
                            HStack {
                                Text(style.rawValue).font(.subheadline.weight(.medium))
                                Spacer()
                                if cover == style {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.tint)
                                }
                            }
                        }
                    }.buttonStyle(.plain).disabled(loading).accessibilityIdentifier("cover." + style.rawValue)
                        .accessibilityAddTraits(cover == style ? .isSelected : [])
                }
            }
        }
    }
}
