import Foundation
import Combine

class UserStore: ObservableObject {
    @Published var profiles: [UserProfile] = []
    @Published var currentProfile: UserProfile?

    private let saveKey = "cybersafe_profiles"

    init() {
        load()
    }

    // MARK: - Profile Management

    func createProfile(name: String) {
        let profile = UserProfile(name: name)
        profiles.append(profile)
        currentProfile = profile
        save()
    }

    func selectProfile(_ profile: UserProfile) {
        currentProfile = profile
    }

    func deleteProfile(_ profile: UserProfile) {
        profiles.removeAll { $0.id == profile.id }
        if currentProfile?.id == profile.id {
            currentProfile = nil
        }
        save()
    }

    // MARK: - Progress Updates

    /// Save pre-test score for a module
    func savePreTest(moduleId: String, score: Int, answers: [String: Int]) {
        guard var profile = currentProfile else { return }
        var progress = profile.moduleProgress[moduleId] ?? ModuleProgress(moduleId: moduleId)
        progress.preTestScore = score
        progress.preTestAnswers = answers
        profile.moduleProgress[moduleId] = progress
        updateCurrentProfile(profile)
    }

    /// Mark learning content as completed
    func markLearningComplete(moduleId: String) {
        guard var profile = currentProfile else { return }
        var progress = profile.moduleProgress[moduleId] ?? ModuleProgress(moduleId: moduleId)
        progress.learningCompleted = true
        profile.moduleProgress[moduleId] = progress
        updateCurrentProfile(profile)
    }

    /// Save post-test score for a module
    func savePostTest(moduleId: String, score: Int, answers: [String: Int]) {
        guard var profile = currentProfile else { return }
        var progress = profile.moduleProgress[moduleId] ?? ModuleProgress(moduleId: moduleId)
        progress.postTestScore = score
        progress.postTestAnswers = answers
        progress.completedAt = Date()
        profile.moduleProgress[moduleId] = progress
        updateCurrentProfile(profile)
    }

    func progressFor(moduleId: String) -> ModuleProgress? {
        currentProfile?.moduleProgress[moduleId]
    }

    // MARK: - Persistence

    private func updateCurrentProfile(_ profile: UserProfile) {
        currentProfile = profile
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
        }
        save()
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let decoded = try? JSONDecoder().decode([UserProfile].self, from: data)
        else { return }
        profiles = decoded
    }
}
