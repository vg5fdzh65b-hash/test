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
        static let reminderEnabled = "reminderEnabled"
        static let reminderHour = "reminderHour"
        static let reminderMinute = "reminderMinute"
        static let catholicMode = "catholicMode"
        static let topicInteractions = "topicInteractions"
        static let savedPsalms = "savedPsalms"
        static let prayerIntentions = "prayerIntentions"
        static let hasRequestedAppReview = "hasRequestedAppReview"
        static let activeJourneyKey = "activeJourneyKey"
        static let readingPace = "readingPace"
    }

    private let defaults: UserDefaults

    var completions: [JourneyCompletion] {
        didSet {
            saveCompletions()
#if os(iOS) && canImport(WatchConnectivity)
            PhoneWatchSyncService.shared.pushSnapshot(from: self)
#endif
        }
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
    var reminderEnabled: Bool {
        didSet { defaults.set(reminderEnabled, forKey: Keys.reminderEnabled) }
    }
    var reminderHour: Int {
        didSet { defaults.set(reminderHour, forKey: Keys.reminderHour) }
    }
    var reminderMinute: Int {
        didSet { defaults.set(reminderMinute, forKey: Keys.reminderMinute) }
    }
    var catholicMode: Bool {
        didSet { defaults.set(catholicMode, forKey: Keys.catholicMode) }
    }
    var topicInteractions: [TopicInteraction] {
        didSet { saveTopicInteractions() }
    }
    var savedPsalms: [SavedPsalm] {
        didSet { saveSavedPsalms() }
    }
    var prayerIntentions: [PrayerIntention] = [] {
        didSet { savePrayerIntentions() }
    }
    var hasRequestedAppReview: Bool = false {
        didSet { defaults.set(hasRequestedAppReview, forKey: Keys.hasRequestedAppReview) }
    }
    /// Identifies which day's journey `activeStep` belongs to, so yesterday's progress
    /// never carries over into a different journey today.
    var activeJourneyKey: String = "" {
        didSet { defaults.set(activeJourneyKey, forKey: Keys.activeJourneyKey) }
    }
    var readingPace: ReadingPace = .calm {
        didSet { defaults.set(readingPace.rawValue, forKey: Keys.readingPace) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
#if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-closerPrayerMode") {
            activeStep = 0
            reflection = ""
            hasSeenWelcome = true
            hemisphere = .northern
            reminderEnabled = false
            reminderHour = 8
            reminderMinute = 0
            catholicMode = false
            topicInteractions = []
            savedPsalms = []
            prayerIntentions = [
                PrayerIntention(
                    focus: .peace,
                    lastPrayedAt: .now,
                    prayerCount: 4
                ),
                PrayerIntention(
                    focus: .lovedOnes,
                    prayerCount: 2
                )
            ]
            completions = []
            return
        }
        if ProcessInfo.processInfo.arguments.contains("-closerExploreMode") {
            activeStep = 0
            reflection = ""
            hasSeenWelcome = true
            hemisphere = .northern
            reminderEnabled = false
            reminderHour = 8
            reminderMinute = 0
            catholicMode = false
            topicInteractions = []
            savedPsalms = []
            completions = []
            return
        }
        if ProcessInfo.processInfo.arguments.contains("-closerFeedbackMode") {
            activeStep = 0
            reflection = ""
            hasSeenWelcome = true
            hemisphere = .northern
            reminderEnabled = false
            reminderHour = 8
            reminderMinute = 0
            catholicMode = false
            topicInteractions = []
            savedPsalms = []
            completions = [
                JourneyCompletion(
                    id: UUID(),
                    journeyID: SampleJourney.today.id,
                    journeyTitle: SampleJourney.today.title,
                    completedAt: .now,
                    reflection: "",
                    feedback: .helpful
                )
            ]
            return
        }
        if ProcessInfo.processInfo.arguments.contains("-closerInsightsMode") {
            activeStep = 0
            reflection = ""
            hasSeenWelcome = true
            hemisphere = .northern
            reminderEnabled = false
            reminderHour = 8
            reminderMinute = 0
            catholicMode = true
            topicInteractions = []
            savedPsalms = [SavedPsalm(psalm: DailyPsalm.current())]
            completions = (0..<5).map { offset in
                JourneyCompletion(
                    id: UUID(),
                    journeyID: "preview-\(offset)",
                    journeyTitle: SampleJourney.today.title,
                    completedAt: Calendar.current.date(byAdding: .day, value: -offset, to: .now) ?? .now,
                    reflection: offset == 0 ? AppText.localized("Mein Gedanke für heute: Ich muss nicht alles allein tragen.") : "",
                    feedback: offset < 3 ? .helpful : (offset == 3 ? .notHelpful : nil),
                    feedbackReason: offset < 2 ? .reflection : (offset == 2 ? .prayer : nil)
                )
            }
            return
        }
        if ProcessInfo.processInfo.arguments.contains("-closerScreenshotMode") {
            let arguments = ProcessInfo.processInfo.arguments
            if let flag = arguments.firstIndex(of: "-closerJourneyStep"),
               arguments.indices.contains(flag + 1),
               let step = Int(arguments[flag + 1]) {
                activeStep = step
                activeJourneyKey = Self.progressKey(for: SampleJourney.today)
            } else {
                activeStep = 0
            }
            reflection = ""
            hasSeenWelcome = true
            hemisphere = .northern
            reminderEnabled = false
            reminderHour = 8
            reminderMinute = 0
            catholicMode = false
            topicInteractions = []
            savedPsalms = []
            completions = []
            return
        }
#endif
        activeStep = defaults.integer(forKey: Keys.activeStep)
        reflection = defaults.string(forKey: Keys.reflection) ?? ""
        hasSeenWelcome = defaults.bool(forKey: Keys.hasSeenWelcome)
        hemisphere = Hemisphere(rawValue: defaults.string(forKey: Keys.hemisphere) ?? "") ?? .northern
        reminderEnabled = defaults.bool(forKey: Keys.reminderEnabled)
        reminderHour = defaults.object(forKey: Keys.reminderHour) == nil ? 8 : defaults.integer(forKey: Keys.reminderHour)
        reminderMinute = defaults.integer(forKey: Keys.reminderMinute)
        catholicMode = defaults.bool(forKey: Keys.catholicMode)
        hasRequestedAppReview = defaults.bool(forKey: Keys.hasRequestedAppReview)
        activeJourneyKey = defaults.string(forKey: Keys.activeJourneyKey) ?? ""
        readingPace = ReadingPace(rawValue: defaults.string(forKey: Keys.readingPace) ?? "") ?? .calm

        if let data = defaults.data(forKey: Keys.topicInteractions),
           let decoded = try? JSONDecoder().decode([TopicInteraction].self, from: data) {
            topicInteractions = decoded
        } else {
            topicInteractions = []
        }

        if let data = defaults.data(forKey: Keys.savedPsalms),
           let decoded = try? JSONDecoder().decode([SavedPsalm].self, from: data) {
            savedPsalms = decoded
        } else {
            savedPsalms = []
        }

        if let data = defaults.data(forKey: Keys.prayerIntentions),
           let decoded = try? JSONDecoder().decode([PrayerIntention].self, from: data) {
            prayerIntentions = decoded
        }

        if let data = defaults.data(forKey: Keys.completions),
           let decoded = try? JSONDecoder().decode([JourneyCompletion].self, from: data) {
            completions = decoded
        } else {
            completions = []
        }

#if os(iOS) && canImport(WatchConnectivity)
        PhoneWatchSyncService.shared.start(store: self)
#endif
    }

    var hasCompletedToday: Bool {
        completions.contains { Calendar.current.isDateInToday($0.completedAt) }
    }

    var helpfulCount: Int {
        completions.filter { $0.feedback == .helpful }.count
    }

    var notHelpfulCount: Int {
        completions.filter { $0.feedback == .notHelpful }.count
    }

    /// A review request is reserved for a real, positive experience and shown at most once.
    var isEligibleForAppReview: Bool {
        !hasRequestedAppReview && completions.count >= 3 && helpfulCount >= 1
    }

    func markAppReviewRequested() {
        hasRequestedAppReview = true
    }

    func feedbackCount(for reason: JourneyFeedbackReason, outcome: JourneyFeedback) -> Int {
        completions.filter { $0.feedbackReason == reason && $0.feedback == outcome }.count
    }

    func completionCount(
        inLastDays days: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        guard let start = calendar.date(byAdding: .day, value: -(max(days, 1) - 1), to: now) else {
            return 0
        }
        let startOfWindow = calendar.startOfDay(for: start)
        let endOfToday = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        return completions.filter { $0.completedAt >= startOfWindow && $0.completedAt < endOfToday }.count
    }

    /// The progress key combines journey and calendar day because Psalm journeys return
    /// after a full rotation and must then start fresh.
    static func progressKey(for journey: Journey, calendar: Calendar = .liturgical) -> String {
        let day = calendar.dateComponents([.year, .month, .day], from: journey.date)
        return "\(journey.id)@\(day.year ?? 0)-\(day.month ?? 0)-\(day.day ?? 0)"
    }

    func activeStep(for journey: Journey) -> Int {
        activeJourneyKey == Self.progressKey(for: journey) ? activeStep : 0
    }

    func prepareProgress(for journey: Journey) {
        let key = Self.progressKey(for: journey)
        guard activeJourneyKey != key else { return }
        activeJourneyKey = key
        activeStep = 0
    }

    /// Moves within a journey. Re-binds progress first, so a key that changed while the
    /// journey was open (for example after a time-zone change) can never freeze the steps.
    func setActiveStep(_ step: Int, for journey: Journey) {
        prepareProgress(for: journey)
        activeStep = step
    }

    /// Calendar days with at least one completed moment. Gaps are never stored or shown as failure.
    func daysWithMoments(calendar: Calendar = .current) -> Set<Date> {
        Set(completions.map { calendar.startOfDay(for: $0.completedAt) })
    }

    /// Whole days since the latest moment, used only for a warm welcome after a pause.
    func daysSinceLastMoment(now: Date = .now, calendar: Calendar = .current) -> Int? {
        guard let latest = completions.map(\.completedAt).max() else { return nil }
        return calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: latest),
            to: calendar.startOfDay(for: now)
        ).day
    }

    func isWelcomeBack(now: Date = .now, calendar: Calendar = .current) -> Bool {
        guard !hasCompletedToday, let days = daysSinceLastMoment(now: now, calendar: calendar) else {
            return false
        }
        return days >= 3
    }

    /// Records the moment for the day the journey belongs to. A journey opened before midnight
    /// and finished after it counts for its own day and leaves the new day's journey open.
    func complete(_ journey: Journey, now: Date = .now, calendar: Calendar = .current) {
        let journeyDay = calendar.startOfDay(for: journey.date)
        let completedAt = journeyDay < calendar.startOfDay(for: now)
            ? calendar.date(byAdding: DateComponents(day: 1, second: -1), to: journeyDay) ?? now
            : now

        if !completions.contains(where: { calendar.isDate($0.completedAt, inSameDayAs: completedAt) }) {
            insertCompletion(
                JourneyCompletion(
                    id: UUID(),
                    journeyID: journey.id,
                    journeyTitle: journey.title,
                    completedAt: completedAt,
                    reflection: reflection.trimmingCharacters(in: .whitespacesAndNewlines),
                    feedback: nil
                )
            )
        }
        activeStep = 0
        reflection = ""
    }

    func completeFromWatch(journeyID: String, title: String, now: Date = .now) {
        guard !completions.contains(where: { Calendar.current.isDate($0.completedAt, inSameDayAs: now) }) else {
            return
        }
        insertCompletion(
            JourneyCompletion(
                id: UUID(),
                journeyID: journeyID,
                journeyTitle: title,
                completedAt: now,
                reflection: "",
                feedback: nil
            )
        )
        // A moment queued on the Watch yesterday must not reset today's progress on the phone.
        if Calendar.current.isDateInToday(now) {
            activeStep = 0
        }
    }

    /// Keeps `completions` newest first, which Home and Reflect rely on.
    private func insertCompletion(_ completion: JourneyCompletion) {
        let index = completions.firstIndex { $0.completedAt < completion.completedAt } ?? completions.endIndex
        completions.insert(completion, at: index)
    }

    func setFeedback(_ feedback: JourneyFeedback, for completionID: UUID) {
        guard let index = completions.firstIndex(where: { $0.id == completionID }) else { return }
        completions[index].feedback = feedback
    }

    func setFeedbackReason(_ reason: JourneyFeedbackReason, for completionID: UUID) {
        guard let index = completions.firstIndex(where: { $0.id == completionID }) else { return }
        completions[index].feedbackReason = reason
    }

    func recordTopicInteraction(
        topicID: String,
        kind: TopicInteractionKind,
        now: Date = .now,
        calendar: Calendar = .current
    ) {
        if kind == .viewed,
           topicInteractions.contains(where: {
               $0.topicID == topicID && $0.kind == .viewed && calendar.isDate($0.occurredAt, inSameDayAs: now)
           }) {
            return
        }

        if kind == .helpful || kind == .notHelpful {
            topicInteractions.removeAll {
                $0.topicID == topicID && ($0.kind == .helpful || $0.kind == .notHelpful)
            }
        }

        topicInteractions.insert(
            TopicInteraction(id: UUID(), topicID: topicID, kind: kind, occurredAt: now),
            at: 0
        )
    }

    func topicFeedback(for topicID: String) -> TopicInteractionKind? {
        topicInteractions.first {
            $0.topicID == topicID && ($0.kind == .helpful || $0.kind == .notHelpful)
        }?.kind
    }

    func topicInteractionSummary() -> String {
        let kinds: [TopicInteractionKind] = [
            .viewed, .openedYouTube, .openedTikTok, .openedContext, .helpful, .notHelpful
        ]
        let topicLines = RelevantTopics.allKnownTopics.map { topic in
            let values = kinds.map { kind in
                let count = topicInteractions.filter { $0.topicID == topic.id && $0.kind == kind }.count
                return "\(kind.rawValue)=\(count)"
            }
            return "\(topic.id): \(values.joined(separator: ", "))"
        }
        return (["Closer Explore feedback · schema 1"] + topicLines).joined(separator: "\n")
    }

    func clearTopicInteractions() {
        topicInteractions = []
    }

    func isPsalmSaved(_ psalm: DailyPsalm) -> Bool {
        savedPsalms.contains { $0.number == psalm.number }
    }

    func toggleSavedPsalm(_ psalm: DailyPsalm, now: Date = .now) {
        if let index = savedPsalms.firstIndex(where: { $0.number == psalm.number }) {
            savedPsalms.remove(at: index)
        } else {
            savedPsalms.insert(SavedPsalm(psalm: psalm, savedAt: now), at: 0)
        }
    }

    func removeSavedPsalms(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) where savedPsalms.indices.contains(index) {
            savedPsalms.remove(at: index)
        }
    }

    var activePrayerIntentions: [PrayerIntention] {
        prayerIntentions.filter { !$0.isArchived }
    }

    var archivedPrayerIntentions: [PrayerIntention] {
        prayerIntentions.filter { $0.isArchived }
    }

    var prayerMomentCount: Int {
        prayerIntentions.reduce(0) { $0 + $1.prayerCount }
    }

    func addPrayerIntention(focus: PrayerFocus, now: Date = .now) {
        guard !prayerIntentions.contains(where: { $0.focus == focus && !$0.isArchived }) else { return }
        prayerIntentions.insert(
            PrayerIntention(
                focus: focus,
                createdAt: now
            ),
            at: 0
        )
    }

    func hasPrayedToday(
        for intentionID: UUID,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Bool {
        guard let lastPrayedAt = prayerIntentions.first(where: { $0.id == intentionID })?.lastPrayedAt else {
            return false
        }
        return calendar.isDate(lastPrayedAt, inSameDayAs: now)
    }

    func recordPrayerMoment(
        for intentionID: UUID,
        now: Date = .now,
        calendar: Calendar = .current
    ) {
        guard let index = prayerIntentions.firstIndex(where: { $0.id == intentionID }),
              !hasPrayedToday(for: intentionID, now: now, calendar: calendar) else {
            return
        }
        prayerIntentions[index].lastPrayedAt = now
        prayerIntentions[index].prayerCount += 1
    }

    func togglePrayerArchive(_ intentionID: UUID) {
        guard let index = prayerIntentions.firstIndex(where: { $0.id == intentionID }) else { return }
        prayerIntentions[index].isArchived.toggle()
    }

    func removePrayerIntention(_ intentionID: UUID) {
        prayerIntentions.removeAll { $0.id == intentionID }
    }

    func resetAllData() {
        completions = []
        activeStep = 0
        reflection = ""
        hasSeenWelcome = false
        hemisphere = .northern
        reminderEnabled = false
        reminderHour = 8
        reminderMinute = 0
        catholicMode = false
        topicInteractions = []
        savedPsalms = []
        prayerIntentions = []
        hasRequestedAppReview = false
        activeJourneyKey = ""
        readingPace = .calm
    }

    private func saveCompletions() {
        guard let data = try? JSONEncoder().encode(completions) else { return }
        defaults.set(data, forKey: Keys.completions)
    }

    private func saveTopicInteractions() {
        guard let data = try? JSONEncoder().encode(topicInteractions) else { return }
        defaults.set(data, forKey: Keys.topicInteractions)
    }

    private func saveSavedPsalms() {
        guard let data = try? JSONEncoder().encode(savedPsalms) else { return }
        defaults.set(data, forKey: Keys.savedPsalms)
    }

    private func savePrayerIntentions() {
        guard let data = try? JSONEncoder().encode(prayerIntentions) else { return }
        defaults.set(data, forKey: Keys.prayerIntentions)
    }
}
