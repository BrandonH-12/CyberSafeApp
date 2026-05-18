import SwiftUI

struct ProfileSelectionView: View {
    @EnvironmentObject var userStore: UserStore
    @State private var showingCreate = false
    @State private var newName = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {

                // Header
                VStack(spacing: 12) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 64))
                        .foregroundStyle(.blue)
                    Text("CyberSafe")
                        .font(.largeTitle.bold())
                    Text("Cybersecurity Awareness Training")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)

                Divider()

                if userStore.profiles.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No profiles yet")
                            .font(.title2.bold())
                        Text("Create a profile to get started.\nYour progress will be saved automatically.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    // Profile list
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Who's learning today?")
                            .font(.title2.bold())
                            .padding(.horizontal)

                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(userStore.profiles) { profile in
                                    ProfileRowButton(profile: profile) {
                                        userStore.selectProfile(profile)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }

                Spacer()

                // Create new profile button
                Button {
                    showingCreate = true
                } label: {
                    Label("Create New Profile", systemImage: "plus")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingCreate) {
            CreateProfileSheet(name: $newName) {
                if !newName.trimmingCharacters(in: .whitespaces).isEmpty {
                    userStore.createProfile(name: newName.trimmingCharacters(in: .whitespaces))
                    newName = ""
                }
            }
        }
    }
}

// MARK: - Profile Row Button

struct ProfileRowButton: View {
    let profile: UserProfile
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(.blue.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Text(profile.name.prefix(1).uppercased())
                        .font(.title2.bold())
                        .foregroundStyle(.blue)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.name)
                        .font(.title3.bold())
                        .foregroundStyle(.primary)
                    Text("\(profile.completedCount) of \(ModuleContent.all.count) modules complete")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Create Profile Sheet

struct CreateProfileSheet: View {
    @Binding var name: String
    @Environment(\.dismiss) var dismiss
    let onCreate: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                VStack(spacing: 12) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 56))
                        .foregroundStyle(.blue)
                    Text("Create Your Profile")
                        .font(.largeTitle.bold())
                    Text("Your name is only stored on this device.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 32)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Your name")
                        .font(.headline)
                    TextField("e.g. Margaret", text: $name)
                        .font(.title3)
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .focused($focused)
                }
                .padding(.horizontal)

                Spacer()

                Button {
                    onCreate()
                    dismiss()
                } label: {
                    Text("Start Learning")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(name.trimmingCharacters(in: .whitespaces).isEmpty ? Color.gray : Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(.body)
                }
            }
            .onAppear { focused = true }
        }
    }
}
