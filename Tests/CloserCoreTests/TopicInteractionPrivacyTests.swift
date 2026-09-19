import Foundation
import XCTest
@testable import CloserCore

@MainActor
final class TopicInteractionPrivacyTests: XCTestCase {
    func testClearingExploreSignalsRemovesOnlyThoseSignals() {
        let defaults = UserDefaults(suiteName: "CloserTopicInteractionPrivacyTests.\(UUID().uuidString)")!
        let store = JourneyStore(defaults: defaults)
        let topicID = RelevantTopics.allKnownTopics[0].id
        store.reflection = "This stays private and local."
        store.recordTopicInteraction(topicID: topicID, kind: .helpful)

        store.clearTopicInteractions()

        XCTAssertTrue(store.topicInteractions.isEmpty)
        XCTAssertEqual(store.reflection, "This stays private and local.")
    }
}
