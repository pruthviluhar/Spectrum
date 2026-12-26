import SwiftUI
import UIKit
import UserNotifications

struct SettingsView: View {
    @Environment(\.studioAccount) private var account

    // MARK: - Settings
    // Keep appearanceMode in sync with SpectrumApp.swift.

    @AppStorage("appearanceMode", store: SpectrumAppearance.preferences)
    private var appearanceMode = "system"

    @AppStorage("spectrumHapticsEnabled")
    private var hapticsEnabled = true

    @AppStorage("spectrumDailyPrompt")
    private var dailyPrompt = false
    @State private var scheduling = false

    @AppStorage("spectrumColorFormat")
    private var colorFormat = "HEX"

    @AppStorage("spectrumShowHex")
    private var showHexValues = true

    @AppStorage("spectrumShowColorNames")
    private var showColorNames = true

    // MARK: - State

    @State private var showResetAlert = false
    @State private var showAbout = false
    @State private var showPrivacy = false
    @State private var showTerms = false
    @State private var showWhatsNew = false
    @State private var showNotificationAlert = false
    @State private var notificationMessage = ""

    private var appearanceName: String {
        switch appearanceMode {
        case "light": "Light"
        case "dark": "Dark"
        default: "System"
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                appearanceSection
                notificationSection
                paletteSection
                dataSection
                privacySection
                aboutSection
                versionSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 35)
        }
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .animation(.easeInOut(duration: 0.2), value: appearanceMode)

        .sheet(isPresented: $showAbout) {
            informationSheet(title: "About Spectrum", text: aboutText)
        }
        .sheet(isPresented: $showPrivacy) {
            informationSheet(title: "Privacy Policy", text: privacyText)
        }
        .sheet(isPresented: $showTerms) {
            informationSheet(title: "Terms & Conditions", text: termsText)
        }
        .sheet(isPresented: $showWhatsNew) {
            informationSheet(title: "What's New", text: whatsNewText)
        }

        .alert("Reset Spectrum Settings?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset Settings", role: .destructive) {
                resetSettings()
            }
        } message: {
            Text(
                "This resets your Spectrum preferences to their default values. Your saved palettes are not deleted."
            )
        }

        .alert("Notifications", isPresented: $showNotificationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(notificationMessage)
        }
    }
}

// MARK: - Appearance

extension SettingsView {

    fileprivate var appearanceSection: some View {
        settingsSection(title: "Appearance", icon: "paintbrush.fill") {
            VStack(spacing: 0) {
                settingRow(
                    icon: "circle.lefthalf.filled",
                    title: "Appearance",
                    subtitle: appearanceName
                ) {
                    Picker("Appearance", selection: $appearanceMode) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.menu)
                    .accessibilityIdentifier("settings.theme")
                    .tint(.accentColor)
                }

                divider

                toggleRow(
                    icon: "hand.tap.fill",
                    title: "Haptic Feedback",
                    subtitle: "Feel feedback when interacting with Spectrum",
                    isOn: $hapticsEnabled
                ) {
                    if hapticsEnabled {
                        UIImpactFeedbackGenerator(style: .medium)
                            .impactOccurred()
                    }
                }
            }
        }
    }
}

// MARK: - Notifications

extension SettingsView {

    fileprivate var notificationSection: some View {
        settingsSection(title: "Notifications", icon: "bell.fill") {
            toggleRow(
                icon: "bell", title: "Daily palette reminder",
                subtitle: "A creative prompt at 10 AM local time", isOn: $dailyPrompt
            ) {
                updateReminder()
            }.disabled(scheduling)
        }
    }

    fileprivate func updateReminder() {
        let center = UNUserNotificationCenter.current()
        let identifier = account.map { "spectrum.daily." + $0.id.uuidString } ?? "spectrum.daily"
        guard dailyPrompt else {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }
        scheduling = true
        Task { @MainActor in
            defer { scheduling = false }
            do {
                guard try await center.requestAuthorization(options: [.alert, .sound]) else {
                    dailyPrompt = false
                    notificationMessage = "Allow notifications in system Settings to use reminders."
                    showNotificationAlert = true
                    return
                }
                guard dailyPrompt else { return }
                let content = UNMutableNotificationContent()
                content.title = "Your daily palette"
                content.body = "Open Spectrum to explore today’s colors."
                content.sound = .default
                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: DateComponents(hour: 10, minute: 0), repeats: true)
                try await center.add(
                    UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
                if !dailyPrompt { center.removePendingNotificationRequests(withIdentifiers: [identifier]) }
            } catch {
                dailyPrompt = false
                notificationMessage = error.localizedDescription
                showNotificationAlert = true
            }
        }
    }
}

// MARK: - Palette Preferences

extension SettingsView {

