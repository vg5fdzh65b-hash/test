import Foundation

enum SampleJourney {
    static var today: Journey { journey(on: .now) }

    /// Sundays, Holy Week and Pentecost keep the season's own journey. Every other day follows
    /// the Psalm of the Day, so the daily ritual changes from one day to the next.
    static func journey(on date: Date, calendar: Calendar = .liturgical) -> Journey {
        let season = LiturgicalSeason.current(on: date, calendar: calendar)
        if !usesSeasonalJourney(on: date, season: season, calendar: calendar),
           let psalmJourney = PsalmJourneys.journey(
               for: DailyPsalm.current(on: date, calendar: calendar),
               date: date,
               calendar: calendar
           ) {
            return psalmJourney
        }
        return journey(for: season, date: calendar.startOfDay(for: date))
    }

    static func usesSeasonalJourney(on date: Date, season: LiturgicalSeason, calendar: Calendar = .liturgical) -> Bool {
        season == .holyWeek || season == .pentecost || calendar.component(.weekday, from: date) == 1
    }

    static func journey(for season: LiturgicalSeason, date: Date = .now) -> Journey {
        let content = content(for: season)
        return Journey(
            id: "daily-\(season.rawValue)",
            date: date,
            title: AppText.localized(content.title),
            subtitle: AppText.localized(content.subtitle),
            estimatedMinutes: 7,
            steps: [
            JourneyStep(
                id: "arrive",
                kind: .arrive,
                heading: AppText.localized("Komm zur Ruhe"),
                body: AppText.localized("Atme langsam ein und aus. Du musst jetzt nichts leisten. Nimm einfach wahr, dass du hier bist – und dass Gott dir bereits nahe ist."),
                citation: nil,
                prompt: AppText.localized("Nimm drei ruhige Atemzüge.")
            ),
            JourneyStep(
                id: "word",
                kind: .scripture,
                heading: AppText.localized(content.scriptureHeading),
                body: AppText.localized(content.scripture),
                citation: AppText.localized(content.citation),
                prompt: AppText.localized("Lies den Satz noch einmal langsam.")
            ),
            JourneyStep(
                id: "reflection",
                kind: .reflection,
                heading: AppText.localized(content.reflectionHeading),
                body: AppText.localized(content.reflection),
                citation: nil,
                prompt: AppText.localized(content.reflectionPrompt)
            ),
            JourneyStep(
                id: "journal",
                kind: .journal,
                heading: AppText.localized("Was ist gerade da?"),
                body: AppText.localized("Schreibe einen Gedanken auf – nur für dich. Du kannst diesen Schritt auch überspringen."),
                citation: nil,
                prompt: AppText.localized("Gott, heute bringe ich dir …")
            ),
            JourneyStep(
                id: "prayer",
                kind: .prayer,
                heading: AppText.localized(content.prayerHeading),
                body: AppText.localized(content.prayer),
                citation: nil,
                prompt: AppText.localized("Bleibe danach einen Moment in der Stille.")
            ),
            JourneyStep(
                id: "action",
                kind: .action,
                heading: AppText.localized(content.actionHeading),
                body: AppText.localized(content.action),
                citation: nil,
                prompt: AppText.localized(content.actionPrompt)
            )
            ]
        )
    }

    private struct SeasonalContent {
        let title: String
        let subtitle: String
        let scriptureHeading: String
        let scripture: String
        let citation: String
        let reflectionHeading: String
        let reflection: String
        let reflectionPrompt: String
        let prayerHeading: String
        let prayer: String
        let actionHeading: String
        let action: String
        let actionPrompt: String
    }

