import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var userStore: UserStore
    @State private var showingSwitchProfile = false
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            List {
                // Current user section
                if let profile = userStore.currentProfile {
                    Section {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(width: 52, height: 52)
                                Text(profile.name.prefix(1).uppercased())
                                    .font(.title2.bold())
                                    .foregroundStyle(.blue)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(profile.name)
                                    .font(.title3.bold())
                                Text("Joined \(profile.createdAt.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Section("Progress") {
                        LabeledContent("Modules completed", value: "\(profile.completedCount) of \(ModuleContent.all.count)")
                        if profile.averageImprovement != 0 {
                            LabeledContent("Average improvement", value: String(format: "%.0f%%", profile.averageImprovement))
                        }
                    }
                }

                Section("Account") {
                    Button {
                        showingSwitchProfile = true
                    } label: {
                        Label("Switch Profile", systemImage: "person.2")
                    }

                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("Delete This Profile", systemImage: "trash")
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "CyberSafe")
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("Purpose", value: "UTS Studio 2 Research")
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showingSwitchProfile) {
                ProfileSelectionView()
            }
            .alert("Delete Profile?", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let profile = userStore.currentProfile {
                        userStore.deleteProfile(profile)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all progress for this profile.")
            }
        }
    }
}
