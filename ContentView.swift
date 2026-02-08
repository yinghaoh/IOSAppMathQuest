import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: LocalStore

    var body: some View {
        NavigationStack {
            if store.profiles.isEmpty {
                VStack(spacing: 16) {
                    Text("Setting up profiles...")
                        .font(.title2)
                    ProgressView()
                }
                .onAppear {
                    store.bootstrapDefaultsIfNeeded()
                }
            } else {
                ProfilePickerView()
            }
        }
    }
}

#Preview {
    RootView()
        .environmentObject(LocalStore.preview())
}