    fileprivate var paletteSection: some View {
        settingsSection(title: "Palette Preferences", icon: "paintpalette.fill") {
            VStack(spacing: 0) {
                settingRow(
                    icon: "number",
                    title: "Color Format",
                    subtitle: "Preferred color code format"
                ) {
                    Picker("Color Format", selection: $colorFormat) {
                        Text("HEX").tag("HEX")
                        Text("RGB").tag("RGB")
                        Text("HSL").tag("HSL")
                    }
                    .pickerStyle(.menu)
                    .tint(.accentColor)
                }

                divider

                toggleRow(
                    icon: "number.square",
                    title: "Show HEX Values",
                    subtitle: "Display HEX codes on palette colors",
                    isOn: $showHexValues
                )

                divider

                toggleRow(
                    icon: "textformat",
                    title: "Show Color Names",
                    subtitle: "Display names alongside colors",
                    isOn: $showColorNames
                )
            }
        }
    }
}

// MARK: - Data

extension SettingsView {

    fileprivate var dataSection: some View {
        settingsSection(title: "Data & Preferences", icon: "externaldrive.fill") {
            actionRow(
                icon: "arrow.counterclockwise",
                title: "Reset Settings",
                tint: .red
            ) {
                showResetAlert = true
            }
        }
    }

    fileprivate func resetSettings() {
        appearanceMode = "system"
        hapticsEnabled = true
        dailyPrompt = false
        updateReminder()
        colorFormat = "HEX"
        showHexValues = true
        showColorNames = true
    }
}

// MARK: - Privacy

extension SettingsView {

    fileprivate var privacySection: some View {
        settingsSection(title: "Privacy", icon: "lock.shield.fill") {
            VStack(spacing: 0) {
                actionRow(icon: "hand.raised.fill", title: "Privacy Policy") {
                    showPrivacy = true
                }

                divider

                actionRow(icon: "doc.text.fill", title: "Terms & Conditions") {
                    showTerms = true
                }
            }
        }
    }
}

// MARK: - About

extension SettingsView {

    fileprivate var aboutSection: some View {
        settingsSection(title: "About", icon: "info.circle.fill") {
            VStack(spacing: 0) {
                actionRow(icon: "info.circle", title: "About Spectrum") {
                    showAbout = true
                }

                divider

                actionRow(icon: "sparkles", title: "What's New") {
                    showWhatsNew = true
                }
            }
        }
    }

    fileprivate var versionSection: some View {
        VStack(spacing: 5) {
            SpectrumLogoView()

            Text("Spectrum")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Text("Color Palette Tool for Designers")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            Text("Version 1.0.0")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 5)
    }
}

// MARK: - Reusable UI

extension SettingsView {

    fileprivate func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.tint)

                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }

            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, 15)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
    }

    fileprivate func settingRow<Control: View>(
        icon: String,
        title: String,
        subtitle: String,
        @ViewBuilder control: () -> Control
    ) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.tint)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)
            control()
        }
        .padding(.vertical, 14)
    }

    fileprivate func toggleRow(
        icon: String,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        onChange: (() -> Void)? = nil
    ) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.tint)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Toggle(title, isOn: isOn)
                .labelsHidden()
                .tint(.accentColor)
                .onChange(of: isOn.wrappedValue) {
                    onChange?()
                }
        }
        .padding(.vertical, 10)
    }

    fileprivate func actionRow(
        icon: String,
        title: String,
        tint: Color = .accentColor,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 30)

                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tint == .red ? .red : .primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    fileprivate var divider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.07))
            .frame(height: 1)
    }
}

// MARK: - Information Sheets

extension SettingsView {

    fileprivate var aboutText: String {
        """
        Spectrum is a color palette tool designed to help you explore, create and organize colors.

        Create palettes, explore color combinations and use your colors in design projects.

        Spectrum is built to make working with color simple and intuitive.
        """
    }

    fileprivate var privacyText: String {
        """
        Privacy Policy

        Spectrum stores preferences such as appearance, color format and display options on your device using app preferences.

        Notification permission is requested only when you enable notification-related settings.

        Palettes and tags are stored locally. Each device account has its own library. Login uses a password verifier in the device Keychain. Spectrum does not send your email or password to a server. Spectrum processes photos on your device. For palette extraction it saves the colors. For a profile cover it stores a resized copy locally until you replace it or choose a preset. Sharing or exporting sends only the content you choose to the destination you select.
        """
    }

    fileprivate var termsText: String {
        """
        Terms & Conditions

        Spectrum is provided as a color palette and design utility.

        You are responsible for reviewing color choices and ensuring they meet the requirements of your projects.

        Features may change as the application is updated.

        """
    }

    fileprivate var whatsNewText: String {
        """
        What's New

        Version 1.0.0

        • Create and organize color palettes.
        • Explore colors and combinations.
        • Customize the app's appearance.
        • Configure your palette display preferences.

        More features will be added in future updates.
        """
    }

    fileprivate func informationSheet(title: String, text: String) -> some View {
        NavigationStack {
            ScrollView {
                Text(text)
                    .font(.system(size: 14))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            }
            .background(Color(uiColor: .systemBackground).ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        switch title {
                        case "About Spectrum":
                            showAbout = false
                        case "Privacy Policy":
                            showPrivacy = false
                        case "Terms & Conditions":
                            showTerms = false
                        default:
                            showWhatsNew = false
                        }
                    }
                }
            }
        }
        .presentationCornerRadius(24)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SettingsView()
    }
}
