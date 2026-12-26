
import SwiftUI
import UIKit

struct MoreView: View {
    @AppStorage("appearanceMode") private var appearanceMode = "system"
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("profileName") private var profileName = "Dharti"

    @Environment(\.colorScheme) private var colorScheme

    @State private var showingEditProfile = false
    @State private var showingAbout = false
    @State private var showingHelp = false
    @State private var showingAppearance = false
    @State private var showingCopiedMessage = false

    private let accentColor = Color(hex: "8B7CFF")

    private var backgroundColor: Color {
        Color(uiColor: .systemBackground)
    }

    private var cardColor: Color {
        Color(uiColor: .secondarySystemBackground)
    }

    private var secondaryCardColor: Color {
        Color(uiColor: .tertiarySystemBackground)
    }

    private var primaryText: Color {
        .primary
    }

    private var secondaryText: Color {
        .secondary
    }

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    header
                    profileCard
                    preferencesSection
                    supportSection
                    aboutSection
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 22)
                .padding(.bottom, 110)
            }
        }
        .sheet(isPresented: $showingEditProfile) {
            editProfileSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showingAppearance) {
            appearanceSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showingAbout) {
            informationSheet(
                title: "About Spectrum",
                subtitle: "Your creative color workspace",
                symbol: "paintpalette.fill",
                description: "Spectrum helps you explore color relationships, create beautiful palettes, and check contrast for more accessible designs."
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showingHelp) {
            informationSheet(
                title: "Help & Tips",
                subtitle: "Make the most of Spectrum",
                symbol: "questionmark.circle.fill",
                description: "Create palettes from your favorite colors, save useful combinations in your Library, explore harmony relationships, and use Contrast Checker to review text readability."
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
        .alert("Copied", isPresented: $showingCopiedMessage) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("A feedback template has been copied. You can paste it into your message.")
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("YOUR WORKSPACE")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(2.5)
                .foregroundStyle(accentColor)

            Text("Profile")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(primaryText)

            Text("Make Spectrum feel like yours.")
                .font(.system(size: 14))
                .foregroundStyle(secondaryText)
        }
    }

    // MARK: - Profile Card

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 15) {
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "8B7CFF"),
                                    Color(hex: "5B5FEF"),
                                    Color(hex: "3730A3")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)

                    Text(initials)
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(profileName.isEmpty ? "Designer" : profileName)
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundStyle(primaryText)

                    Text("Creative workspace")
                        .font(.system(size: 12))
                        .foregroundStyle(secondaryText)

                    HStack(spacing: 5) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 9, weight: .bold))

                        Text("COLOR EXPLORER")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1)
                    }
                    .foregroundStyle(accentColor)
                }

                Spacer(minLength: 0)

                Button {
                    showingEditProfile = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(primaryText)
                        .frame(width: 38, height: 38)
                        .background(secondaryCardColor, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit profile")
            }

            Divider()

            HStack(spacing: 8) {
                Image(systemName: "paintpalette")
                    .foregroundStyle(accentColor)

                Text("Every great design starts with color.")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(secondaryText)
            }
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 24)
                .fill(cardColor)
                .overlay {
                    LinearGradient(
                        colors: [
                            accentColor.opacity(colorScheme == .dark ? 0.13 : 0.08),
                            .clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }

    private var initials: String {
        let words = profileName.split(separator: " ")
        let result = words.prefix(2).compactMap(\.first)
        return result.isEmpty ? "D" : String(result).uppercased()
    }

    // MARK: - Preferences

    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle(
                "Preferences",
                subtitle: "Make it work your way"
            )

            VStack(spacing: 0) {
                settingsButton(
                    icon: "circle.lefthalf.filled",
                    title: "Appearance",
                    subtitle: appearanceLabel,
                    tint: "8B7CFF"
                ) {
                    showingAppearance = true
                }

                rowDivider

                settingsToggle(
                    icon: "waveform",
                    title: "Haptic feedback",
                    subtitle: "Touch feedback throughout the app",
                    tint: "60A5FA",
                    isOn: $hapticsEnabled
                )

                rowDivider

                settingsToggle(
                    icon: "bell.badge",
                    title: "Notifications",
                    subtitle: "App notification preference",
                    tint: "FBBF24",
                    isOn: $notificationsEnabled
                )
            }
            .padding(.horizontal, 15)
            .background(cardColor, in: RoundedRectangle(cornerRadius: 21))
            .overlay {
                RoundedRectangle(cornerRadius: 21)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
    }

    private var appearanceLabel: String {
        switch appearanceMode {
        case "light": return "Light"
        case "dark": return "Dark"
        default: return "System"
        }
    }

    // MARK: - Support

    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle(
                "Support",
                subtitle: "A little help goes a long way"
            )

            VStack(spacing: 0) {
                settingsButton(
                    icon: "questionmark.circle",
                    title: "Help & tips",
                    subtitle: "Learn how to use Spectrum",
                    tint: "34D399"
                ) {
                    showingHelp = true
                }

                rowDivider

                settingsButton(
                    icon: "envelope",
                    title: "Send feedback",
                    subtitle: "Copy a feedback template",
                    tint: "F472B6"
                ) {
                    UIPasteboard.general.string =
                        "Spectrum feedback:\n\nApp version: 1.0\n\nFeedback:"

                    showingCopiedMessage = true
                }
            }
            .padding(.horizontal, 15)
            .background(cardColor, in: RoundedRectangle(cornerRadius: 21))
            .overlay {
                RoundedRectangle(cornerRadius: 21)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle("About", subtitle: "The details")

            VStack(spacing: 0) {
                settingsButton(
                    icon: "info.circle",
                    title: "About Spectrum",
                    subtitle: "Your creative color workspace",
                    tint: "8B7CFF"
                ) {
                    showingAbout = true
                }

                rowDivider

                HStack(spacing: 12) {
                    settingsIcon("number", tint: "38BDF8")

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Version")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(primaryText)

                        Text("Spectrum Studio · 1.0")
                            .font(.system(size: 11))
                            .foregroundStyle(secondaryText)
                    }

                    Spacer()

                    Text("BETA")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(accentColor)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(accentColor.opacity(0.12), in: Capsule())
                }
                .padding(.vertical, 14)
            }
            .padding(.horizontal, 15)
            .background(cardColor, in: RoundedRectangle(cornerRadius: 21))
            .overlay {
                RoundedRectangle(cornerRadius: 21)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
    }

    // MARK: - Reusable Rows

    private var rowDivider: some View {
        Divider()
            .padding(.leading, 48)
    }

    private func settingsButton(
        icon: String,
        title: String,
        subtitle: String,
        tint: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                settingsIcon(icon, tint: tint)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(primaryText)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(secondaryText)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(secondaryText.opacity(0.7))
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func settingsToggle(
        icon: String,
        title: String,
        subtitle: String,
        tint: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            settingsIcon(icon, tint: tint)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(primaryText)

                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(secondaryText)
            }

            Spacer(minLength: 4)

            Toggle(title, isOn: isOn)
                .labelsHidden()
                .tint(accentColor)
                .scaleEffect(0.85, anchor: .trailing)
        }
        .padding(.vertical, 12)
    }

    private func settingsIcon(
        _ name: String,
        tint: String
    ) -> some View {
        Image(systemName: name)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color(hex: tint))
            .frame(width: 36, height: 36)
            .background(
                Color(hex: tint).opacity(0.12),
                in: RoundedRectangle(cornerRadius: 11)
            )
    }

    private func sectionTitle(
        _ title: String,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(primaryText)

            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(secondaryText)
        }
    }

    // MARK: - Edit Profile Sheet

    private var editProfileSheet: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 18) {
                    Text("What should we call you?")
                        .font(.system(size: 14))
                        .foregroundStyle(secondaryText)

                    TextField("Your name", text: $profileName)
                        .font(.system(size: 17, weight: .medium))
                        .padding(15)
                        .background(secondaryCardColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(primaryText)
                        .textInputAutocapitalization(.words)

                    Text("Your name is saved on this device.")
                        .font(.system(size: 11))
                        .foregroundStyle(secondaryText)

                    Spacer()
                }
                .padding(22)
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        profileName = profileName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if profileName.isEmpty {
                            profileName = "Dharti"
                        }
                        showingEditProfile = false
                    }
                    .tint(accentColor)
                }
            }
        }
    }

    // MARK: - Appearance Sheet

    private var appearanceSheet: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()

                VStack(spacing: 12) {
                    appearanceOption(
                        title: "System",
                        subtitle: "Follow your device settings",
                        icon: "iphone",
                        value: "system"
                    )

                    appearanceOption(
                        title: "Light",
                        subtitle: "A bright, clean workspace",
                        icon: "sun.max.fill",
                        value: "light"
                    )

                    appearanceOption(
                        title: "Dark",
                        subtitle: "Easy on the eyes",
                        icon: "moon.fill",
                        value: "dark"
                    )

                    Spacer(minLength: 0)
                }
                .padding(20)
                .padding(.top, 10)
            }
            .navigationTitle("Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showingAppearance = false
                    }
                    .tint(accentColor)
                }
            }
        }
    }

    private func appearanceOption(
        title: String,
        subtitle: String,
        icon: String,
        value: String
    ) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                appearanceMode = value
            }
        } label: {
            HStack(spacing: 13) {
                settingsIcon(icon, tint: "A78BFA")

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(primaryText)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(secondaryText)
                }

                Spacer()

                if appearanceMode == value {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(accentColor)
                }
            }
            .padding(13)
            .background(secondaryCardColor, in: RoundedRectangle(cornerRadius: 16))
            .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Information Sheets

    private func informationSheet(
        title: String,
        subtitle: String,
        symbol: String,
        description: String
    ) -> some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()

                VStack(spacing: 17) {
                    Image(systemName: symbol)
                        .font(.system(size: 35))
                        .foregroundStyle(accentColor)
                        .frame(width: 78, height: 78)
                        .background(accentColor.opacity(0.13))
                        .clipShape(RoundedRectangle(cornerRadius: 24))

                    Text(subtitle)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(primaryText)

                    Text(description)
                        .font(.system(size: 13))
                        .foregroundStyle(secondaryText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 8)

                    Spacer(minLength: 0)
                }
                .padding(25)
                .padding(.top, 12)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        if title == "About Spectrum" {
                            showingAbout = false
                        } else {
                            showingHelp = false
                        }
                    }
                    .tint(accentColor)
                }
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: 7) {
            HStack(spacing: 5) {
                Image(systemName: "paintpalette.fill")
                    .foregroundStyle(accentColor)

                Text("Made for people who love color.")
                    .foregroundStyle(secondaryText)
            }
            .font(.system(size: 11, weight: .medium))

            Text("SPECTRUM STUDIO")
                .font(.system(size: 9, weight: .bold))
                .tracking(2.5)
                .foregroundStyle(secondaryText.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 3)
    }
}

#Preview {
    MoreView()
}
