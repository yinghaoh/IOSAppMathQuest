import Foundation
import SwiftUI

enum Domain: String, Codable, CaseIterable, Identifiable, Hashable {
    case fractions
    case decimals
    case wordProblems
    case logic

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fractions: return "Fractions"
        case .decimals: return "Decimals"
        case .wordProblems: return "Word Problems"
        case .logic: return "Logic"
        }
    }

    var color: Color {
        switch self {
        case .fractions: return Color.blue
        case .decimals: return Color.green
        case .wordProblems: return Color.orange
        case .logic: return Color.pink
        }
    }
}

struct KidProfile: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var gradeLevel: Int
    var targetMinutes: Int
    var skillLevels: [Domain: Double]
    var streakCount: Int
    var lastSessionDate: Date?
    var sessions: [SessionRecord]

    var displayGrade: String { "Grade \(gradeLevel)" }
}

struct SessionRecord: Identifiable, Codable, Hashable {
    var id: UUID
    var date: Date
    var minutes: Int
    var correct: Int
    var total: Int
    var avgTimeSeconds: Double
    var domainStats: [Domain: DomainStats]
}

struct DomainStats: Codable, Hashable {
    var correct: Int
    var total: Int
    var avgTimeSeconds: Double
}

struct Question: Identifiable, Hashable {
    var id = UUID()
    var prompt: String
    var options: [AnswerOption]
    var correctIndex: Int
    var domain: Domain
    var difficulty: Double
    var explanation: String
}

struct AnswerOption: Identifiable, Hashable {
    var id = UUID()
    var text: String
}

struct SessionSummary: Hashable {
    var minutes: Int
    var correct: Int
    var total: Int
    var avgTimeSeconds: Double
    var domainStats: [Domain: DomainStats]
}
