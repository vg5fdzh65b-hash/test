import Foundation

struct LiturgicalReadingCycle: Equatable, Codable {
    enum Sunday: String, Codable {
        case a = "A"
        case b = "B"
        case c = "C"
    }

    enum Weekday: String, Codable {
        case one = "I"
        case two = "II"
    }

    let sunday: Sunday
    let weekday: Weekday

    static func current(on date: Date = .now, calendar: Calendar = .liturgical) -> Self {
        let year = calendar.component(.year, from: date)
        let advent = LiturgicalSeason.firstAdventSunday(year: year, calendar: calendar)
        let liturgicalYear = date >= advent ? year + 1 : year

        let sunday: Sunday = switch liturgicalYear % 3 {
        case 1: .a
        case 2: .b
        default: .c
        }
        // Both cycles follow the liturgical year that begins on the First Sunday of Advent.
        return Self(sunday: sunday, weekday: liturgicalYear.isMultiple(of: 2) ? .two : .one)
    }

    var localizedLabel: String {
        String(
            format: AppText.localized("Lesejahr %@ · Werktagsjahr %@"),
            sunday.rawValue,
            weekday.rawValue
        )
    }
}

struct DailyPsalm: Identifiable, Equatable {
    let number: Int
    let text: String
    let citation: String
    let theme: String
    let season: LiturgicalSeason
    let cycle: LiturgicalReadingCycle
    let selectionReason: String

    var id: String { "psalm-\(number)-\(season.rawValue)-\(cycle.sunday.rawValue)-\(cycle.weekday.rawValue)" }

    static func current(
        on date: Date = .now,
        calendar: Calendar = .liturgical,
        catholicMode: Bool = false
    ) -> Self {
        let season = LiturgicalSeason.current(on: date, calendar: calendar)
        let cycle = LiturgicalReadingCycle.current(on: date, calendar: calendar)
        let entry = specialEntry(on: date, calendar: calendar) ?? rotatingEntry(
            for: season,
            cycle: cycle,
            date: date,
            calendar: calendar
        )
        let reason = catholicMode
            ? String(format: AppText.localized("Kuratiert für %@ · %@"), season.title, cycle.localizedLabel)
            : String(format: AppText.localized("Kuratiert für %@"), season.title)

        return Self(
            number: entry.number,
            text: AppText.localized(entry.text),
            citation: AppText.localized(entry.citation),
            theme: AppText.localized(entry.theme),
            season: season,
            cycle: cycle,
            selectionReason: reason
        )
    }

    private struct Entry {
        let number: Int
        let text: String
        let citation: String
        let theme: String
    }

    private static func specialEntry(on date: Date, calendar: Calendar) -> Entry? {
        let day = calendar.startOfDay(for: date)
        let year = calendar.component(.year, from: day)
        let easter = LiturgicalSeason.easterSunday(year: year, calendar: calendar)
        let ashWednesday = calendar.date(byAdding: .day, value: -46, to: easter)!
        let palmSunday = calendar.date(byAdding: .day, value: -7, to: easter)!
        let goodFriday = calendar.date(byAdding: .day, value: -2, to: easter)!
        let ascension = calendar.date(byAdding: .day, value: 39, to: easter)!
        let pentecost = calendar.date(byAdding: .day, value: 49, to: easter)!

        if calendar.isDate(day, inSameDayAs: ashWednesday) { return entries[51] }
        if calendar.isDate(day, inSameDayAs: palmSunday) { return entries[118] }
        if calendar.isDate(day, inSameDayAs: goodFriday) { return entries[130] }
        if calendar.isDate(day, inSameDayAs: easter) { return entries[118] }
        if calendar.isDate(day, inSameDayAs: ascension) { return entries[96] }
        if calendar.isDate(day, inSameDayAs: pentecost) { return entries[104] }

        let components = calendar.dateComponents([.month, .day], from: day)
        switch (components.month, components.day) {
        case (1, 1): return entries[67]
        case (1, 6): return entries[96]
        case (11, 1): return entries[1]
        case (12, 25): return entries[96]
        default: return nil
        }
    }

    private static func rotatingEntry(
        for season: LiturgicalSeason,
        cycle: LiturgicalReadingCycle,
        date: Date,
        calendar: Calendar
    ) -> Entry {
        let numbers = rotation(for: season)
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let sundayOffset = switch cycle.sunday {
        case .a: 0
        case .b: 1
        case .c: 2
        }
        let weekdayOffset = cycle.weekday == .one ? 0 : 3
        let index = day + sundayOffset + weekdayOffset
        var number = numbers[index % numbers.count]

        // A feast day replaces its rotation slot. If that feast's Psalm would also fall on the
        // neighbouring day, take the slot the feast left free so two days never share a journey.
        if numbers.count > 2,
           let previous = calendar.date(byAdding: .day, value: -1, to: date),
           specialEntry(on: previous, calendar: calendar)?.number == number {
            number = numbers[(index - 1 + numbers.count) % numbers.count]
        } else if numbers.count > 2,
                  let next = calendar.date(byAdding: .day, value: 1, to: date),
                  specialEntry(on: next, calendar: calendar)?.number == number {
            number = numbers[(index + 1) % numbers.count]
        }
        return entries[number]!
    }

