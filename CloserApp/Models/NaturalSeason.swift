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
        let northern: Self = switch calendar.component(.month, from: date) {
        case 3...5: .spring
        case 6...8: .summer
        case 9...11: .autumn
        default: .winter
        }

        guard hemisphere == .southern else { return northern }
        return switch northern {
        case .spring: .autumn
        case .summer: .winter
        case .autumn: .spring
        case .winter: .summer
        }
    }
}
