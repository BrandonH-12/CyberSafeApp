import SwiftUI

struct ModuleResultsView: View {
    let module: LearningModule
    let progress: ModuleProgress

    var accentColor: Color { Color(hex: module.accentColor.hex) }

    var improvementColor: Color {
        guard let imp = progress.improvement else { return .secondary }
        if imp > 0 { return .green }
        if imp < 0 { return .red }
        return .secondary
    }

    var improvementMessage: String {
        guard let imp = progress.improvement else { return "" }
        if imp > 20 { return "Excellent improvement! 🎉" }
        if imp > 0 { return "Good work — you improved! 👍" }
        if imp == 0 { return "You held steady — keep practising!" }
        return "No worries — review the slides and try again."
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // Score comparison card
                VStack(spacing: 20) {
                    Text("Your Results")
                        .font(.title2.bold())

                    HStack(spacing: 24) {
                        ScoreCircle(label: "Pre-Test", score: progress.preTestScore ?? 0, color: .secondary)
                        Image(systemName: "arrow.right")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                        ScoreCircle(label: "Post-Test", score: progress.postTestScore ?? 0, color: accentColor)
                    }

                    // Improvement badge
                    if let imp = progress.improvement {
                        HStack(spacing: 8) {
                            Image(systemName: imp >= 0 ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                                .font(.title3)
                            Text(progress.improvementLabel)
                                .font(.title3.bold())
                            Text("improvement")
                                .font(.body)
                        }
                        .padding(14)
                        .background(improvementColor.opacity(0.12))
                        .foregroundStyle(improvementColor)
                        .clipShape(Capsule())
                    }

                    Text(improvementMessage)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                // Answer review
                VStack(alignment: .leading, spacing: 12) {
                    Text("Answer Comparison")
                        .font(.title2.bold())
                        .padding(.horizontal)

                    ForEach(module.quiz) { question in
                        AnswerReviewRow(
                            question: question,
                            preAnswer: progress.preTestAnswers[question.id],
                            postAnswer: progress.postTestAnswers[question.id]
                        )
                        .padding(.horizontal)
                    }
                }

                Spacer(minLength: 20)
            }
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .navigationBarBackButtonHidden(false)
    }
}

// MARK: - Score Circle

struct ScoreCircle: View {
    let label: String
    let score: Int
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                    .frame(width: 90, height: 90)
                Circle()
                    .trim(from: 0, to: Double(score) / 100)
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(-90))
                Text("\(score)%")
                    .font(.title3.bold())
                    .foregroundStyle(color)
            }
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Answer Review Row

struct AnswerReviewRow: View {
    let question: QuizQuestion
    let preAnswer: Int?
    let postAnswer: Int?

    var preCorrect: Bool { preAnswer == question.correctIndex }
    var postCorrect: Bool { postAnswer == question.correctIndex }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question.question)
                .font(.subheadline.bold())

            HStack(spacing: 0) {
                // Pre-test answer
                VStack(alignment: .leading, spacing: 4) {
                    Label("Pre-test", systemImage: preCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.caption.bold())
                        .foregroundStyle(preCorrect ? .green : .red)
                    if let pre = preAnswer {
                        Text(question.options[pre])
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider().frame(height: 40)

                // Post-test answer
                VStack(alignment: .leading, spacing: 4) {
                    Label("Post-test", systemImage: postCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.caption.bold())
                        .foregroundStyle(postCorrect ? .green : .red)
                    if let post = postAnswer {
                        Text(question.options[post])
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 12)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
