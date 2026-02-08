import SwiftUI

struct ProgressViewScreen: View {
    @EnvironmentObject private var store: LocalStore
    let profileID: UUID

    private var profile: KidProfile {
        store.profiles.first(where: { $0.id == profileID }) ?? DefaultProfiles.make().first!
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Recent Sessions")
                        .font(.headline)

                    if profile.sessions.isEmpty {
                        Text("No sessions yet. Start one from the dashboard.")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(profile.sessions.prefix(10)) { session in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.subheadline)
                                Text("Score \(session.correct)/\(session.total) • \(session.minutes) min")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppTheme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    Text("Skill Levels")
                        .font(.headline)

                    ForEach(Domain.allCases) { domain in
                        SkillBar(title: domain.title, value: profile.skillLevels[domain] ?? 0.3, color: domain.color)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Progress")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ProgressViewScreen(profileID: LocalStore.preview().profiles[0].id)
            .environmentObject(LocalStore.preview())
    }
}
