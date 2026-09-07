import XCTest
@testable import CloserCore

final class AppStoreLinkTests: XCTestCase {
    func testRecommendationUsesTheOfficialCloserAppStorePage() {
        XCTAssertEqual(AppLinks.appStore.scheme, "https")
        XCTAssertEqual(AppLinks.appStore.host, "apps.apple.com")
        XCTAssertEqual(AppLinks.appStore.path, "/app/closer-daily-journey-with-god/id6797621396")
    }
}
