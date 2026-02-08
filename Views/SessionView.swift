import SwiftUI

struct SessionView: View {
    let profile: KidProfile
    @StateObject private var viewModel: SessionViewModel

    init(profile: KidProfile) {
        self.profile = profile
        _viewModel = StateObject(wrappedValue: SessionViewModel(profile: profile))
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            VStack(spacing: 16) {
                if viewModel.isFinished {
                    ResultsView(profileID: profile.id, summary: viewModel.summary())
                } else {
                    header
                    QuestionCard(question: viewModel.currentQuestion)
                    optionsGrid
                    feedback
                    Spacer()
                    Button("End Session") {
                        viewModel.stopSession()
                    }
                    .foregroundColor(.red)
                    .padding(.bottom, 12)
                }
            }
            .padding()
        }
        .navigationTitle("Session")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Time Left")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(formatTime(viewModel.remainingSeconds))
                    .font(.title2.bold())
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("Score")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(viewModel.totalCorrect)/\(viewModel.totalAnswered)")
                    .font(.title3.bold())
            }
        }
    }

    private var optionsGrid: some View {
        VStack(spacing: 12) {
            ForEach(Array(viewModel.currentQuestion.options.enumerated()), id: \.offset) { idx, option in
                Button {
                    viewModel.submitAnswer(index: idx)
                } label: {
                    Text(option.text)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var feedback: some View {
        Group {
            if let correct = viewModel.lastAnswerCorrect {
                Text(correct ? "Correct!" : "Try this one next time.")
                    .font(.subheadline)
                    .foregroundColor(correct ? .green : .red)
            } else {
                Text("Answer to continue")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let min = seconds / 60
        let sec = seconds % 60
        return String(format: "%d:%02d", min, sec)
    }
}

struct QuestionCard: View {
    let question: Question

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.domain.title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(question.prompt)
                .font(.title3.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    NavigationStack {
        SessionView(profile: LocalStore.preview().profiles[0])
            .environmentObject(LocalStore.preview())
    }
}
