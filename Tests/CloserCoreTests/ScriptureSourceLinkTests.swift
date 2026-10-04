import XCTest
@testable import CloserCore

final class ScriptureSourceLinkTests: XCTestCase {
    func testBundledScriptureSourceLinksUseSecureCanonicalNotices() {
        XCTAssertEqual(AppLinks.lutherBible1912.scheme, "https")
        XCTAssertEqual(AppLinks.lutherBible1912.host, "ebible.org")
        XCTAssertEqual(AppLinks.lutherBible1912.path, "/deu1912/copyright.htm")

        XCTAssertEqual(AppLinks.worldEnglishBible.scheme, "https")
        XCTAssertEqual(AppLinks.worldEnglishBible.host, "ebible.org")
        XCTAssertEqual(AppLinks.worldEnglishBible.path, "/engwebp/copyright.htm")
    }
}
