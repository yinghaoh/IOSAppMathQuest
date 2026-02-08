import SwiftUI

struct ResultsView: View {
    @EnvironmentObject private var store: LocalStore
    @Environment(\.dismiss) private var dismiss
    let profileID: UUID
    let summary: SessionSummary
    @State private var didSave = false

    var body: some View {
        let accuracy = summary.total == 0 ? 0 : Double(summary.correct) / Double(summary.total)
        ZStack {
            AppTheme.background.ignoresSafeArea()
            VStack(spacing: 16) {
                ZStack {
                    if accuracy >= 0.8 {
                        RewardBurstView()
                            .frame(width: 200, height: 200)
                    }
                    VStack(spacing: 6) {
                        Text(accuracy >= 0.8 ? "Amazing!" : "Session Complete")
                            .font(.title.bold())
                        Text(accuracy >= 0.8 ? "You earned a star burst" : "Nice effort today")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                HStack {
                    VStack {
                        Text("Score")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(summary.correct)/\(summary.total)")
                            .font(.title2.bold())
                    }
                    Spacer()
                    VStack {
                        Text("Avg Time")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1fs", summary.avgTimeSeconds))
                            .font(.title3.bold())
                    }
                    Spacer()
                    VStack {
                        Text("Minutes")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(summary.minutes)")
                            .font(.title2.bold())
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Domain Breakdown")
                        .font(.headline)
                    ForEach(Domain.allCases) { domain in
                        let stats = summary.domainStats[domain]
                        HStack {
                            Text(domain.title)
                            Spacer()
                            if let stats {
                                Text("\(stats.correct)/\(stats.total)")
                                    .foregroundColor(.secondary)
                            } else {
                                Text("0/0")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                Button("Back to Dashboard") {
                    dismiss()
                }
                .padding(.top, 12)
            }
            .padding()
        }
        .onAppear {
            guard !didSave else { return }
            didSave = true
            store.recordSession(profileID: profileID, summary: summary)
            applySkillUpdates()
        }
    }

    private func applySkillUpdates() {
        for (domain, stats) in summary.domainStats {
            guard stats.total > 0 else { continue }
            let accuracy = Double(stats.correct) / Double(stats.total)
            let old = store.profiles.first(where: { $0.id == profileID })?.skillLevels[domain] ?? 0.5
            let updated = AdaptiveEngine.updatedSkillLevel(old: old, accuracy: accuracy, avgTime: stats.avgTimeSeconds)
            store.updateSkill(profileID: profileID, domain: domain, newLevel: updated)
        }
    }
}

#Preview {
    ResultsView(
        profileID: LocalStore.preview().profiles[0].id,
        summary: SessionSummary(minutes: 30, correct: 12, total: 15, avgTimeSeconds: 9.4, domainStats: [:])
    )
    .environmentObject(LocalStore.preview())
}
