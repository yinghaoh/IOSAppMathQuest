import Foundation

struct AdaptiveEngine {
    static func nextDomain(profile: KidProfile, session: SessionState) -> Domain {
        let sorted = profile.skillLevels.sorted { $0.value < $1.value }
        let weakest = sorted.first?.key ?? Domain.fractions

        if let last = session.lastDomain, last == weakest, Domain.allCases.count > 1 {
            let rotation = Domain.allCases.filter { $0 != last }
            return rotation.randomElement() ?? weakest
        }

        if Double.random(in: 0...1) < 0.7 {
            return weakest
        }

        return Domain.allCases.randomElement() ?? weakest
    }

    static func nextDifficulty(profile: KidProfile, domain: Domain, session: SessionState) -> Double {
        let base = profile.skillLevels[domain] ?? 0.5
        let recent = session.domainStats[domain]
        let accuracy = recent?.accuracy ?? 0.7
        let pace = recent?.avgTimeSeconds ?? 14.0

        var adjusted = base
        if accuracy > 0.8 && pace < 12 { adjusted += 0.06 }
        if accuracy < 0.6 { adjusted -= 0.08 }
        if pace > 20 { adjusted -= 0.05 }

        return clamp(adjusted, min: 0.1, max: 0.95)
    }

    static func updatedSkillLevel(old: Double, accuracy: Double, avgTime: Double) -> Double {
        var delta = 0.0
        if accuracy >= 0.85 { delta += 0.05 }
        if accuracy <= 0.6 { delta -= 0.07 }
        if avgTime < 12 { delta += 0.03 }
        if avgTime > 22 { delta -= 0.04 }
        return clamp(old + delta, min: 0.1, max: 0.98)
    }

    private static func clamp(_ value: Double, min: Double, max: Double) -> Double {
        if value < min { return min }
        if value > max { return max }
        return value
    }
}

struct SessionState {
    var domainStats: [Domain: DomainStatsRuntime] = [:]
    var lastDomain: Domain?
}

struct DomainStatsRuntime {
    var correct: Int = 0
    var total: Int = 0
    var avgTimeSeconds: Double = 0

    var accuracy: Double {
        if total == 0 { return 0 }
        return Double(correct) / Double(total)
    }

    mutating func addResult(correct: Bool, timeSeconds: Double) {
        total += 1
        if correct { self.correct += 1 }
        if total == 1 {
            avgTimeSeconds = timeSeconds
        } else {
            let totalDouble = Double(total)
            avgTimeSeconds = ((avgTimeSeconds * (totalDouble - 1)) + timeSeconds) / totalDouble
        }
    }
}