    private static func content(for season: LiturgicalSeason) -> SeasonalContent {
        switch season {
        case .advent:
            SeasonalContent(
                title: "Warte im Licht", subtitle: "Hoffnung Raum geben",
                scriptureHeading: "Das Licht kommt", scripture: "Und das Licht scheint in der Finsternis, und die Finsternis hat's nicht begriffen.", citation: "Johannes 1,5 · Lutherbibel 1912",
                reflectionHeading: "Sehnsucht darf bleiben", reflection: "Advent lädt dich ein, das Unfertige nicht zu übergehen. Hoffnung beginnt oft dort, wo du deine Sehnsucht ehrlich wahrnimmst.", reflectionPrompt: "Worauf hoffst du heute?",
                prayerHeading: "Gebet der Erwartung", prayer: "Gott, entzünde dein Licht in mir. Schenke mir Geduld für das Unfertige und offene Augen für dein Kommen. Amen.",
                actionHeading: "Schenke Hoffnung", action: "Setze heute ein kleines Zeichen der Hoffnung für einen Menschen, der wartet.", actionPrompt: "Mein Lichtblick für heute …"
            )
        case .christmas:
            SeasonalContent(
                title: "Gott ist nahe", subtitle: "Das Geschenk der Gegenwart empfangen",
                scriptureHeading: "Mitten unter uns", scripture: "Und das Wort ward Fleisch und wohnte unter uns.", citation: "Johannes 1,14 · Lutherbibel 1912",
                reflectionHeading: "Nähe empfangen", reflection: "Weihnachten erzählt von einem Gott, der nicht fernbleibt. Du musst keinen perfekten Ort schaffen, damit Liebe bei dir wohnen kann.", reflectionPrompt: "Wo erfährst du heute Nähe?",
                prayerHeading: "Gebet der Freude", prayer: "Gott, danke, dass du uns nahekommst. Lass deine Freude in meinem Alltag Heimat finden. Amen.",
                actionHeading: "Teile Wärme", action: "Schenke heute einem Menschen ungeteilte Aufmerksamkeit oder eine ehrliche Ermutigung.", actionPrompt: "Heute teile ich Freude mit …"
            )
        case .ordinaryTime:
            SeasonalContent(
                title: "Sei still", subtitle: "Gott in diesem Moment begegnen",
                scriptureHeading: "Sei still und erkenne", scripture: "Seid stille und erkennet, daß ich GOTT bin.", citation: "Psalm 46,10 · Lutherbibel 1912",
                reflectionHeading: "Du darfst loslassen", reflection: "Stille bedeutet nicht, dass alle Gedanken verschwinden. Sie ist eine Einladung, das festgehaltene Leben für einen Moment in Gottes Hände zu legen.", reflectionPrompt: "Was hält dich heute innerlich fest?",
                prayerHeading: "Ein schlichtes Gebet", prayer: "Gott, ich bin hier. Du kennst, was mich bewegt. Schenke mir Vertrauen für diesen Tag und hilf mir, deine Nähe wahrzunehmen. Amen.",
                actionHeading: "Nimm Frieden mit", action: "Halte heute einmal bewusst inne, bevor du auf etwas reagierst. Ein Atemzug kann Raum für einen anderen Weg schaffen.", actionPrompt: "Mein Gedanke für heute: Ich muss nicht alles allein tragen."
            )
        case .lent:
            SeasonalContent(
                title: "Kehre zum Herzen zurück", subtitle: "Ehrlich werden und neu beginnen",
                scriptureHeading: "Ein neues Herz", scripture: "Schaffe in mir, Gott, ein reines Herz und gib mir einen neuen, gewissen Geist.", citation: "Psalm 51,12 · Lutherbibel 1912",
                reflectionHeading: "Weniger kann mehr öffnen", reflection: "Fasten ist kein Beweis deiner Stärke. Es kann Raum schaffen, damit du erkennst, was dich trägt und was dich bindet.", reflectionPrompt: "Was möchtest du heute loslassen?",
                prayerHeading: "Gebet der Umkehr", prayer: "Barmherziger Gott, zeige mir liebevoll, was Veränderung braucht. Führe mich zurück zu dir und zu meinen Mitmenschen. Amen.",
                actionHeading: "Wähle das Wesentliche", action: "Verzichte heute bewusst auf eine Ablenkung und schenke die gewonnene Zeit einem Menschen oder dem Gebet.", actionPrompt: "Heute schaffe ich Raum für …"
            )
        case .holyWeek:
            SeasonalContent(
                title: "Bleibe in der Liebe", subtitle: "Den schweren Weg nicht allein gehen",
                scriptureHeading: "Liebe bis zuletzt", scripture: "Niemand hat größere Liebe denn die, daß er sein Leben läßt für seine Freunde.", citation: "Johannes 15,13 · Lutherbibel 1912",
                reflectionHeading: "Gott kennt das Leiden", reflection: "Die Karwoche gibt Schmerz und Ohnmacht einen Platz. Du musst Schweres nicht schönreden, um Gott darin zu begegnen.", reflectionPrompt: "Bei wem möchtest du heute ausharren?",
                prayerHeading: "Gebet der Hingabe", prayer: "Jesus, du kennst Angst, Schmerz und Einsamkeit. Bleibe bei allen, die leiden, und lehre mich treue Nähe. Amen.",
                actionHeading: "Bleibe an der Seite", action: "Melde dich bei einem Menschen, der gerade Schweres trägt, ohne sofort eine Lösung anzubieten.", actionPrompt: "Heute bleibe ich verbunden mit …"
            )
        case .easter:
            SeasonalContent(
                title: "Lebe aus Hoffnung", subtitle: "Neues Leben entdecken",
                scriptureHeading: "Das Leben siegt", scripture: "Was suchet ihr den Lebendigen bei den Toten? Er ist nicht hier; er ist auferstanden.", citation: "Lukas 24,5–6 · Lutherbibel 1912",
                reflectionHeading: "Ein Anfang ist möglich", reflection: "Auferstehung bedeutet nicht, dass Wunden nie da waren. Sie erzählt, dass Gottes Zukunft größer ist als das, was dich festhalten will.", reflectionPrompt: "Wo bemerkst du einen neuen Anfang?",
                prayerHeading: "Gebet der Hoffnung", prayer: "Gott des Lebens, wecke in mir neue Hoffnung. Lass mich Spuren deiner Auferstehung sehen und weitertragen. Amen.",
                actionHeading: "Feiere neues Leben", action: "Nimm heute etwas Kleines bewusst als Geschenk wahr und teile deine Freude darüber.", actionPrompt: "Heute entdecke ich neues Leben in …"
            )
        case .pentecost:
            SeasonalContent(
                title: "Atme neuen Mut", subtitle: "Dem Geist Raum geben",
                scriptureHeading: "Von Gottes Geist bewegt", scripture: "Sie wurden alle voll des Heiligen Geistes. Wir hören sie die großen Taten Gottes reden.", citation: "Apostelgeschichte 2,4.11 · Lutherbibel 1912",
                reflectionHeading: "Du bist nicht allein gesandt", reflection: "Pfingsten verbindet Verschiedenheit, Mut und Bewegung. Gottes Geist wirkt nicht nur in dir, sondern zwischen Menschen.", reflectionPrompt: "Wofür brauchst du heute Mut?",
                prayerHeading: "Gebet um Geistkraft", prayer: "Heiliger Geist, belebe mich. Gib mir Worte, die verbinden, Mut zum ersten Schritt und ein Herz, das zuhört. Amen.",
                actionHeading: "Baue eine Brücke", action: "Gehe heute einen kleinen Schritt auf jemanden zu, dessen Perspektive sich von deiner unterscheidet.", actionPrompt: "Heute wage ich …"
            )
        }
    }
}
