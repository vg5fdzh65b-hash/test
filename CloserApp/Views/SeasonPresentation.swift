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
