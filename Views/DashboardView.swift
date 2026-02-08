import SwiftUI

struct DashboardView: View {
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
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(profile.name)
                                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                            Text("\(profile.displayGrade) • Daily \(profile.targetMinutes) min")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        VStack {
                            Text("Streak")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(profile.streakCount)")
                                .font(.title)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Skill Levels")
                            .font(.headline)
                        ForEach(Domain.allCases) { domain in
                            SkillBar(title: domain.title, value: profile.skillLevels[domain] ?? 0.3, color: domain.color)
                        }
                    }

                    NavigationLink {
                        SessionView(profile: profile)
                    } label: {
                        Text("Start 30‑Minute Session")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.accent)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    NavigationLink {
                        ProgressViewScreen(profileID: profileID)
                    } label: {
                        Text("View Progress")
                            .font(.subheadline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SkillBar: View {
    let title: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.subheadline)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color)
                        .frame(width: geo.size.width * max(0.05, value))
                }
            }
            .frame(height: 12)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardView(profileID: LocalStore.preview().profiles[0].id)
            .environmentObject(LocalStore.preview())
    }
}
