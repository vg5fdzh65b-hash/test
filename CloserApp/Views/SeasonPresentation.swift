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

    /// Liturgical colour used for labels and soft surfaces; lighter at night for contrast.
    var accentColor: Color {
        switch self {
        case .advent: Color(light: (0.28, 0.20, 0.48), dark: (0.72, 0.64, 0.95))
        case .christmas: Color(light: (0.50, 0.36, 0.12), dark: (0.92, 0.76, 0.44))
        case .ordinaryTime: Color(light: (0.22, 0.39, 0.25), dark: (0.60, 0.82, 0.62))
        case .lent, .holyWeek: Color(light: (0.38, 0.24, 0.43), dark: (0.80, 0.66, 0.86))
        case .easter: Color(light: (0.52, 0.36, 0.06), dark: (0.95, 0.78, 0.42))
        case .pentecost: Color(light: (0.68, 0.20, 0.16), dark: (0.96, 0.58, 0.52))
        }
    }

    /// Filled controls with white labels. Stays dark enough for at least 4.5:1 in both modes,
    /// unlike `accentColor`, which lightens at night for text on dark surfaces.
    var fillColor: Color {
        switch self {
        case .advent: Color(light: (0.28, 0.20, 0.48), dark: (0.36, 0.28, 0.60))
        case .christmas: Color(light: (0.50, 0.36, 0.12), dark: (0.55, 0.40, 0.14))
        case .ordinaryTime: Color(light: (0.22, 0.39, 0.25), dark: (0.24, 0.44, 0.29))
        case .lent, .holyWeek: Color(light: (0.38, 0.24, 0.43), dark: (0.46, 0.30, 0.52))
        case .easter: Color(light: (0.52, 0.36, 0.06), dark: (0.56, 0.39, 0.08))
        case .pentecost: Color(light: (0.68, 0.20, 0.16), dark: (0.66, 0.22, 0.18))
        }
    }

    /// Always-dark liturgical colour for surfaces behind white text, such as widgets and share cards.
    var deepColor: Color {
        switch self {
        case .advent: Color(red: 0.22, green: 0.16, blue: 0.40)
        case .christmas: Color(red: 0.45, green: 0.31, blue: 0.10)
        case .ordinaryTime: Color(red: 0.15, green: 0.30, blue: 0.20)
        case .lent, .holyWeek: Color(red: 0.30, green: 0.18, blue: 0.35)
        case .easter: Color(red: 0.50, green: 0.33, blue: 0.08)
        case .pentecost: Color(red: 0.50, green: 0.14, blue: 0.12)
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
        case .spring: [Color(light: (0.90, 0.96, 0.88), dark: (0.08, 0.14, 0.10)), .closerCream]
        case .summer: [Color(light: (1.00, 0.94, 0.79), dark: (0.17, 0.13, 0.06)), .closerCream]
        case .autumn: [Color(light: (0.98, 0.90, 0.80), dark: (0.17, 0.10, 0.07)), .closerCream]
        case .winter: [Color(light: (0.88, 0.94, 0.96), dark: (0.06, 0.11, 0.15)), .closerCream]
        }
    }
}
