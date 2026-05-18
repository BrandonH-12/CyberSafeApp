import SwiftUI

@main
struct CyberSafeApp: App {
    @StateObject private var userStore = UserStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(userStore)
        }
    }
}
