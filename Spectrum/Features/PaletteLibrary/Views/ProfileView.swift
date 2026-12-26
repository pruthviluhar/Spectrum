import SwiftData
import SwiftUI

struct ProfileView: View {
    @AppStorage("profileName") private var name = "Designer"
    @AppStorage("profileSubtitle") private var role = "Designer"
    @AppStorage("appearanceMode", store: SpectrumAppearance.preferences) private var appearance = "system"
    @AppStorage("profileEmoji") private var emoji = ""
    @AppStorage("profileCover") private var cover = CoverStyle.spectrum
    @State private var photo: UIImage?
    @State private var customizing: ProfilePart?
    @Query private var palettes: [SpectrumPalette]
    @State private var editing = false
    @Environment(\.studioAccount) private var account
    let leaveStudio: () -> Void
    private var storage: CoverStorage { account.map { CoverStorage(url: $0.coverURL) } ?? .current }
    @State private var about = false

    var body: some View {
        NavigationStack {
            StudioPage {
                profileCard
                VStack(alignment: .leading, spacing: 14) {
                    Label("Appearance", systemImage: "circle.lefthalf.filled").font(.headline)
                    Picker("Appearance", selection: $appearance) {
                        ForEach(SpectrumAppearance.allCases) { mode in
                            Text(mode.title).tag(mode.rawValue)
                        }
                    }.pickerStyle(.segmented)
                }.studioCard()
                VStack(spacing: 12) {
                    NavigationLink {
                        ColorMixer()
                    } label: {
                        row("Color studio", "eyedropper", "7D58ED")
                    }.buttonStyle(.plain)
                    Divider()
                    NavigationLink {
                        SettingsView()
                    } label: {
                        row("Settings", "gearshape.fill", "3479DE")
                    }.buttonStyle(.plain)
                    Divider()
                    Button {
                        about = true
                    } label: {
                        row("About Spectrum", "info.circle.fill", "079884")
                    }.buttonStyle(.plain)
                }.studioCard()
                VStack(alignment: .leading, spacing: 12) {
                    Label(account?.email ?? "Guest library", systemImage: "person.crop.circle").font(.subheadline)
                        .foregroundStyle(.secondary)
                    Divider()
                    Button {
                        leaveStudio()
                    } label: {
                        row(
                            account == nil ? "Log in or sign up" : "Log out", "rectangle.portrait.and.arrow.right",
                            "D24980")
                    }.buttonStyle(.plain).accessibilityIdentifier("account.leave")
                }.studioCard()
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Edit", systemImage: "pencil") { editing = true }.labelStyle(.titleAndIcon)
                    .accessibilityLabel("Edit profile")
            }
            .task(id: cover) {
                if cover == .photo { photo = storage.load() }
            }
            .sheet(item: $customizing) { part in
                ProfileCustomizer(
                    part: part, initials: initials, emoji: emoji, cover: cover, photo: photo, storage: storage
                ) {
                    icon, style, image in
                    emoji = icon
                    cover = style
                    photo = image
                }
            }
            .sheet(isPresented: $editing) {
                ProfileEditor(name: name, role: role) { newName, newRole in
                    name = newName
                    role = newRole
                }
            }
            .sheet(isPresented: $about) {
                NavigationStack {
                    VStack(spacing: 18) {
                        Image("StudioMark").resizable().frame(width: 84, height: 84).clipShape(
                            .rect(cornerRadius: 22))
                        Text("Spectrum").font(.largeTitle.bold())
                        Text("Create palettes, check contrast and export colors for your designs.")
                            .multilineTextAlignment(.center)
                        Text(
                            "Version "
                                + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        )
                        .font(.footnote).foregroundStyle(.secondary)
                    }.padding(24)
                        .toolbar { Button("Done") { about = false } }
                }.presentationDetents([.medium, .large])
            }
        }
    }

    private var profileCard: some View {
        VStack(spacing: 0) {
            ProfileBanner(initials: initials, emoji: emoji, cover: cover, photo: photo) { customizing = $0 }
            VStack(alignment: .leading, spacing: 6) {
                Text(name).font(.title.bold()).fixedSize(horizontal: false, vertical: true)
                Text(role == name || role.isEmpty ? "Personal workspace" : role).font(.subheadline)
                    .foregroundStyle(.secondary)
                Divider().padding(.vertical, 10)
                HStack(spacing: 0) {
                    metric("Palettes", palettes.count)
                    Divider()
                    metric("Colors", Set(palettes.flatMap(\.colors)).count)
                    Divider()
                    metric("Favorites", palettes.filter(\.isFavorite).count)
                }.fixedSize(horizontal: false, vertical: true)
            }.padding(.top, 13).padding(.horizontal, 20).padding(.bottom, 20)
        }.background(Color(uiColor: .secondarySystemGroupedBackground)).clipShape(.rect(cornerRadius: 26))
    }

    private var initials: String {
        let letters = name.split(whereSeparator: \.isWhitespace).prefix(2).compactMap(\.first)
        return letters.isEmpty ? "S" : String(letters).uppercased()
    }

    private func metric(_ title: String, _ count: Int) -> some View {
        VStack(spacing: 4) {
            Text(count.formatted()).font(.title2.bold().monospacedDigit())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity).accessibilityElement(children: .combine)
    }

    private func row(_ title: String, _ icon: String, _ hex: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(Color(hex: hex))
                .frame(width: 40, height: 40).background(
                    Color(hex: hex).opacity(0.13), in: .rect(cornerRadius: 12))
            Text(title).font(.body.weight(.medium))
            Spacer()
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
        }.frame(minHeight: 44).contentShape(Rectangle())
    }
}

private struct ProfileEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var name: String
    @State var role: String
    let save: (String, String) -> Void
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Your name", text: $name).textContentType(.name).autocorrectionDisabled()
                }
                Section("Role") {
                    TextField("Role or description", text: $role).textContentType(.jobTitle)
                }
            }
            .navigationTitle("Edit profile").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save(trimmedName, role.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }.disabled(trimmedName.isEmpty)
                }
            }
        }.presentationDetents([.medium, .large])
    }
}
