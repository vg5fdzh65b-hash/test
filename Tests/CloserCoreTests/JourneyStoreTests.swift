import Foundation
import XCTest
@testable import CloserCore

@MainActor
final class JourneyStoreTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "CloserTests.\(UUID().uuidString)"
        return UserDefaults(suiteName: suite)!
    }

    func testAppBuildInfoFormatsVersionAndBuildForSupport() {
        XCTAssertEqual(
            AppBuildInfo(version: "1.0", build: "9").displayValue,
            "1.0 (9)"
        )
        XCTAssertEqual(AppBuildInfo(version: "1.0", build: "").displayValue, "1.0")
        XCTAssertEqual(AppBuildInfo(version: "", build: "9").displayValue, "9")
        XCTAssertEqual(AppBuildInfo(version: "", build: "").displayValue, "—")
    }

    func testPublicSupportAndPrivacyLinksAreSecureAndSpecific() {
        XCTAssertEqual(AppLinks.support.scheme, "https")
        XCTAssertEqual(AppLinks.support.host, "closer-daily-journey.pbrumsel.chatgpt.site")
        XCTAssertEqual(AppLinks.support.path, "/support")
        XCTAssertEqual(AppLinks.privacyPolicy.scheme, "https")
        XCTAssertEqual(AppLinks.privacyPolicy.host, AppLinks.support.host)
        XCTAssertEqual(AppLinks.privacyPolicy.path, "/privacy")
    }

    func testSampleJourneyHasExpectedStructure() {
        let journey = SampleJourney.today

        XCTAssertEqual(journey.steps.count, 6)
        XCTAssertEqual(journey.steps.map(\.kind), [
            .arrive, .scripture, .reflection, .journal, .prayer, .action
        ])
    }

    func testEveryLiturgicalSeasonHasItsOwnCompleteJourney() {
        let journeys = LiturgicalSeason.allCases.map { SampleJourney.journey(for: $0) }

        XCTAssertEqual(Set(journeys.map(\.id)).count, LiturgicalSeason.allCases.count)
        XCTAssertEqual(Set(journeys.map(\.title)).count, LiturgicalSeason.allCases.count)
        XCTAssertTrue(journeys.allSatisfy { $0.steps.count == 6 })
        XCTAssertTrue(journeys.allSatisfy { journey in
            journey.steps.allSatisfy { !$0.heading.isEmpty && !$0.body.isEmpty }
        })
    }

    func testEverySeasonUsesDocumentedScriptureEdition() {
        let scriptureSteps = LiturgicalSeason.allCases.compactMap {
            SampleJourney.journey(for: $0).steps.first { $0.kind == .scripture }
        }

        XCTAssertEqual(scriptureSteps.count, LiturgicalSeason.allCases.count)
        XCTAssertTrue(scriptureSteps.allSatisfy { step in
            guard let citation = step.citation else { return false }
            return citation.contains("Lutherbibel 1912") && !citation.contains("Arbeitsübersetzung")
        })
    }

    func testRelevantTopicsUseSecurePlatformAndContextLinks() {
        XCTAssertFalse(RelevantTopics.current.isEmpty)
        XCTAssertTrue(RelevantTopics.current.allSatisfy { topic in
            topic.youtubeURL.scheme == "https" &&
            topic.youtubeURL.host == "www.youtube.com" &&
            topic.tiktokURL.scheme == "https" &&
            topic.tiktokURL.host == "www.tiktok.com" &&
            topic.contextURL.scheme == "https" &&
            !topic.contextSource.isEmpty
        })
    }

    func testRelevantTopicsFallBackWhenEditorialReviewIsStale() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let reviewDate = calendar.date(from: DateComponents(year: 2026, month: 8, day: 3, hour: 12))!
        let freshDate = calendar.date(byAdding: .day, value: RelevantTopics.reviewWindowInDays, to: reviewDate)!
        let staleDate = calendar.date(byAdding: .day, value: RelevantTopics.reviewWindowInDays + 1, to: reviewDate)!

        XCTAssertTrue(RelevantTopics.isFresh(on: freshDate, calendar: calendar))
        XCTAssertFalse(RelevantTopics.isFresh(on: staleDate, calendar: calendar))
        XCTAssertEqual(RelevantTopics.displayed(on: freshDate, calendar: calendar).map(\.id), RelevantTopics.current.map(\.id))
        XCTAssertEqual(RelevantTopics.displayed(on: staleDate, calendar: calendar).map(\.id), ["quiet-discernment"])
    }

    func testTopicInteractionsPersistAndDailyViewsAreDeduplicated() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)
        let topicID = RelevantTopics.current[0].id
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        store.reflection = "private reflection must never be exported"

        store.recordTopicInteraction(topicID: topicID, kind: .viewed, now: now)
        store.recordTopicInteraction(topicID: topicID, kind: .viewed, now: now.addingTimeInterval(30))
        store.recordTopicInteraction(topicID: topicID, kind: .openedYouTube, now: now)
        store.recordTopicInteraction(topicID: topicID, kind: .helpful, now: now)
        store.recordTopicInteraction(topicID: topicID, kind: .notHelpful, now: now)

        XCTAssertEqual(store.topicInteractions.filter { $0.kind == .viewed }.count, 1)
        XCTAssertEqual(store.topicInteractions.filter { $0.kind == .openedYouTube }.count, 1)
        XCTAssertEqual(store.topicFeedback(for: topicID), .notHelpful)
        XCTAssertTrue(store.topicInteractionSummary().contains("openedYouTube=1"))
        XCTAssertTrue(store.topicInteractionSummary().contains("notHelpful=1"))
        XCTAssertFalse(store.topicInteractionSummary().contains(store.reflection))

        let restored = JourneyStore(defaults: defaults)
        XCTAssertEqual(restored.topicInteractions, store.topicInteractions)
    }

    func testLiturgicalSeasonsFor2026() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        func date(_ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: month, day: day))!
        }

        XCTAssertEqual(LiturgicalSeason.current(on: date(2, 18), calendar: calendar), .lent)
        XCTAssertEqual(LiturgicalSeason.current(on: date(4, 3), calendar: calendar), .holyWeek)
        XCTAssertEqual(LiturgicalSeason.current(on: date(4, 5), calendar: calendar), .easter)
        XCTAssertEqual(LiturgicalSeason.current(on: date(5, 24), calendar: calendar), .pentecost)
        XCTAssertEqual(LiturgicalSeason.current(on: date(8, 2), calendar: calendar), .ordinaryTime)
        XCTAssertEqual(LiturgicalSeason.current(on: date(11, 29), calendar: calendar), .advent)
        XCTAssertEqual(LiturgicalSeason.current(on: date(12, 25), calendar: calendar), .christmas)
    }

    func testLiturgicalReadingCyclesChangeWithAdvent() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
        }

        XCTAssertEqual(
            LiturgicalReadingCycle.current(on: date(2026, 8, 3), calendar: calendar),
            LiturgicalReadingCycle(sunday: .a, weekday: .two)
        )
        XCTAssertEqual(
            LiturgicalReadingCycle.current(on: date(2026, 12, 1), calendar: calendar),
            // Liturgical year 2027 begins on 29 November 2026: Sunday cycle B, weekday cycle I.
            LiturgicalReadingCycle(sunday: .b, weekday: .one)
        )
        XCTAssertEqual(
            LiturgicalReadingCycle.current(on: date(2027, 1, 10), calendar: calendar),
            LiturgicalReadingCycle(sunday: .b, weekday: .one)
        )
    }

    func testDailyPsalmHonorsMajorMovableFeasts() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        func date(_ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
        }

        XCTAssertEqual(DailyPsalm.current(on: date(2, 18), calendar: calendar).number, 51)
        XCTAssertEqual(DailyPsalm.current(on: date(4, 5), calendar: calendar).number, 118)
        XCTAssertEqual(DailyPsalm.current(on: date(5, 24), calendar: calendar).number, 104)
        XCTAssertEqual(DailyPsalm.current(on: date(12, 25), calendar: calendar).number, 96)
    }

    func testAppReviewIsEligibleOnlyAfterPositiveRepeatedUse() {
        let store = JourneyStore(defaults: makeDefaults())
        let now = Date.now
        store.completions = (0..<3).map { offset in
            JourneyCompletion(
                id: UUID(),
                journeyID: "journey-\(offset)",
                journeyTitle: "Journey",
                completedAt: now.addingTimeInterval(TimeInterval(-offset * 86_400)),
                reflection: "",
                feedback: offset == 0 ? .helpful : nil
            )
        }

        XCTAssertTrue(store.isEligibleForAppReview)
        store.markAppReviewRequested()
        XCTAssertFalse(store.isEligibleForAppReview)
    }

    func testDailyPsalmIsStableAndIncludesPublicDomainEdition() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let date = calendar.date(from: DateComponents(year: 2026, month: 8, day: 3, hour: 12))!

        let first = DailyPsalm.current(on: date, calendar: calendar, catholicMode: true)
        let second = DailyPsalm.current(on: date, calendar: calendar, catholicMode: true)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.text.isEmpty)
        XCTAssertTrue(first.citation.contains("Lutherbibel 1912") || first.citation.contains("World English Bible"))
        XCTAssertEqual(first.cycle, LiturgicalReadingCycle(sunday: .a, weekday: .two))
    }

    func testSavedPsalmTogglesPersistsAndResetsLocally() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)
        let psalm = DailyPsalm.current()
        let savedAt = Date(timeIntervalSince1970: 1_800_000_000)

        XCTAssertFalse(store.isPsalmSaved(psalm))
        store.toggleSavedPsalm(psalm, now: savedAt)

        XCTAssertTrue(store.isPsalmSaved(psalm))
        XCTAssertEqual(store.savedPsalms.count, 1)
        XCTAssertEqual(store.savedPsalms[0].savedAt, savedAt)

        let restored = JourneyStore(defaults: defaults)
        XCTAssertEqual(restored.savedPsalms, store.savedPsalms)

        restored.toggleSavedPsalm(psalm)
        XCTAssertTrue(restored.savedPsalms.isEmpty)

        restored.toggleSavedPsalm(psalm)
        restored.resetAllData()
        XCTAssertTrue(restored.savedPsalms.isEmpty)
    }

    func testNaturalSeasonRespectsHemisphere() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let august = calendar.date(from: DateComponents(year: 2026, month: 8, day: 2))!

        XCTAssertEqual(NaturalSeason.current(on: august, hemisphere: .northern, calendar: calendar), .summer)
        XCTAssertEqual(NaturalSeason.current(on: august, hemisphere: .southern, calendar: calendar), .winter)
    }

    func testHemispherePreferencePersists() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)
        store.hemisphere = .southern

        let restored = JourneyStore(defaults: defaults)

        XCTAssertEqual(restored.hemisphere, .southern)
    }

    func testReminderPreferencePersists() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)
        store.reminderEnabled = true
        store.reminderHour = 21
        store.reminderMinute = 15

        let restored = JourneyStore(defaults: defaults)

        XCTAssertTrue(restored.reminderEnabled)
        XCTAssertEqual(restored.reminderHour, 21)
        XCTAssertEqual(restored.reminderMinute, 15)
    }

    func testCatholicModePersistsAndResets() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)
        store.catholicMode = true

        XCTAssertTrue(JourneyStore(defaults: defaults).catholicMode)

        store.resetAllData()
        XCTAssertFalse(store.catholicMode)
    }

    func testLocalInsightsCountFeedbackAndRecentCompletions() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = calendar.date(from: DateComponents(year: 2026, month: 8, day: 2, hour: 12))!
        let store = JourneyStore(defaults: makeDefaults())
        store.completions = [
            JourneyCompletion(id: UUID(), journeyID: "a", journeyTitle: "A", completedAt: now, reflection: "", feedback: .helpful, feedbackReason: .reflection),
            JourneyCompletion(id: UUID(), journeyID: "b", journeyTitle: "B", completedAt: calendar.date(byAdding: .day, value: -6, to: now)!, reflection: "", feedback: .notHelpful, feedbackReason: .reflection),
            JourneyCompletion(id: UUID(), journeyID: "c", journeyTitle: "C", completedAt: calendar.date(byAdding: .day, value: -7, to: now)!, reflection: "", feedback: nil)
        ]

        XCTAssertEqual(store.completionCount(inLastDays: 7, now: now, calendar: calendar), 2)
        XCTAssertEqual(store.helpfulCount, 1)
        XCTAssertEqual(store.notHelpfulCount, 1)
        XCTAssertEqual(store.feedbackCount(for: .reflection, outcome: .helpful), 1)
        XCTAssertEqual(store.feedbackCount(for: .reflection, outcome: .notHelpful), 1)
        XCTAssertEqual(store.feedbackCount(for: .prayer, outcome: .helpful), 0)
    }

    func testFeedbackIsStoredWithoutChangingReflection() {
        let store = JourneyStore(defaults: makeDefaults())
        store.reflection = "Privat"
        store.complete(SampleJourney.today)
        let completion = store.completions[0]

        store.setFeedback(.helpful, for: completion.id)
        store.setFeedbackReason(.scripture, for: completion.id)

        XCTAssertEqual(store.completions[0].feedback, .helpful)
        XCTAssertEqual(store.completions[0].feedbackReason, .scripture)
        XCTAssertEqual(store.completions[0].reflection, "Privat")
    }

    func testCompletionPersistsOnePrivateReflection() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)
        store.reflection = "  Ich darf loslassen.  "

        store.complete(SampleJourney.today)
        store.complete(SampleJourney.today)

        XCTAssertEqual(store.completions.count, 1)
        XCTAssertEqual(store.completions.first?.reflection, "Ich darf loslassen.")
        XCTAssertEqual(store.activeStep, 0)
        XCTAssertTrue(store.reflection.isEmpty)

        let restored = JourneyStore(defaults: defaults)
        XCTAssertEqual(restored.completions.count, 1)
    }

    func testWatchCompletionCreatesOneReflectionFreeMoment() {
        let store = JourneyStore(defaults: makeDefaults())
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        store.completeFromWatch(journeyID: "watch-journey", title: "Prayer moment", now: now)
        store.completeFromWatch(journeyID: "watch-journey", title: "Prayer moment", now: now.addingTimeInterval(60))

        XCTAssertEqual(store.completions.count, 1)
        XCTAssertEqual(store.completions.first?.journeyID, "watch-journey")
        XCTAssertEqual(store.completions.first?.journeyTitle, "Prayer moment")
        XCTAssertEqual(store.completions.first?.reflection, "")
    }

    func testPrayerFocusPersistsWithoutFreeformContent() {
        let defaults = makeDefaults()
        let store = JourneyStore(defaults: defaults)

        store.addPrayerIntention(focus: .peace)
        store.addPrayerIntention(focus: .peace)

        let restored = JourneyStore(defaults: defaults)
        XCTAssertEqual(restored.prayerIntentions.count, 1)
        XCTAssertEqual(restored.prayerIntentions.first?.focus, .peace)
    }

    func testPrayerMomentCountsAtMostOncePerCalendarDay() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let firstDay = calendar.date(from: DateComponents(year: 2026, month: 8, day: 8, hour: 9))!
        let nextDay = calendar.date(byAdding: .day, value: 1, to: firstDay)!
        let store = JourneyStore(defaults: makeDefaults())
        store.addPrayerIntention(focus: .gratitude, now: firstDay)
        let id = try! XCTUnwrap(store.prayerIntentions.first?.id)

        store.recordPrayerMoment(for: id, now: firstDay, calendar: calendar)
        store.recordPrayerMoment(for: id, now: firstDay.addingTimeInterval(60), calendar: calendar)
        XCTAssertEqual(store.prayerMomentCount, 1)

        store.recordPrayerMoment(for: id, now: nextDay, calendar: calendar)
        XCTAssertEqual(store.prayerMomentCount, 2)
    }

    func testPrayerFocusCanBeArchivedAndRemoved() {
        let store = JourneyStore(defaults: makeDefaults())
        store.addPrayerIntention(focus: .healing)
        let id = try! XCTUnwrap(store.prayerIntentions.first?.id)

        store.togglePrayerArchive(id)
        XCTAssertTrue(store.activePrayerIntentions.isEmpty)
        XCTAssertEqual(store.archivedPrayerIntentions.count, 1)

        store.removePrayerIntention(id)
        XCTAssertTrue(store.prayerIntentions.isEmpty)
    }

    func testResetRemovesAllLocalData() {
        let store = JourneyStore(defaults: makeDefaults())
        store.hasSeenWelcome = true
        store.activeStep = 3
        store.reflection = "Privater Gedanke"
        store.hemisphere = .southern
        store.reminderEnabled = true
        store.reminderHour = 22
        store.reminderMinute = 30
        store.catholicMode = true
        store.addPrayerIntention(focus: .guidance)
        store.complete(SampleJourney.today)

        store.resetAllData()

        XCTAssertTrue(store.completions.isEmpty)
        XCTAssertEqual(store.activeStep, 0)
        XCTAssertTrue(store.reflection.isEmpty)
        XCTAssertFalse(store.hasSeenWelcome)
        XCTAssertEqual(store.hemisphere, .northern)
        XCTAssertFalse(store.reminderEnabled)
        XCTAssertEqual(store.reminderHour, 8)
        XCTAssertEqual(store.reminderMinute, 0)
        XCTAssertFalse(store.catholicMode)
        XCTAssertTrue(store.prayerIntentions.isEmpty)
    }
}
