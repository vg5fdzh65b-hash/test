import Foundation

enum SampleJourney {
    static let today = Journey(
        id: "sample-be-still",
        date: .now,
        title: "Sei still",
        subtitle: "Gott in diesem Moment begegnen",
        estimatedMinutes: 7,
        steps: [
            JourneyStep(
                id: "arrive",
                kind: .arrive,
                heading: "Komm zur Ruhe",
                body: "Atme langsam ein und aus. Du musst jetzt nichts leisten. Nimm einfach wahr, dass du hier bist – und dass Gott dir bereits nahe ist.",
                citation: nil,
                prompt: "Nimm drei ruhige Atemzüge."
            ),
            JourneyStep(
                id: "word",
                kind: .scripture,
                heading: "Sei still und erkenne",
                body: "Seid still und erkennt, dass ich Gott bin.",
                citation: "Psalm 46,11 – Arbeitsübersetzung",
                prompt: "Lies den Satz noch einmal langsam."
            ),
            JourneyStep(
                id: "reflection",
                kind: .reflection,
                heading: "Du darfst loslassen",
                body: "Stille bedeutet nicht, dass alle Gedanken verschwinden. Sie ist eine Einladung, das festgehaltene Leben für einen Moment in Gottes Hände zu legen.",
                citation: nil,
                prompt: "Was hält dich heute innerlich fest?"
            ),
            JourneyStep(
                id: "journal",
                kind: .journal,
                heading: "Was ist gerade da?",
                body: "Schreibe einen Gedanken auf – nur für dich. Du kannst diesen Schritt auch überspringen.",
                citation: nil,
                prompt: "Gott, heute bringe ich dir …"
            ),
            JourneyStep(
                id: "prayer",
                kind: .prayer,
                heading: "Ein schlichtes Gebet",
                body: "Gott, ich bin hier. Du kennst, was mich bewegt. Schenke mir Vertrauen für diesen Tag und hilf mir, deine Nähe wahrzunehmen. Amen.",
                citation: nil,
                prompt: "Bleibe danach einen Moment in der Stille."
            ),
            JourneyStep(
                id: "action",
                kind: .action,
                heading: "Nimm Frieden mit",
                body: "Halte heute einmal bewusst inne, bevor du auf etwas reagierst. Ein Atemzug kann Raum für einen anderen Weg schaffen.",
                citation: nil,
                prompt: "Mein Gedanke für heute: Ich muss nicht alles allein tragen."
            )
        ]
    )
}
