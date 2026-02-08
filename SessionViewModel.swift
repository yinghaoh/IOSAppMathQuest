import Foundation
import Combine

final class SessionViewModel: ObservableObject {
    @Published var currentQuestion: Question
    @Published var remainingSeconds: Int
    @Published var isFinished: Bool = false
    @Published var lastAnswerCorrect: Bool? = nil
    @Published var totalAnswered: Int = 0
    @Published var totalCorrect: Int = 0

    private(set) var sessionState = SessionState()
    private var timerCancellable: AnyCancellable?
    private var questionStartTime = Date()
    private let profile: KidProfile
    private let totalSeconds: Int

    init(profile: KidProfile) {
        self.profile = profile
        self.totalSeconds = max(300, profile.targetMinutes * 60)
        self.remainingSeconds = self.totalSeconds
        self.currentQuestion = QuestionFactory.generate(domain: .fractions, difficulty: 0.5)
        startTimer()
        nextQuestion()
    }

    deinit {
        timerCancellable?.cancel()
    }

    func stopSession() {
        finish()
    }

    func submitAnswer(index: Int) {
        guard !isFinished else { return }
        let correct = index == currentQuestion.correctIndex
        let elapsed = Date().timeIntervalSince(questionStartTime)

        totalAnswered += 1
        if correct { totalCorrect += 1 }

        var stats = sessionState.domainStats[currentQuestion.domain] ?? DomainStatsRuntime()
        stats.addResult(correct: correct, timeSeconds: elapsed)
        sessionState.domainStats[currentQuestion.domain] = stats
        sessionState.lastDomain = currentQuestion.domain

        lastAnswerCorrect = correct
        questionStartTime = Date()
        nextQuestion()
    }

    func summary() -> SessionSummary {
        let avgTime = averageTime()
        let minutes = Int(round(Double(totalSeconds - remainingSeconds) / 60.0))
        var domainStats: [Domain: DomainStats] = [:]
        for (domain, stats) in sessionState.domainStats {
            domainStats[domain] = DomainStats(
                correct: stats.correct,
                total: stats.total,
                avgTimeSeconds: stats.avgTimeSeconds
            )
        }

        return SessionSummary(
            minutes: max(1, minutes),
            correct: totalCorrect,
            total: totalAnswered,
            avgTimeSeconds: avgTime,
            domainStats: domainStats
        )
    }

    private func nextQuestion() {
        guard !isFinished else { return }
        let domain = AdaptiveEngine.nextDomain(profile: profile, session: sessionState)
        let difficulty = AdaptiveEngine.nextDifficulty(profile: profile, domain: domain, session: sessionState)
        currentQuestion = QuestionFactory.generate(domain: domain, difficulty: difficulty)
    }

    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if self.remainingSeconds > 0 {
                    self.remainingSeconds -= 1
                } else {
                    self.finish()
                }
            }
    }

    private func finish() {
        isFinished = true
        timerCancellable?.cancel()
    }

    private func averageTime() -> Double {
        var totalTime = 0.0
        var totalCount = 0
        for stats in sessionState.domainStats.values {
            totalTime += stats.avgTimeSeconds * Double(stats.total)
            totalCount += stats.total
        }
        return totalCount == 0 ? 0 : totalTime / Double(totalCount)
    }
}