    /// Each season rotates through its own Psalms so consecutive days never repeat a journey.
    static func rotation(for season: LiturgicalSeason) -> [Int] {
        switch season {
        case .advent: [25, 80, 85, 126, 145, 143]
        case .christmas: [96, 98, 67, 121, 34, 145]
        case .lent: [51, 130, 42, 63, 143, 131, 62]
        case .holyWeek: [130, 27, 42]
        case .easter: [118, 98, 126, 67, 16, 103, 34]
        case .pentecost: [104]
        case .ordinaryTime: [1, 23, 27, 67, 96, 121, 139, 85, 4, 18, 31, 37, 46, 62, 73, 91, 103, 119, 147]
        }
    }

    static var allNumbers: [Int] { entries.keys.sorted() }

    private static let entries: [Int: Entry] = [
        1: Entry(number: 1, text: "Sondern hat Lust zum Gesetz des HERRN und redet von seinem Gesetz Tag und Nacht! Der ist wie ein Baum, gepflanzt an den Wasserbächen.", citation: "Psalm 1 · Lutherbibel 1912", theme: "Verwurzelt leben"),
        23: Entry(number: 23, text: "Der HERR ist mein Hirte; mir wird nichts mangeln. Er weidet mich auf einer grünen Aue und führet mich zum frischen Wasser.", citation: "Psalm 23 · Lutherbibel 1912", theme: "Geborgenheit"),
        25: Entry(number: 25, text: "Nach dir, HERR, verlangt mich. Mein Gott, ich hoffe auf dich.", citation: "Psalm 25 · Lutherbibel 1912", theme: "Erwartung"),
        27: Entry(number: 27, text: "Der HERR ist mein Licht und mein Heil; vor wem sollte ich mich fürchten!", citation: "Psalm 27 · Lutherbibel 1912", theme: "Mut"),
        42: Entry(number: 42, text: "Wie der Hirsch schreit nach frischem Wasser, so schreit meine Seele, Gott, zu dir.", citation: "Psalm 42 · Lutherbibel 1912", theme: "Sehnsucht"),
        51: Entry(number: 51, text: "Gott, sei mir gnädig nach deiner Güte und tilge meine Sünden nach deiner großen Barmherzigkeit.", citation: "Psalm 51 · Lutherbibel 1912", theme: "Umkehr"),
        63: Entry(number: 63, text: "Gott, du bist mein Gott; frühe wache ich zu dir. Es dürstet meine Seele nach dir.", citation: "Psalm 63 · Lutherbibel 1912", theme: "Gott suchen"),
        67: Entry(number: 67, text: "Gott sei uns gnädig und segne uns; er lasse uns sein Antlitz leuchten.", citation: "Psalm 67 · Lutherbibel 1912", theme: "Segen"),
        80: Entry(number: 80, text: "Gott, tröste uns und laß leuchten dein Antlitz; so genesen wir.", citation: "Psalm 80 · Lutherbibel 1912", theme: "Heilung"),
        85: Entry(number: 85, text: "HERR, der du bist vormals gnädig gewesen deinem Lande und hast die Gefangenen Jakobs erlöst.", citation: "Psalm 85 · Lutherbibel 1912", theme: "Versöhnung"),
        96: Entry(number: 96, text: "Singet dem HERRN ein neues Lied; singet dem HERRN alle Welt! Verkündiget von Tag zu Tage sein Heil!", citation: "Psalm 96 · Lutherbibel 1912", theme: "Freude"),
        98: Entry(number: 98, text: "Singet dem HERRN ein neues Lied; denn er tut Wunder.", citation: "Psalm 98 · Lutherbibel 1912", theme: "Staunen"),
        104: Entry(number: 104, text: "Lobe den HERRN, meine Seele! HERR, mein Gott, du bist sehr herrlich.", citation: "Psalm 104 · Lutherbibel 1912", theme: "Schöpfung & Geist"),
        118: Entry(number: 118, text: "Dies ist der Tag, den der HERR macht; lasset uns freuen und fröhlich darinnen sein.", citation: "Psalm 118 · Lutherbibel 1912", theme: "Neues Leben"),
        121: Entry(number: 121, text: "Ich hebe meine Augen auf zu den Bergen, von welchen mir Hilfe kommt. Meine Hilfe kommt von dem HERRN.", citation: "Psalm 121 · Lutherbibel 1912", theme: "Hilfe"),
        126: Entry(number: 126, text: "Der HERR hat Großes an uns getan; des sind wir fröhlich.", citation: "Psalm 126 · Lutherbibel 1912", theme: "Dankbarkeit"),
        130: Entry(number: 130, text: "Aus der Tiefe rufe ich, HERR, zu dir. Herr, höre auf meine Stimme.", citation: "Psalm 130 · Lutherbibel 1912", theme: "Klage & Hoffnung"),
        139: Entry(number: 139, text: "HERR, du erforschest mich und kennest mich. Du verstehst meine Gedanken von ferne.", citation: "Psalm 139 · Lutherbibel 1912", theme: "Gesehen sein"),
        4: Entry(number: 4, text: "Ich liege und schlafe ganz mit Frieden; denn allein du, HERR, hilfst mir, daß ich sicher wohne.", citation: "Psalm 4 · Lutherbibel 1912", theme: "Frieden für die Nacht"),
        16: Entry(number: 16, text: "Du tust mir kund den Weg zum Leben; vor dir ist Freude die Fülle und liebliches Wesen zu deiner Rechten ewiglich.", citation: "Psalm 16 · Lutherbibel 1912", theme: "Weg zum Leben"),
        18: Entry(number: 18, text: "HERR, mein Fels, meine Burg, mein Erretter, mein Gott, mein Hort, auf den ich traue, mein Schild und Horn meines Heils und mein Schutz!", citation: "Psalm 18 · Lutherbibel 1912", theme: "Fester Grund"),
        31: Entry(number: 31, text: "Meine Zeit steht in deinen Händen.", citation: "Psalm 31 · Lutherbibel 1912", theme: "Zeit in Gottes Hand"),
        34: Entry(number: 34, text: "Schmecket und sehet, wie freundlich der HERR ist. Wohl dem, der auf ihn traut!", citation: "Psalm 34 · Lutherbibel 1912", theme: "Güte schmecken"),
        37: Entry(number: 37, text: "Befiehl dem HERRN deine Wege und hoffe auf ihn; er wird's wohl machen.", citation: "Psalm 37 · Lutherbibel 1912", theme: "Vertrauen"),
        46: Entry(number: 46, text: "Gott ist unsre Zuversicht und Stärke. Eine Hilfe in den großen Nöten, die uns getroffen haben.", citation: "Psalm 46 · Lutherbibel 1912", theme: "Zuflucht"),
        62: Entry(number: 62, text: "Meine Seele sei stille zu Gott, der mir hilft.", citation: "Psalm 62 · Lutherbibel 1912", theme: "Stille"),
        73: Entry(number: 73, text: "Aber das ist meine Freude, daß ich mich zu Gott halte und meine Zuversicht setzte auf den Herrn HERRN.", citation: "Psalm 73 · Lutherbibel 1912", theme: "Gott nahe sein"),
        91: Entry(number: 91, text: "Wer unter dem Schirm des Höchsten sitzt und unter dem Schatten des Allmächtigen bleibt, der spricht zu dem HERRN: Meine Zuversicht und meine Burg, mein Gott, auf den ich hoffe.", citation: "Psalm 91 · Lutherbibel 1912", theme: "Unter Gottes Schirm"),
        103: Entry(number: 103, text: "Lobe den HERRN, meine Seele, und vergiß nicht, was er dir Gutes getan hat.", citation: "Psalm 103 · Lutherbibel 1912", theme: "Das Gute nicht vergessen"),
        119: Entry(number: 119, text: "Dein Wort ist meines Fußes Leuchte und ein Licht auf meinem Wege.", citation: "Psalm 119 · Lutherbibel 1912", theme: "Licht für den Weg"),
        131: Entry(number: 131, text: "Ja, ich habe meine Seele gesetzt und gestillt; so ist meine Seele in mir wie ein entwöhntes Kind bei seiner Mutter.", citation: "Psalm 131 · Lutherbibel 1912", theme: "Zur Ruhe kommen"),
        143: Entry(number: 143, text: "Laß mich frühe hören deine Gnade; denn ich hoffe auf dich.", citation: "Psalm 143 · Lutherbibel 1912", theme: "Gnade am Morgen"),
        145: Entry(number: 145, text: "Der HERR ist nahe allen, die ihn anrufen, allen, die ihn mit Ernst anrufen.", citation: "Psalm 145 · Lutherbibel 1912", theme: "Gott ist nahe"),
        147: Entry(number: 147, text: "Er heilt, die zerbrochnes Herzens sind, und verbindet ihre Schmerzen.", citation: "Psalm 147 · Lutherbibel 1912", theme: "Wunden verbinden")
    ]
}

struct SavedPsalm: Identifiable, Codable, Hashable {
    let number: Int
    let text: String
    let citation: String
    let theme: String
    let savedAt: Date

    var id: Int { number }

    init(psalm: DailyPsalm, savedAt: Date = .now) {
        number = psalm.number
        text = psalm.text
        citation = psalm.citation
        theme = psalm.theme
        self.savedAt = savedAt
    }
}
