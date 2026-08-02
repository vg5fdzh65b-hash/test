import Foundation
import XCTest
@testable import CloserCore

@MainActor
final class JourneyStoreTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "CloserTests.\(UUID().uuidString)"
        return UserDefaults(suiteName: suite)!
    }

    func testSampleJourneyHasExpectedStructure() {
        let journey = SampleJourney.today

        XCTAssertEqual(journey.steps.count, 6)
        XCTAssertEqual(journey.steps.map(\.kind), [
            .arrive, .scripture, .reflection, .journal, .prayer, .action
        ])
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

    func testResetRemovesAllLocalData() {
        let store = JourneyStore(defaults: makeDefaults())
        store.hasSeenWelcome = true
        store.activeStep = 3
        store.reflection = "Privater Gedanke"
        store.complete(SampleJourney.today)

        store.resetAllData()

        XCTAssertTrue(store.completions.isEmpty)
        XCTAssertEqual(store.activeStep, 0)
        XCTAssertTrue(store.reflection.isEmpty)
        XCTAssertFalse(store.hasSeenWelcome)
    }
}
