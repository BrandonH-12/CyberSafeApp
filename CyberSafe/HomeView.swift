import SwiftUI

struct HomeView: View {
    @EnvironmentObject var userStore: UserStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Welcome banner
                    if let profile = userStore.currentProfile {
                        WelcomeBanner(profile: profile)
                            .padding(.horizontal)
                    }

                    // Module list
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Learning Modules")
                            .font(.title2.bold())
                            .padding(.horizontal)

                        ForEach(ModuleContent.all) { module in
                            ModuleCard(module: module)
                                .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("CyberSafe")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Welcome Banner

struct WelcomeBanner: View {
    let profile: UserProfile

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(.blue.opacity(0.15))
                    .frame(width: 52, height: 52)
                Text(profile.name.prefix(1).uppercased())
                    .font(.title2.bold())
                    .foregroundStyle(.blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Hello, \(profile.name) 👋")
                    .font(.title3.bold())
                Text("\(profile.completedCount) of \(ModuleContent.all.count) modules completed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Module Card

struct ModuleCard: View {
    @EnvironmentObject var userStore: UserStore
    let module: LearningModule

    var progress: ModuleProgress? {
        userStore.progressFor(moduleId: module.id)
    }

    var statusLabel: String {
        guard let p = progress else { return "Not started" }
        if p.isCompleted { return "Completed ✓" }
        if p.learningCompleted { return "Post-test ready" }
        if p.preTestScore != nil { return "Learning in progress" }
        return "Pre-test done"
    }

    var statusColor: Color {
        guard let p = progress else { return .secondary }
        if p.isCompleted { return .green }
        if p.learningCompleted { return .orange }
        return .blue
    }

    var body: some View {
        NavigationLink(destination: ModuleFlowView(module: module)) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: module.accentColor.hex).opacity(0.15))
                        .frame(width: 60, height: 60)
                    Image(systemName: module.iconName)
                        .font(.system(size: 28))
                        .foregroundStyle(Color(hex: module.accentColor.hex))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(module.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(module.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)

                    // Progress indicator
                    HStack(spacing: 6) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 8, height: 8)
                        Text(statusLabel)
                            .font(.caption.bold())
                            .foregroundStyle(statusColor)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
