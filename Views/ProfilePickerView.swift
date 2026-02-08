import SwiftUI

struct ProfilePickerView: View {
    @EnvironmentObject private var store: LocalStore

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("MathQuest")
                    .font(AppTheme.titleFont())
                    .foregroundColor(AppTheme.accent)
                Text("Pick a profile")
                    .font(AppTheme.subtitleFont())
                    .foregroundColor(.secondary)

                List {
                    ForEach(store.profiles) { profile in
                        NavigationLink(value: profile.id) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(profile.name)
                                        .font(.headline)
                                    Text("\(profile.displayGrade) • Daily \(profile.targetMinutes) min")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("Streak \(profile.streakCount)")
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
            }
            .padding(.top, 8)
        }
        .navigationDestination(for: UUID.self) { id in
            DashboardView(profileID: id)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink("Parent Settings") {
                    ParentSettingsView()
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ProfilePickerView()
            .environmentObject(LocalStore.preview())
    }
}
