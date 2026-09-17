import Foundation
import XCTest
@testable import CloserCore

final class NaturalSeasonBoundaryTests: XCTestCase {
    func testNaturalSeasonsChangeNearAstronomicalBoundaries() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        func date(_ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
        }

        XCTAssertEqual(NaturalSeason.current(on: date(3, 19), calendar: calendar), .winter)
        XCTAssertEqual(NaturalSeason.current(on: date(3, 20), calendar: calendar), .spring)
        XCTAssertEqual(NaturalSeason.current(on: date(6, 20), calendar: calendar), .spring)
        XCTAssertEqual(NaturalSeason.current(on: date(6, 21), calendar: calendar), .summer)
        XCTAssertEqual(NaturalSeason.current(on: date(9, 21), calendar: calendar), .summer)
        XCTAssertEqual(NaturalSeason.current(on: date(9, 22), calendar: calendar), .autumn)
        XCTAssertEqual(NaturalSeason.current(on: date(12, 20), calendar: calendar), .autumn)
        XCTAssertEqual(NaturalSeason.current(on: date(12, 21), calendar: calendar), .winter)
        XCTAssertEqual(NaturalSeason.current(on: date(9, 22), hemisphere: .southern, calendar: calendar), .spring)
    }
}
