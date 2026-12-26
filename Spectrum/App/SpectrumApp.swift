import SwiftUI

@main
struct SpectrumApp: App {

    var body: some Scene {
        WindowGroup {
            AppEntryView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .tint(
                    Color(
                        uiColor: UIColor {
                            $0.userInterfaceStyle == .dark
                                ? UIColor(red: 0.72, green: 0.65, blue: 1, alpha: 1)
                                : UIColor(red: 0.34, green: 0.22, blue: 0.78, alpha: 1)
                        }))
        }
    }
}
