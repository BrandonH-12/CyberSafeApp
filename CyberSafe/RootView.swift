import SwiftUI

struct RootView: View {
    @EnvironmentObject var userStore: UserStore

    var body: some View {
        if userStore.currentProfile != nil {
            MainTabView()
        } else {
            ProfileSelectionView()
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Learn", systemImage: "book.fill")
                }

            ProgressTabView()
                .tabItem {
                    Label("My Progress", systemImage: "chart.bar.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .tint(.blue)
    }
}
