import Foundation
import XCTest
@testable import CloserCore

@MainActor
final class ExploreFeedbackSummaryTests: XCTestCase {
    func testSummaryIncludesTheEvergreenFallbackTopic() {
        let defaults = UserDefaults(suiteName: "CloserExploreSummaryTests.\(UUID().uuidString)")!
        let store = JourneyStore(defaults: defaults)

        store.recordTopicInteraction(topicID: "quiet-discernment", kind: .helpful)

        XCTAssertTrue(store.topicInteractionSummary().contains("quiet-discernment: viewed=0, openedYouTube=0, openedTikTok=0, openedContext=0, helpful=1, notHelpful=0"))
    }
}
