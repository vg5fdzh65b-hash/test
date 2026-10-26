import Foundation

extension Calendar {
    /// Church-year dates are Gregorian even when the device uses a Buddhist or Japanese calendar.
    /// The time zone still follows the device so days turn over at local midnight.
    nonisolated static var liturgical: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.locale = .current
        return calendar
    }
}

enum LiturgicalSeason: String, Codable, CaseIterable {
    case advent
    case christmas
    case ordinaryTime
    case lent
    case holyWeek
    case easter
    case pentecost

    var title: String {
        switch self {
        case .advent: AppText.localized("Advent")
        case .christmas: AppText.localized("Weihnachtszeit")
        case .ordinaryTime: AppText.localized("Zeit im Jahreskreis")
        case .lent: AppText.localized("Fastenzeit")
        case .holyWeek: AppText.localized("Karwoche")
        case .easter: AppText.localized("Osterzeit")
        case .pentecost: AppText.localized("Pfingsten")
        }
    }

    var emotion: String {
        switch self {
        case .advent: AppText.localized("Sehnsucht & Erwartung")
        case .christmas: AppText.localized("Nähe & Freude")
        case .ordinaryTime: AppText.localized("Wachstum & Beständigkeit")
        case .lent: AppText.localized("Ehrlichkeit & Umkehr")
        case .holyWeek: AppText.localized("Mitgefühl & Hingabe")
        case .easter: AppText.localized("Hoffnung & neues Leben")
        case .pentecost: AppText.localized("Mut & Begeisterung")
        }
    }

    static func current(on date: Date = .now, calendar: Calendar = .liturgical) -> Self {
        let day = calendar.startOfDay(for: date)
        let year = calendar.component(.year, from: day)
        let easter = easterSunday(year: year, calendar: calendar)
        let ashWednesday = calendar.date(byAdding: .day, value: -46, to: easter)!
        let palmSunday = calendar.date(byAdding: .day, value: -7, to: easter)!
        let pentecost = calendar.date(byAdding: .day, value: 49, to: easter)!

        if calendar.isDate(day, inSameDayAs: pentecost) { return .pentecost }
        if day >= easter, day < pentecost { return .easter }
        if day >= palmSunday, day < easter { return .holyWeek }
        if day >= ashWednesday, day < palmSunday { return .lent }

        let advent = firstAdventSunday(year: year, calendar: calendar)
        let christmas = calendar.date(from: DateComponents(year: year, month: 12, day: 25))!
        if day >= advent, day < christmas { return .advent }
        if day >= christmas { return .christmas }

        let epiphany = calendar.date(from: DateComponents(year: year, month: 1, day: 6))!
        if day <= epiphany { return .christmas }
        return .ordinaryTime
    }

    static func firstAdventSunday(year: Int, calendar: Calendar) -> Date {
        let november27 = calendar.date(from: DateComponents(year: year, month: 11, day: 27))!
        let weekday = calendar.component(.weekday, from: november27)
        let daysUntilSunday = (8 - weekday) % 7
        return calendar.date(byAdding: .day, value: daysUntilSunday, to: november27)!
    }

    static func easterSunday(year: Int, calendar: Calendar) -> Date {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
