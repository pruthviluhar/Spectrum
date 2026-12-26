import SwiftUI

struct MainTabView: View {
    let leaveStudio: () -> Void
    @State private var create = false
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            Tab("Home", systemImage: "house.fill", value: 0) {
                NavigationStack { HomeView(create: $create, tab: $tab) }
            }
            Tab("Library", systemImage: "square.grid.2x2.fill", value: 1) {
                NavigationStack { PaletteLibraryView() }
            }
            Tab("Explore", systemImage: "safari.fill", value: 2) {
                NavigationStack { ExploreView() }
            }
            Tab("Profile", systemImage: "person.crop.circle.fill", value: 3) {
                ProfileView(leaveStudio: leaveStudio)
            }
        }
        .sheet(isPresented: $create) { NavigationStack { PaletteCreatorView() } }
    }
}
