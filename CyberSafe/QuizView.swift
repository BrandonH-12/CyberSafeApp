import SwiftUI

struct QuizView: View {
    let module: LearningModule
    let isPreTest: Bool
    let questions: [QuizQuestion]
    let onComplete: (Int, [String: Int]) -> Void   // score (0–100), answers

    @State private var currentIndex = 0
    @State private var selectedAnswer: Int? = nil
    @State private var showExplanation = false
    @State private var answers: [String: Int] = [:]   // questionId -> chosen index
    @State private var correctCount = 0

    var question: QuizQuestion { questions[currentIndex] }
    var isLast: Bool { currentIndex == questions.count - 1 }
    var accentColor: Color { Color(hex: module.accentColor.hex) }

    var body: some View {
        VStack(spacing: 0) {

            // Progress bar
            ProgressBar(current: currentIndex + 1, total: questions.count, color: accentColor)
                .padding(.horizontal)
                .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Label
                    Text(isPreTest ? "Pre-Test · Question \(currentIndex + 1) of \(questions.count)" : "Post-Test · Question \(currentIndex + 1) of \(questions.count)")
                        .font(.subheadline.bold())
                        .foregroundStyle(accentColor)
                        .padding(.top, 4)

                    // Question
                    Text(question.question)
                        .font(.title3.bold())
                        .fixedSize(horizontal: false, vertical: true)

                    // Answer options
                    VStack(spacing: 12) {
                        ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                            AnswerButton(
                                text: option,
                                state: answerState(for: index),
                                action: { selectAnswer(index) }
                            )
                        }
                    }

                    // Explanation (shown after answering)
                    if showExplanation {
                        ExplanationCard(
                            correct: selectedAnswer == question.correctIndex,
                            explanation: question.explanation
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Spacer(minLength: 20)
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
            }

            // Next / Finish button
            if showExplanation {
                Button(action: advance) {
                    Text(isLast ? "Finish Quiz" : "Next Question")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
                .background(
                    Color(.systemBackground)
                        .shadow(color: .black.opacity(0.06), radius: 8, y: -4)
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showExplanation)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Logic

    func selectAnswer(_ index: Int) {
        guard selectedAnswer == nil else { return }
        selectedAnswer = index
        answers[question.id] = index
        if index == question.correctIndex { correctCount += 1 }
        withAnimation { showExplanation = true }
    }

    func advance() {
        if isLast {
            let score = Int((Double(correctCount) / Double(questions.count)) * 100)
            onComplete(score, answers)
        } else {
            currentIndex += 1
            selectedAnswer = nil
            showExplanation = false
        }
    }

    func answerState(for index: Int) -> AnswerState {
        guard let selected = selectedAnswer else { return .idle }
        if index == question.correctIndex { return .correct }
        if index == selected { return .wrong }
        return .idle
    }
}

// MARK: - Answer Button

enum AnswerState { case idle, correct, wrong }

struct AnswerButton: View {
    let text: String
    let state: AnswerState
    let action: () -> Void

    var bgColor: Color {
        switch state {
        case .idle:    return Color(.secondarySystemBackground)
        case .correct: return .green.opacity(0.15)
        case .wrong:   return .red.opacity(0.15)
        }
    }

    var borderColor: Color {
        switch state {
        case .idle:    return Color.clear
        case .correct: return .green
        case .wrong:   return .red
        }
    }

    var icon: String? {
        switch state {
        case .idle:    return nil
        case .correct: return "checkmark.circle.fill"
        case .wrong:   return "xmark.circle.fill"
        }
    }

    var iconColor: Color {
        state == .correct ? .green : .red
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(text)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(iconColor)
                }
            }
            .padding(16)
            .background(bgColor)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(state != .idle)
    }
}

// MARK: - Explanation Card

struct ExplanationCard: View {
    let correct: Bool
    let explanation: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: correct ? "checkmark.seal.fill" : "info.circle.fill")
                    .foregroundStyle(correct ? .green : .orange)
                Text(correct ? "Correct!" : "Not quite — here's why:")
                    .font(.headline)
                    .foregroundStyle(correct ? .green : .orange)
            }
            Text(explanation)
                .font(.body)
                .foregroundStyle(.primary)
        }
        .padding(16)
        .background(correct ? Color.green.opacity(0.08) : Color.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Progress Bar

struct ProgressBar: View {
    let current: Int
    let total: Int
    let color: Color

    var progress: Double { Double(current) / Double(total) }

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text("\(current) / \(total)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.15))
                    Capsule()
                        .fill(color)
                        .frame(width: geo.size.width * progress)
                        .animation(.easeInOut, value: progress)
                }
            }
            .frame(height: 8)
        }
    }
}
