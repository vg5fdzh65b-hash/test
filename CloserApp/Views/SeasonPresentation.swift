import SwiftUI

extension LiturgicalSeason {
    var imageName: String {
        switch self {
        case .advent: "SeasonAdvent"
        case .christmas: "SeasonChristmas"
        case .lent, .holyWeek: "SeasonLent"
        case .easter: "SeasonEaster"
        case .pentecost: "SeasonPentecost"
        case .ordinaryTime: "SeasonOrdinary"
        }
    }

    var accentColor: Color {
        switch self {
        case .advent: Color(red: 0.28, green: 0.20, blue: 0.48)
        case .christmas: Color(red: 0.66, green: 0.48, blue: 0.18)
        case .ordinaryTime: Color(red: 0.22, green: 0.39, blue: 0.25)
        case .lent, .holyWeek: Color(red: 0.38, green: 0.24, blue: 0.43)
        case .easter: Color(red: 0.70, green: 0.49, blue: 0.12)
        case .pentecost: Color(red: 0.68, green: 0.20, blue: 0.16)
        }
    }
}

extension NaturalSeason {
    var systemImage: String {
        switch self {
        case .spring: "leaf"
        case .summer: "sun.max.fill"
        case .autumn: "wind"
        case .winter: "snowflake"
        }
    }

    var heroTint: Color {
        switch self {
        case .spring: Color(red: 0.42, green: 0.73, blue: 0.46)
        case .summer: Color(red: 0.94, green: 0.68, blue: 0.23)
        case .autumn: Color(red: 0.76, green: 0.36, blue: 0.16)
        case .winter: Color(red: 0.33, green: 0.61, blue: 0.74)
        }
    }

    var backgroundColors: [Color] {
        switch self {
        case .spring: [Color(red: 0.90, green: 0.96, blue: 0.88), .closerCream]
        case .summer: [Color(red: 1.00, green: 0.94, blue: 0.79), .closerCream]
        case .autumn: [Color(red: 0.98, green: 0.90, blue: 0.80), .closerCream]
        case .winter: [Color(red: 0.88, green: 0.94, blue: 0.96), .closerCream]
        }
    }
}
