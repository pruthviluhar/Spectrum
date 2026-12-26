import SwiftData
import SwiftUI

extension EnvironmentValues {
    @Entry var studioAccount: StudioAccount? = nil
}

struct AppEntryView: View {
    @AppStorage("appearanceMode", store: SpectrumAppearance.preferences) private var appearance = "system"
    @State private var route = AppRouter.splash
    @State private var workspace: Workspace?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch route {
            case .splash:
                SplashView()
                    .task {
                        do {
                            try await Task.sleep(for: .seconds(reduceMotion ? 0.65 : 1.35))
                            route = .onboarding
                        } catch { return }
                    }
            case .onboarding:
                OnboardingView { route = .account }
            case .account:
                AccountView { account in
                    workspace = try Workspace(account: account)
                    route = .studio
                }
            case .studio:
                if let workspace {
                    MainTabView {
                        route = .account
                        self.workspace = nil
                    }
                    .environment(\.studioAccount, workspace.account)
                    .defaultAppStorage(workspace.defaults)
                    .modelContainer(workspace.container)
                }
            }
        }
        .preferredColorScheme(
            route == .splash || route == .onboarding
                ? .dark : SpectrumAppearance(rawValue: appearance)?.colorScheme
        )
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: route)
    }
}

struct Workspace {
    let account: StudioAccount?
    let defaults: UserDefaults
    let container: ModelContainer

    init(account: StudioAccount?) throws {
        self.account = account
        let testing = ProcessInfo.processInfo.arguments.contains("-spectrumUITesting")
        let config: ModelConfiguration
        if let account {
            guard let preferences = account.defaults else { throw LocalAccounts.Issue.unavailable }
            defaults = preferences
            if preferences.string(forKey: "profileName") == nil {
                preferences.set(account.name, forKey: "profileName")
            }
            config = ModelConfiguration(
                account.id.uuidString, isStoredInMemoryOnly: testing, cloudKitDatabase: .none)
        } else {
            defaults = testing ? (UserDefaults(suiteName: "Spectrum.UIAutomation") ?? .standard) : .standard
            config = ModelConfiguration(isStoredInMemoryOnly: testing)
        }
        container = try ModelContainer(for: SpectrumPalette.self, configurations: config)
    }
}

#Preview { AppEntryView() }
