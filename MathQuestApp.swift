import SwiftUI

@main
struct MathQuestApp: App {
    @StateObject private var store = LocalStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
