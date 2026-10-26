import XCTest
@testable import CloserCore

@MainActor
final class DailyJourneyVarietyTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 9))!
    }

    func testEveryRotatingPsalmHasItsOwnJourney() {
        for season in LiturgicalSeason.allCases {
            for number in DailyPsalm.rotation(for: season) {
                XCTAssertNotNil(PsalmJourneys.content[number], "Psalm \(number) in \(season) has no journey")
            }
        }
        XCTAssertEqual(Set(PsalmJourneys.content.keys), Set(DailyPsalm.allNumbers))
    }

    func testConsecutiveWeekdaysNeverRepeatTheJourney() {
        // Monday 6 July to Saturday 11 July 2026 lie in Ordinary Time.
        let journeys = (6...11).map { SampleJourney.journey(on: date(2026, 7, $0), calendar: calendar) }
        XCTAssertEqual(Set(journeys.map(\.id)).count, journeys.count)
        XCTAssertTrue(journeys.allSatisfy { $0.id.hasPrefix("psalm-") })
    }

    func testNoTwoConsecutiveDaysShareAPsalmJourneyForFiveYears() {
        var day = date(2026, 1, 1)
        var previous = SampleJourney.journey(on: day, calendar: calendar)
        for _ in 0..<(5 * 366) {
            day = calendar.date(byAdding: .day, value: 1, to: day)!
            let journey = SampleJourney.journey(on: day, calendar: calendar)
            if journey.id.hasPrefix("psalm-"), previous.id.hasPrefix("psalm-") {
                XCTAssertNotEqual(journey.id, previous.id, "Repeated journey on \(day)")
            }
            previous = journey
        }
    }

    func testChurchYearMathIsAlwaysGregorian() {
        XCTAssertEqual(Calendar.liturgical.identifier, .gregorian)
        XCTAssertEqual(Calendar.liturgical.timeZone, TimeZone.current)
    }

    func testJourneyFinishedAfterMidnightCountsForItsOwnDay() {
        let store = JourneyStore(defaults: makeDefaults())
        let local = Calendar.current
        let now = Date.now
        let yesterday = local.date(byAdding: .day, value: -1, to: now)!
        let yesterdaysJourney = SampleJourney.journey(on: yesterday)

        store.complete(yesterdaysJourney, now: now, calendar: local)

        XCTAssertEqual(store.completions.count, 1)
        XCTAssertTrue(local.isDate(store.completions[0].completedAt, inSameDayAs: yesterday))
        XCTAssertFalse(store.hasCompletedToday)
    }

    func testLateWatchMomentKeepsTodaysProgressAndOrder() {
        let store = JourneyStore(defaults: makeDefaults())
        let today = SampleJourney.today
        store.complete(today)
        store.setActiveStep(2, for: today)

        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: .now)!
        store.completeFromWatch(journeyID: "watch", title: "Prayer moment", now: twoDaysAgo)

        XCTAssertEqual(store.activeStep(for: today), 2)
        XCTAssertEqual(store.completions.first?.journeyID, today.id)
        XCTAssertEqual(store.completions.last?.journeyID, "watch")
    }

    func testStepMovesRebindAStaleProgressKey() {
        let store = JourneyStore(defaults: makeDefaults())
        let monday = SampleJourney.journey(on: date(2026, 7, 6), calendar: calendar)
        let tuesday = SampleJourney.journey(on: date(2026, 7, 7), calendar: calendar)
        store.prepareProgress(for: monday)

        store.setActiveStep(1, for: tuesday)

        XCTAssertEqual(store.activeStep(for: tuesday), 1)
        XCTAssertEqual(store.activeStep(for: monday), 0)
    }

    func testSundaysAndHolyWeekKeepTheSeasonalJourney() {
        let sunday = SampleJourney.journey(on: date(2026, 7, 12), calendar: calendar)
        XCTAssertEqual(sunday.id, "daily-ordinaryTime")

        // Holy Week 2026: Palm Sunday 29 March to Holy Saturday 4 April.
        let maundyThursday = SampleJourney.journey(on: date(2026, 4, 2), calendar: calendar)
        XCTAssertEqual(maundyThursday.id, "daily-holyWeek")
    }

    func testPsalmJourneyUsesTheDailyPsalmAsItsWord() throws {
        let day = date(2026, 7, 7)
        let psalm = DailyPsalm.current(on: day, calendar: calendar)
        let journey = SampleJourney.journey(on: day, calendar: calendar)
        let word = try XCTUnwrap(journey.steps.first { $0.kind == .scripture })

        XCTAssertEqual(journey.steps.map(\.kind), [.arrive, .scripture, .reflection, .journal, .prayer, .action])
        XCTAssertEqual(word.body, psalm.text)
        XCTAssertEqual(word.citation, psalm.citation)
        XCTAssertTrue(journey.steps.allSatisfy { !$0.heading.isEmpty && !$0.body.isEmpty })
    }

    func testEveryNewTextHasAnEnglishTranslation() throws {
        let english = try localizedKeys(language: "en")
        var required: [String] = []
        for content in PsalmJourneys.content.values {
            required += [content.title, content.reflection, content.question, content.prayer, content.action]
        }
        for number in DailyPsalm.allNumbers {
            let day = try XCTUnwrap(dayShowing(psalm: number))
            let psalm = DailyPsalm.current(on: day, calendar: calendar)
            required += [psalm.text, psalm.citation, psalm.theme]
        }
        for prayer in BreathPrayer.allCases {
            required += [prayer.inhale, prayer.exhale, prayer.source]
        }
        let missing = Set(required).subtracting(english)
        XCTAssertTrue(missing.isEmpty, "Missing English strings: \(missing.sorted())")
    }

    func testProgressBelongsToOneJourneyDay() {
        let store = JourneyStore(defaults: makeDefaults())
        let monday = SampleJourney.journey(on: date(2026, 7, 6), calendar: calendar)
        let tuesday = SampleJourney.journey(on: date(2026, 7, 7), calendar: calendar)

        store.prepareProgress(for: monday)
        store.activeStep = 3
        XCTAssertEqual(store.activeStep(for: monday), 3)
        XCTAssertEqual(store.activeStep(for: tuesday), 0)

        store.prepareProgress(for: tuesday)
        XCTAssertEqual(store.activeStep, 0)
    }

    func testWelcomeBackOnlyAfterAPauseAndWithoutGuilt() {
        let store = JourneyStore(defaults: makeDefaults())
        let now = Date.now
        XCTAssertFalse(store.isWelcomeBack(now: now))

        store.completions = [completion(daysAgo: 1, from: now)]
        XCTAssertFalse(store.isWelcomeBack(now: now))

        store.completions = [completion(daysAgo: 4, from: now), completion(daysAgo: 4, from: now)]
        XCTAssertTrue(store.isWelcomeBack(now: now))
        XCTAssertEqual(store.daysWithMoments().count, 1)
    }

    func testBreathCycleAlternatesFourInAndSixOut() {
        XCTAssertTrue(BreathCycle.phase(at: 0).isInhaling)
        XCTAssertEqual(BreathCycle.phase(at: 2).progress, 0.5, accuracy: 0.001)
        XCTAssertFalse(BreathCycle.phase(at: 4).isInhaling)
        XCTAssertEqual(BreathCycle.phase(at: 7).progress, 0.5, accuracy: 0.001)
        XCTAssertTrue(BreathCycle.phase(at: 10).isInhaling)
    }

    func testResetClearsReadingPaceAndProgressKey() {
        let store = JourneyStore(defaults: makeDefaults())
        store.readingPace = .natural
        store.prepareProgress(for: SampleJourney.journey(on: date(2026, 7, 6), calendar: calendar))
        store.resetAllData()
        XCTAssertEqual(store.readingPace, .calm)
        XCTAssertEqual(store.activeJourneyKey, "")
    }

    // MARK: Helpers

    private func dayShowing(psalm number: Int) -> Date? {
        let start = date(2026, 1, 1)
        return (0..<800).lazy
            .compactMap { self.calendar.date(byAdding: .day, value: $0, to: start) }
            .first { DailyPsalm.current(on: $0, calendar: self.calendar).number == number }
    }

    private func completion(daysAgo: Int, from now: Date) -> JourneyCompletion {
        JourneyCompletion(
            id: UUID(),
            journeyID: "psalm-23",
            journeyTitle: "Journey",
            completedAt: Calendar.current.date(byAdding: .day, value: -daysAgo, to: now)!,
            reflection: "",
            feedback: nil
        )
    }

    private func makeDefaults() -> UserDefaults {
        let suite = "DailyJourneyVarietyTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private func localizedKeys(language: String) throws -> Set<String> {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("CloserApp/\(language).lproj/Localizable.strings")
        let dictionary = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
        return Set(dictionary.keys)
    }
}
