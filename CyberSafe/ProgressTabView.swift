import SwiftUI

struct ProgressTabView: View {
    @EnvironmentObject var userStore: UserStore

    var profile: UserProfile? { userStore.currentProfile }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    if let profile = profile {
                        // Overall stats
                        OverallStatsCard(profile: profile)
                            .padding(.horizontal)

                        // Per-module progress
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Module Results")
                                .font(.title2.bold())
                                .padding(.horizontal)

                            ForEach(ModuleContent.all) { module in
                                ModuleProgressCard(module: module, progress: profile.moduleProgress[module.id])
                                    .padding(.horizontal)
                            }
                        }
                    } else {
                        ContentUnavailableView("No Profile Selected", systemImage: "person.slash", description: Text("Go to the Profile tab to select or create a profile."))
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("My Progress")
        }
    }
}

// MARK: - Overall Stats

struct OverallStatsCard: View {
    let profile: UserProfile

    var completedModules: [ModuleProgress] {
        ModuleContent.all.compactMap { profile.moduleProgress[$0.id] }.filter { $0.isCompleted }
    }

    var averageImprovement: Double {
        let improvements = completedModules.compactMap { $0.improvement }
        guard !improvements.isEmpty else { return 0 }
        return improvements.reduce(0, +) / Double(improvements.count)
    }

    var averagePostScore: Double {
        let scores = completedModules.compactMap { $0.postTestScore }
        guard !scores.isEmpty else { return 0 }
        return Double(scores.reduce(0, +)) / Double(scores.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overall Summary")
                .font(.title3.bold())

            HStack(spacing: 0) {
                StatBlock(value: "\(profile.completedCount)/\(ModuleContent.all.count)", label: "Completed")
                Divider().frame(height: 44)
                StatBlock(value: averagePostScore > 0 ? "\(Int(averagePostScore))%" : "—", label: "Avg Score")
                Divider().frame(height: 44)
                StatBlock(
                    value: averageImprovement != 0 ? "\(averageImprovement >= 0 ? "+" : "")\(Int(averageImprovement))%" : "—",
                    label: "Avg Gain",
                    valueColor: averageImprovement > 0 ? .green : (averageImprovement < 0 ? .red : .primary)
                )
            }
            .padding(16)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

struct StatBlock: View {
    let value: String
    let label: String
    var valueColor: Color = .primary

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(valueColor)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Module Progress Card

struct ModuleProgressCard: View {
    let module: LearningModule
    let progress: ModuleProgress?

    var accentColor: Color { Color(hex: module.accentColor.hex) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: module.iconName)
                    .font(.title2)
                    .foregroundStyle(accentColor)
                Text(module.title)
                    .font(.headline)
                Spacer()
                if progress?.isCompleted == true {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                }
            }

            if let p = progress {
                // Pre and post scores
                HStack(spacing: 16) {
                    ScoreChip(label: "Pre", score: p.preTestScore, color: .secondary)
                    Image(systemName: "arrow.right").foregroundStyle(.secondary).font(.caption)
                    ScoreChip(label: "Post", score: p.postTestScore, color: accentColor)

                    Spacer()

                    if let imp = p.improvement {
                        Text(p.improvementLabel)
                            .font(.headline.bold())
                            .foregroundStyle(imp >= 0 ? .green : .red)
                    }
                }

                // Progress steps
                HStack(spacing: 8) {
                    StepDot(label: "Pre-test", done: p.preTestScore != nil)
                    Rectangle().fill(Color.secondary.opacity(0.3)).frame(height: 1).frame(maxWidth: .infinity)
                    StepDot(label: "Learn", done: p.learningCompleted)
                    Rectangle().fill(Color.secondary.opacity(0.3)).frame(height: 1).frame(maxWidth: .infinity)
                    StepDot(label: "Post-test", done: p.postTestScore != nil)
                }
            } else {
                Text("Not started yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ScoreChip: View {
    let label: String
    let score: Int?
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(score != nil ? "\(score!)%" : "—")
                .font(.headline.bold())
                .foregroundStyle(score != nil ? color : .secondary)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct StepDot: View {
    let label: String
    let done: Bool

    var body: some View {
        VStack(spacing: 4) {
            Circle()
                .fill(done ? Color.green : Color.secondary.opacity(0.3))
                .frame(width: 14, height: 14)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
        }
    }
}
