import SwiftUI

/// Controls the full flow: Pre-Test → Learning → Post-Test → Results
struct ModuleFlowView: View {
    @EnvironmentObject var userStore: UserStore
    let module: LearningModule

    enum FlowStep {
        case overview
        case preTest
        case learning
        case postTest
        case results
    }

    @State private var step: FlowStep = .overview

    var progress: ModuleProgress? {
        userStore.progressFor(moduleId: module.id)
    }

    // Determine starting step based on saved progress
    var initialStep: FlowStep {
        guard let p = progress else { return .overview }
        if p.isCompleted { return .results }
        if p.learningCompleted { return .postTest }
        if p.preTestScore != nil { return .learning }
        return .overview
    }

    var body: some View {
        Group {
            switch step {
            case .overview:
                ModuleOverviewView(module: module, progress: progress) {
                    step = (progress?.preTestScore != nil) ? .learning : .preTest
                }
            case .preTest:
                QuizView(
                    module: module,
                    isPreTest: true,
                    questions: module.quiz
                ) { score, answers in
                    userStore.savePreTest(moduleId: module.id, score: score, answers: answers)
                    step = .learning
                }
            case .learning:
                LearningView(module: module) {
                    userStore.markLearningComplete(moduleId: module.id)
                    step = .postTest
                }
            case .postTest:
                QuizView(
                    module: module,
                    isPreTest: false,
                    questions: module.quiz
                ) { score, answers in
                    userStore.savePostTest(moduleId: module.id, score: score, answers: answers)
                    step = .results
                }
            case .results:
                ModuleResultsView(module: module, progress: userStore.progressFor(moduleId: module.id)!)
            }
        }
        .onAppear {
            step = initialStep
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(module.title)
    }
}

// MARK: - Module Overview

struct ModuleOverviewView: View {
    let module: LearningModule
    let progress: ModuleProgress?
    let onStart: () -> Void

    var accentColor: Color { Color(hex: module.accentColor.hex) }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {

                // Hero
                VStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(accentColor.opacity(0.12))
                            .frame(width: 100, height: 100)
                        Image(systemName: module.iconName)
                            .font(.system(size: 48))
                            .foregroundStyle(accentColor)
                    }
                    Text(module.title)
                        .font(.largeTitle.bold())
                    Text(module.subtitle)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)

                // How it works
                VStack(alignment: .leading, spacing: 14) {
                    Text("How this module works")
                        .font(.title3.bold())

                    FlowStepRow(number: "1", title: "Pre-Test", description: "Answer \(module.quiz.count) questions to check what you already know.", done: progress?.preTestScore != nil)
                    FlowStepRow(number: "2", title: "Learn", description: "Read through \(module.learningSlides.count) short lesson slides at your own pace.", done: progress?.learningCompleted == true)
                    FlowStepRow(number: "3", title: "Post-Test", description: "Take the same quiz again to measure your improvement.", done: progress?.postTestScore != nil)
                }
                .padding(20)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                // Pre-test score if done
                if let pre = progress?.preTestScore {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                        Text("Pre-test score: \(pre)%")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(16)
                    .background(Color.green.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                }

                Spacer(minLength: 20)

                Button(action: onStart) {
                    Text(buttonLabel)
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
    }

    var buttonLabel: String {
        guard let p = progress else { return "Start Pre-Test" }
        if p.isCompleted { return "View Results" }
        if p.learningCompleted { return "Take Post-Test" }
        if p.preTestScore != nil { return "Continue Learning" }
        return "Start Pre-Test"
    }
}

struct FlowStepRow: View {
    let number: String
    let title: String
    let description: String
    let done: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(done ? Color.green : Color.blue.opacity(0.15))
                    .frame(width: 36, height: 36)
                if done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Text(number)
                        .font(.headline.bold())
                        .foregroundStyle(.blue)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
