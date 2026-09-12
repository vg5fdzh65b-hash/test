import Foundation
import XCTest
@testable import CloserCore

@MainActor
final class SavedPsalmDeletionTests: XCTestCase {
    func testRemovingMultipleSavedPsalmsKeepsUnselectedItemsInOrder() {
        let suite = "CloserSavedPsalmDeletionTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let store = JourneyStore(defaults: defaults)
        let psalms = [31, 91, 121].map { number in
            DailyPsalm(
                number: number,
                text: "Psalm \(number)",
                citation: "Psalm \(number)",
                theme: "Hope",
                season: .ordinaryTime,
                cycle: LiturgicalReadingCycle(sunday: .a, weekday: .one),
                selectionReason: "Test"
            )
        }

        psalms.forEach { store.toggleSavedPsalm($0) }
        store.removeSavedPsalms(at: IndexSet([0, 2]))

        XCTAssertEqual(store.savedPsalms.map(\.number), [91])
    }
}
