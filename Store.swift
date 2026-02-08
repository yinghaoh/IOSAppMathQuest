import Foundation
import SwiftUI

final class LocalStore: ObservableObject {
    @Published private(set) var profiles: [KidProfile] = []

    private let fileURL: URL
    private let calendar = Calendar.current

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.fileURL = docs.appendingPathComponent("mathquest_profiles.json")
        load()
    }

    static func preview() -> LocalStore {
        let store = LocalStore()
        store.profiles = DefaultProfiles.make()
        return store
    }

    func bootstrapDefaultsIfNeeded() {
        if profiles.isEmpty {
            profiles = DefaultProfiles.make()
            save()
        }
    }

    func updateProfile(_ profile: KidProfile) {
        if let idx = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[idx] = profile
        }
        save()
    }

    func recordSession(profileID: UUID, summary: SessionSummary) {
        guard var profile = profiles.first(where: { $0.id == profileID }) else { return }

        let now = Date()
        let session = SessionRecord(
            id: UUID(),
            date: now,
            minutes: summary.minutes,
            correct: summary.correct,
            total: summary.total,
            avgTimeSeconds: summary.avgTimeSeconds,
            domainStats: summary.domainStats
        )

        profile.sessions.insert(session, at: 0)

        if let last = profile.lastSessionDate {
            if calendar.isDateInToday(last) {
                profile.streakCount = max(profile.streakCount, 1)
            } else if calendar.isDateInYesterday(last) {
                profile.streakCount += 1
            } else {
                profile.streakCount = 1
            }
        } else {
            profile.streakCount = 1
        }

        profile.lastSessionDate = now
        updateProfile(profile)
    }

    func updateSkill(profileID: UUID, domain: Domain, newLevel: Double) {
        guard var profile = profiles.first(where: { $0.id == profileID }) else { return }
        profile.skillLevels[domain] = newLevel
        updateProfile(profile)
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([KidProfile].self, from: data) {
            profiles = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(profiles) {
            try? data.write(to: fileURL, options: [.atomic])
        }
    }
}

enum DefaultProfiles {
    static func make() -> [KidProfile] {
        let kidA = KidProfile(
            id: UUID(),
            name: "Kid 9",
            gradeLevel: 5,
            targetMinutes: 30,
            skillLevels: initialSkills(base: 0.48),
            streakCount: 0,
            lastSessionDate: nil,
            sessions: []
        )

        let kidB = KidProfile(
            id: UUID(),
            name: "Kid 12",
            gradeLevel: 8,
            targetMinutes: 30,
            skillLevels: initialSkills(base: 0.65),
            streakCount: 0,
            lastSessionDate: nil,
            sessions: []
        )

        return [kidA, kidB]
    }

    private static func initialSkills(base: Double) -> [Domain: Double] {
        var dict: [Domain: Double] = [:]
        for domain in Domain.allCases {
            dict[domain] = base
        }
        return dict
    }
}
