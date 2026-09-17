import Foundation

enum Hemisphere: String, Codable, CaseIterable {
    case northern
    case southern

    var title: String {
        switch self {
        case .northern: AppText.localized("Nordhalbkugel")
        case .southern: AppText.localized("Südhalbkugel")
        }
    }
}

enum NaturalSeason: String, Codable, CaseIterable {
    case spring
    case summer
    case autumn
    case winter

    var title: String {
        switch self {
        case .spring: AppText.localized("Frühling")
        case .summer: AppText.localized("Sommer")
        case .autumn: AppText.localized("Herbst")
        case .winter: AppText.localized("Winter")
        }
    }

    static func current(
        on date: Date = .now,
        hemisphere: Hemisphere = .northern,
        calendar: Calendar = .current
    ) -> Self {
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        let northern = northernSeason(month: month, day: day)

        guard hemisphere == .southern else { return northern }
        return switch northern {
        case .spring: .autumn
        case .summer: .winter
        case .autumn: .spring
        case .winter: .summer
        }
    }

    /// Uses the conventional astronomical transition dates so the in-app atmosphere
    /// changes closer to the actual seasons than a month-only approximation.
    private static func northernSeason(month: Int, day: Int) -> Self {
        switch (month, day) {
        case (3, 20...), (4...5, _), (6, ...20): .spring
        case (6, 21...), (7...8, _), (9, ...21): .summer
        case (9, 22...), (10...11, _), (12, ...20): .autumn
        default: .winter
        }
    }
}
