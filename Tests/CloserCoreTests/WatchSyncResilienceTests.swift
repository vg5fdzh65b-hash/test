import Foundation
import XCTest
@testable import CloserCore

@MainActor
final class WatchSyncResilienceTests: XCTestCase {
    func testDelayedWatchMomentKeepsItsOriginalDay() {
        let defaults = UserDefaults(suiteName: "CloserWatchSyncTests.\(UUID().uuidString)")!
        let store = JourneyStore(defaults: defaults)
        let watchMoment = Date(timeIntervalSince1970: 1_800_000_000)
        let nextPhoneDay = watchMoment.addingTimeInterval(86_400)

        // A transfer that reaches the phone the next day must still be recorded on
        // the day it was completed on the Watch.
        store.completeFromWatch(journeyID: "watch-yesterday", title: "Prayer moment", now: watchMoment)
        store.completeFromWatch(journeyID: "phone-today", title: "Today's journey", now: nextPhoneDay)

        XCTAssertEqual(store.completions.count, 2)
        XCTAssertEqual(store.completions.first?.journeyID, "phone-today")
        XCTAssertEqual(store.completions.last?.journeyID, "watch-yesterday")
        XCTAssertEqual(store.completions.last?.completedAt, watchMoment)
    }
}
