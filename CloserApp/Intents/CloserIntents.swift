import AppIntents

struct StartJourneyIntent: AppIntent {
    static let title: LocalizedStringResource = "Heutige Journey beginnen"
    static let description = IntentDescription("Öffnet die heutige Journey in Closer.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.open(.journey)
        return .result()
    }
}

struct StartStillnessIntent: AppIntent {
    static let title: LocalizedStringResource = "Eine Minute Stille"
    static let description = IntentDescription("Öffnet ein kurzes Atemgebet in Closer.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.open(.stillness)
        return .result()
    }
}

/// Answers with today's Psalm without opening the app, for Siri and the Action button.
struct DailyPsalmIntent: AppIntent {
    static let title: LocalizedStringResource = "Psalm des Tages"
    static let description = IntentDescription("Zeigt den heutigen Psalm aus Closer.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        let psalm = DailyPsalm.current()
        let text = "\(psalm.text)\n\(psalm.citation)"
        return .result(value: text, dialog: IntentDialog(stringLiteral: text))
    }
}

struct CloserShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartJourneyIntent(),
            phrases: [
                "Starte meine Journey in \(.applicationName)",
                "Beginne den Tag mit \(.applicationName)"
            ],
            shortTitle: "Journey beginnen",
            systemImageName: "sun.horizon.fill"
        )
        AppShortcut(
            intent: StartStillnessIntent(),
            phrases: [
                "Eine Minute Stille mit \(.applicationName)",
                "Atemgebet in \(.applicationName)"
            ],
            shortTitle: "Eine Minute Stille",
            systemImageName: "wind"
        )
        AppShortcut(
            intent: DailyPsalmIntent(),
            phrases: [
                "Psalm des Tages in \(.applicationName)",
                "Zeig mir den Psalm in \(.applicationName)"
            ],
            shortTitle: "Psalm des Tages",
            systemImageName: "text.book.closed.fill"
        )
    }
}
