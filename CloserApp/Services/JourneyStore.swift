import Foundation
import Observation

@MainActor
@Observable
final class JourneyStore {
    private enum Keys {
        static let completions = "journeyCompletions"
        static let activeStep = "activeJourneyStep"
        static let reflection = "activeReflection"
        static let hasSeenWelcome = "hasSeenWelcome"
        static let hemisphere = "hemisphere"
    }

    private let defaults: UserDefaults

    var completions: [JourneyCompletion] {
        didSet { saveCompletions() }
    }
    var activeStep: Int {
        didSet { defaults.set(activeStep, forKey: Keys.activeStep) }
    }
    var reflection: String {
        didSet { defaults.set(reflection, forKey: Keys.reflection) }
    }
    var hasSeenWelcome: Bool {
        didSet { defaults.set(hasSeenWelcome, forKey: Keys.hasSeenWelcome) }
    }
    var hemisphere: Hemisphere {
        didSet { defaults.set(hemisphere.rawValue, forKey: Keys.hemisphere) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
#if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-closerScreenshotMode") {
            activeStep = 0
            reflection = ""
            hasSeenWelcome = true
            hemisphere = .northern
            completions = []
            return
        }
#endif
        activeStep = defaults.integer(forKey: Keys.activeStep)
        reflection = defaults.string(forKey: Keys.reflection) ?? ""
        hasSeenWelcome = defaults.bool(forKey: Keys.hasSeenWelcome)
        hemisphere = Hemisphere(rawValue: defaults.string(forKey: Keys.hemisphere) ?? "") ?? .northern

        if let data = defaults.data(forKey: Keys.completions),
           let decoded = try? JSONDecoder().decode([JourneyCompletion].self, from: data) {
            completions = decoded
        } else {
            completions = []
        }
    }

    var hasCompletedToday: Bool {
        completions.contains { Calendar.current.isDateInToday($0.completedAt) }
    }

    func complete(_ journey: Journey) {
        if !hasCompletedToday {
            completions.insert(
                JourneyCompletion(
                    id: UUID(),
                    journeyID: journey.id,
                    journeyTitle: journey.title,
                    completedAt: .now,
                    reflection: reflection.trimmingCharacters(in: .whitespacesAndNewlines),
                    feedback: nil
                ),
                at: 0
            )
        }
        activeStep = 0
        reflection = ""
    }

    func setFeedback(_ feedback: JourneyFeedback, for completionID: UUID) {
        guard let index = completions.firstIndex(where: { $0.id == completionID }) else { return }
        completions[index].feedback = feedback
    }

    func resetAllData() {
        completions = []
        activeStep = 0
        reflection = ""
        hasSeenWelcome = false
        hemisphere = .northern
    }

    private func saveCompletions() {
        guard let data = try? JSONEncoder().encode(completions) else { return }
        defaults.set(data, forKey: Keys.completions)
    }
}
