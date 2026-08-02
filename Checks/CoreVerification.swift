import Foundation

@main
struct CoreVerification {
    @MainActor
    static func main() {
        verifySampleJourney()
        verifyPersistence()
        verifyReset()
        print("Closer core verification passed (3/3)")
    }

    private static func require(_ condition: @autoclosure () -> Bool, _ message: String) {
        guard condition() else {
            fatalError("Core verification failed: \(message)")
        }
    }

    @MainActor
    private static func verifySampleJourney() {
        require(SampleJourney.today.steps.map(\.kind) == [
            .arrive, .scripture, .reflection, .journal, .prayer, .action
        ], "daily journey must contain the six steps in order")
    }

    @MainActor
    private static func verifyPersistence() {
        let defaults = temporaryDefaults()
        let store = JourneyStore(defaults: defaults)
        store.reflection = "  Ich darf loslassen.  "
        store.complete(SampleJourney.today)
        store.complete(SampleJourney.today)

        require(store.completions.count == 1, "today's journey must not be duplicated")
        require(store.completions.first?.reflection == "Ich darf loslassen.", "reflection must be trimmed")
        require(JourneyStore(defaults: defaults).completions.count == 1, "completion must persist")
    }

    @MainActor
    private static func verifyReset() {
        let store = JourneyStore(defaults: temporaryDefaults())
        store.hasSeenWelcome = true
        store.activeStep = 3
        store.reflection = "Privater Gedanke"
        store.complete(SampleJourney.today)
        store.resetAllData()

        require(store.completions.isEmpty, "completions must be deleted")
        require(store.activeStep == 0, "active step must be reset")
        require(store.reflection.isEmpty, "reflection must be deleted")
        require(!store.hasSeenWelcome, "welcome state must be reset")
    }

    private static func temporaryDefaults() -> UserDefaults {
        UserDefaults(suiteName: "CloserCoreCheck.\(UUID().uuidString)")!
    }
}
