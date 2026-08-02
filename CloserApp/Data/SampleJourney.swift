import Foundation

enum SampleJourney {
    static let today = Journey(
        id: "sample-be-still",
        date: .now,
        title: AppText.localized("Sei still"),
        subtitle: AppText.localized("Gott in diesem Moment begegnen"),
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
                heading: AppText.localized("Sei still und erkenne"),
                body: AppText.localized("Seid still und erkennt, dass ich Gott bin."),
                citation: AppText.localized("Psalm 46,11 – Arbeitsübersetzung"),
                prompt: AppText.localized("Lies den Satz noch einmal langsam.")
            ),
            JourneyStep(
                id: "reflection",
                kind: .reflection,
                heading: AppText.localized("Du darfst loslassen"),
                body: AppText.localized("Stille bedeutet nicht, dass alle Gedanken verschwinden. Sie ist eine Einladung, das festgehaltene Leben für einen Moment in Gottes Hände zu legen."),
                citation: nil,
                prompt: AppText.localized("Was hält dich heute innerlich fest?")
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
                heading: AppText.localized("Ein schlichtes Gebet"),
                body: AppText.localized("Gott, ich bin hier. Du kennst, was mich bewegt. Schenke mir Vertrauen für diesen Tag und hilf mir, deine Nähe wahrzunehmen. Amen."),
                citation: nil,
                prompt: AppText.localized("Bleibe danach einen Moment in der Stille.")
            ),
            JourneyStep(
                id: "action",
                kind: .action,
                heading: AppText.localized("Nimm Frieden mit"),
                body: AppText.localized("Halte heute einmal bewusst inne, bevor du auf etwas reagierst. Ein Atemzug kann Raum für einen anderen Weg schaffen."),
                citation: nil,
                prompt: AppText.localized("Mein Gedanke für heute: Ich muss nicht alles allein tragen.")
            )
        ]
    )
}
