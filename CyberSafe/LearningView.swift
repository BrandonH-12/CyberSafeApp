import SwiftUI

struct LearningView: View {
    let module: LearningModule
    let onComplete: () -> Void

    @State private var currentSlide = 0
    var slides: [LearningSlide] { module.learningSlides }
    var isLast: Bool { currentSlide == slides.count - 1 }
    var accentColor: Color { Color(hex: module.accentColor.hex) }

    var body: some View {
        VStack(spacing: 0) {

            // Slide counter
            ProgressBar(current: currentSlide + 1, total: slides.count, color: accentColor)
                .padding(.horizontal)
                .padding(.top, 8)

            // Slide content
            TabView(selection: $currentSlide) {
                ForEach(Array(slides.enumerated()), id: \.offset) { index, slide in
                    SlideContentView(slide: slide, accentColor: accentColor)
                        .tag(index)
                        .padding(.horizontal)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentSlide)

            // Navigation
            HStack(spacing: 16) {
                if currentSlide > 0 {
                    Button {
                        withAnimation { currentSlide -= 1 }
                    } label: {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .font(.body.bold())
                        .padding(.vertical, 16)
                        .padding(.horizontal, 24)
                        .background(Color(.secondarySystemBackground))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }

                Button {
                    if isLast {
                        onComplete()
                    } else {
                        withAnimation { currentSlide += 1 }
                    }
                } label: {
                    HStack {
                        Text(isLast ? "Take Post-Test" : "Next")
                        Image(systemName: isLast ? "arrow.right.circle.fill" : "chevron.right")
                    }
                    .font(.body.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
            .background(
                Color(.systemBackground)
                    .shadow(color: .black.opacity(0.06), radius: 8, y: -4)
            )
        }
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Slide Content

struct SlideContentView: View {
    let slide: LearningSlide
    let accentColor: Color

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                switch slide.type {
                case .titleCard(let title, let body, let iconName):
                    TitleCardSlide(title: title, bodyText: body, iconName: iconName, accentColor: accentColor)
                case .tipList(let heading, let tips):
                    TipListSlide(heading: heading, tips: tips, accentColor: accentColor)
                case .scenario(let prompt, let redFlags, let explanation):
                    ScenarioSlide(prompt: prompt, redFlags: redFlags, explanation: explanation, accentColor: accentColor)
                case .summary(let points):
                    SummarySlide(points: points, accentColor: accentColor)
                }
            }
            .padding(.bottom, 100)
        }
    }
}

// MARK: - Slide Types

struct TitleCardSlide: View {
    let title: String
    let bodyText: String
    let iconName: String
    let accentColor: Color

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(accentColor.opacity(0.12))
                    .frame(width: 90, height: 90)
                Image(systemName: iconName)
                    .font(.system(size: 44))
                    .foregroundStyle(accentColor)
            }
            .padding(.top, 20)
            .frame(maxWidth: .infinity)

            Text(title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Text(bodyText)
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .lineSpacing(4)
        }
    }
}

struct TipListSlide: View {
    let heading: String
    let tips: [String]
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(heading)
                .font(.title2.bold())
                .padding(.top, 12)

            VStack(spacing: 10) {
                ForEach(tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 12) {
                        Text(tip)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(accentColor.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }
}

struct ScenarioSlide: View {
    let prompt: String
    let redFlags: [String]
    let explanation: String
    let accentColor: Color

    @State private var showFlags = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text("Real-Life Scenario")
                    .font(.title2.bold())
            }
            .padding(.top, 12)

            Text(prompt)
                .font(.body)
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange.opacity(0.4), lineWidth: 2)
                )

            Button {
                withAnimation { showFlags.toggle() }
            } label: {
                HStack {
                    Image(systemName: showFlags ? "eye.slash" : "eye")
                    Text(showFlags ? "Hide Red Flags" : "Reveal Red Flags 🚩")
                    Spacer()
                }
                .font(.headline)
                .padding(14)
                .background(Color.orange.opacity(0.12))
                .foregroundStyle(.orange)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            if showFlags {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(redFlags, id: \.self) { flag in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "flag.fill")
                                .font(.caption)
                                .foregroundStyle(.red)
                                .padding(.top, 3)
                            Text(flag)
                                .font(.body)
                        }
                    }
                }
                .padding(14)
                .background(Color.red.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .transition(.move(edge: .top).combined(with: .opacity))

                VStack(alignment: .leading, spacing: 6) {
                    Text("What to do:")
                        .font(.headline)
                        .foregroundStyle(.green)
                    Text(explanation)
                        .font(.body)
                }
                .padding(14)
                .background(Color.green.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

struct SummarySlide: View {
    let points: [String]
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(accentColor)
                    .font(.title2)
                Text("Key Takeaways")
                    .font(.title2.bold())
            }
            .padding(.top, 12)

            VStack(spacing: 10) {
                ForEach(points, id: \.self) { point in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(accentColor)
                            .padding(.top, 2)
                        Text(point)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(14)
                    .background(accentColor.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }

            Text("You're ready for the post-test!")
                .font(.headline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)
        }
    }
}
