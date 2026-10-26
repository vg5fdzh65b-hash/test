import Foundation

/// Weekday journeys follow the Psalm of the Day, so someone who returns tomorrow meets
/// new Scripture, a new reflection and a new prayer instead of a season-long repeat.
/// All texts are original editorial content; Scripture comes from the bundled Psalm excerpts.
enum PsalmJourneys {
    struct Content {
        let title: String
        let reflection: String
        let question: String
        let prayer: String
        let action: String
    }

    static func journey(for psalm: DailyPsalm, date: Date, calendar: Calendar = .liturgical) -> Journey? {
        guard let content = content[psalm.number] else { return nil }
        return Journey(
            id: "psalm-\(psalm.number)",
            date: calendar.startOfDay(for: date),
            title: AppText.localized(content.title),
            subtitle: String(format: AppText.localized("Psalm %d · %@"), psalm.number, psalm.theme),
            estimatedMinutes: 6,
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
                    heading: psalm.theme,
                    body: psalm.text,
                    citation: psalm.citation,
                    prompt: AppText.localized("Lies den Satz noch einmal langsam.")
                ),
                JourneyStep(
                    id: "reflection",
                    kind: .reflection,
                    heading: AppText.localized(content.title),
                    body: AppText.localized(content.reflection),
                    citation: nil,
                    prompt: AppText.localized(content.question)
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
                    heading: AppText.localized("Ein Gebet für heute"),
                    body: AppText.localized(content.prayer),
                    citation: nil,
                    prompt: AppText.localized("Bleibe danach einen Moment in der Stille.")
                ),
                JourneyStep(
                    id: "action",
                    kind: .action,
                    heading: AppText.localized("Für deinen Tag"),
                    body: AppText.localized(content.action),
                    citation: nil,
                    prompt: AppText.localized("Mein kleiner Schritt heute …")
                )
            ]
        )
    }

    static let content: [Int: Content] = [
        1: Content(
            title: "Wie ein Baum am Wasser",
            reflection: "Ein Baum wächst nicht durch Anstrengung, sondern weil seine Wurzeln Wasser finden. Auch dein Glaube darf langsam wachsen – aus dem, was dich nährt.",
            question: "Was nährt dich gerade wirklich?",
            prayer: "Gott, lass meine Wurzeln bei dir Wasser finden. Wenn mein Tag trocken wird, erinnere mich an deine Quelle. Amen.",
            action: "Lies heute einen Satz aus der Bibel zweimal – einmal am Morgen, einmal am Abend."
        ),
        4: Content(
            title: "In Frieden liegen",
            reflection: "Nicht alles muss heute gelöst werden. Der Psalm erlaubt dir, dich hinzulegen, obwohl manches offen bleibt – weil Gott wach bleibt.",
            question: "Was darfst du heute unerledigt in Gottes Hände legen?",
            prayer: "Gott, du hütest mich, wenn ich nichts mehr festhalten kann. Schenke mir Frieden für diese Nacht und Vertrauen für morgen. Amen.",
            action: "Lege heute Abend das Handy zehn Minuten früher weg und sprich den Vers vor dem Einschlafen."
        ),
        16: Content(
            title: "Der Weg zum Leben",
            reflection: "Freude ist im Psalm kein Gefühl, das man herstellen muss. Sie wächst dort, wo du in Gottes Gegenwart bleibst – auch an einem gewöhnlichen Tag.",
            question: "Wo hast du zuletzt echte Freude gespürt?",
            prayer: "Gott, zeige mir heute den nächsten Schritt auf dem Weg zum Leben. Lass mich deine Freude auch im Kleinen entdecken. Amen.",
            action: "Notiere heute Abend drei kleine Momente, die dir gutgetan haben."
        ),
        18: Content(
            title: "Fels und Burg",
            reflection: "Der Psalm stapelt Bilder: Fels, Burg, Schild. Wer so betet, kennt wackelige Zeiten – und sucht Halt, der nicht von der eigenen Stärke abhängt.",
            question: "Welches Bild für Gott trägt dich heute am meisten?",
            prayer: "Gott, sei mein Fels, wenn der Boden unter mir wankt. Hilf mir, mich auf dich zu stützen statt nur auf meine eigene Kraft. Amen.",
            action: "Erzähle heute einem Menschen, was dir in schweren Zeiten Halt gegeben hat."
        ),
        23: Content(
            title: "Ein Hirte für heute",
            reflection: "Ein Hirte rennt nicht voraus, sondern geht im Tempo der Herde. Gott führt dich nicht nach einem fremden Zeitplan, sondern dorthin, wo du aufatmen kannst.",
            question: "Wo brauchst du heute frisches Wasser?",
            prayer: "Guter Hirte, führe mich heute in deinem Tempo. Wo mir etwas fehlt, sei du mein Genug. Amen.",
            action: "Gönne dir heute eine bewusste Pause von fünf Minuten – ohne Bildschirm."
        ),
        25: Content(
            title: "Die Seele hinhalten",
            reflection: "Hoffen heißt nicht, schon alles zu wissen. Es heißt, die eigene Seele Gott hinzuhalten – mit offenen Händen statt mit fertigen Plänen.",
            question: "Worauf wartest du gerade?",
            prayer: "Gott, ich halte dir meine Seele hin, so wie sie heute ist. Lehre mich warten, ohne die Hoffnung zu verlieren. Amen.",
            action: "Bete heute für einen Menschen, der auf eine Antwort wartet."
        ),
        27: Content(
            title: "Licht gegen die Angst",
            reflection: "Der Psalm leugnet die Angst nicht, er stellt ihr eine Frage: Vor wem sollte ich mich fürchten? Mut beginnt oft damit, das Licht beim Namen zu nennen.",
            question: "Welche Sorge darf heute ins Licht kommen?",
            prayer: "Gott, du bist mein Licht. Wo Angst mich klein macht, gib mir Mut für den nächsten Schritt. Amen.",
            action: "Tu heute eine Sache, die du aus Unsicherheit aufgeschoben hast."
        ),
        31: Content(
            title: "Meine Zeit in deinen Händen",
            reflection: "Kalender, Fristen, Termine – vieles drängt. Der Psalm erinnert: Deine Zeit gehört nicht der Eile, sondern liegt in Händen, die es gut mit dir meinen.",
            question: "Welche Stunde möchtest du Gott heute besonders anvertrauen?",
            prayer: "Gott, meine Zeit steht in deinen Händen. Nimm mir die Hast und schenke mir Gegenwart. Amen.",
            action: "Plane heute zwischen zwei Terminen eine Minute Stille ein."
        ),
        34: Content(
            title: "Schmecken und sehen",
            reflection: "Glaube ist nicht nur ein Gedanke. Der Psalm lädt dich ein, Gottes Freundlichkeit mit allen Sinnen zu entdecken – in Brot, Licht und Begegnung.",
            question: "Wo hast du Gottes Freundlichkeit heute schon geschmeckt?",
            prayer: "Gott, öffne meine Sinne für deine Güte. Lass mich dankbar genießen, was du mir heute schenkst. Amen.",
            action: "Iss heute eine Mahlzeit langsam und ohne Ablenkung – und danke dafür."
        ),
        37: Content(
            title: "Befiehl dem Herrn deine Wege",
            reflection: "Befehlen heißt hier: abgeben. Nicht, weil dir alles egal ist, sondern weil du nicht jeden Weg allein vorausberechnen musst.",
            question: "Welchen Weg möchtest du heute bewusst abgeben?",
            prayer: "Gott, ich lege dir meine Wege hin – die klaren und die unklaren. Mach du es wohl, wo ich es nicht kann. Amen.",
            action: "Schreibe eine Entscheidung auf, die dich beschäftigt, und bete einmal bewusst darüber."
        ),
        42: Content(
            title: "Durst nach Gott",
            reflection: "Sehnsucht ist kein Zeichen von schwachem Glauben. Der Psalm zeigt: Wer Durst spürt, ist schon auf dem Weg zur Quelle.",
            question: "Wonach sehnt sich deine Seele gerade?",
            prayer: "Gott, meine Seele hat Durst nach dir. Begegne mir dort, wo ich mich leer fühle. Amen.",
            action: "Trinke heute bewusst ein Glas Wasser und erinnere dich dabei an Gottes Nähe."
        ),
        46: Content(
            title: "Eine Hilfe in der Not",
            reflection: "Der Psalm verspricht keine Welt ohne Erschütterung. Er beschreibt einen Gott, der mitten darin Zuflucht ist – nicht erst danach.",
            question: "Wo brauchst du heute eine Zuflucht?",
            prayer: "Gott, du bist meine Zuversicht und Stärke. Sei allen nahe, die heute Not erleben – und auch mir. Amen.",
            action: "Frage heute einen Menschen, wie es ihm wirklich geht – und höre zu."
        ),
        51: Content(
            title: "Ein neuer Anfang",
            reflection: "Der Psalm beginnt nicht mit Schuld, sondern mit Güte. Wer ehrlich wird, steht nicht vor einem Richter ohne Herz, sondern vor großer Barmherzigkeit.",
            question: "Was möchtest du heute ehrlich vor Gott bringen?",
            prayer: "Barmherziger Gott, sieh mich mit deiner Güte an. Schenke mir Mut zur Wahrheit und einen neuen Anfang. Amen.",
            action: "Bitte heute jemanden um Verzeihung – oder vergib dir selbst einen kleinen Fehler."
        ),
        62: Content(
            title: "Stille zu Gott",
            reflection: "Stille ist hier keine Leere, sondern Ausrichtung. Die Seele wird ruhig, weil sie weiß, wohin sie sich wenden kann.",
            question: "Was macht es dir heute schwer, still zu werden?",
            prayer: "Gott, meine Seele wird still vor dir. Nimm den Lärm in mir und lass mich bei dir ankommen. Amen.",
            action: "Halte heute eine Minute Stille – mit dem Atemgebet oder ganz ohne Hilfsmittel."
        ),
        63: Content(
            title: "Früh wache ich zu dir",
            reflection: "Bevor der Tag dich in Anspruch nimmt, darfst du dich ausrichten. Ein erster Gedanke an Gott kann den ganzen Tag anders färben.",
            question: "Was ist dein erster Gedanke an diesem Tag?",
            prayer: "Gott, du bist mein Gott. Ich suche dich in diesem Tag – zeige dich mir in dem, was kommt. Amen.",
            action: "Sprich morgen nach dem Aufwachen einen Satz zu Gott, bevor du aufs Handy schaust."
        ),
        67: Content(
            title: "Gesegnet, um zu segnen",
            reflection: "Segen ist im Psalm nie nur privat. Gottes leuchtendes Angesicht soll durch uns weiterstrahlen – zu allen Völkern und zu den Menschen nebenan.",
            question: "Wem möchtest du heute Segen wünschen?",
            prayer: "Gott, segne mich und lass mich ein Segen sein. Lass dein Licht durch mich zu Freundlichkeit werden. Amen.",
            action: "Schreibe heute jemandem eine kurze Nachricht mit einem guten Wunsch."
        ),
        73: Content(
            title: "Gott nahe sein",
            reflection: "Der Psalmbeter hat gezweifelt und gerungen. Am Ende steht keine perfekte Antwort, sondern eine Entscheidung: Ich halte mich zu Gott.",
            question: "Was hilft dir, dich heute zu Gott zu halten?",
            prayer: "Gott, auch mit meinen Fragen halte ich mich zu dir. Sei du meine Zuversicht, wenn ich nicht alles verstehe. Amen.",
            action: "Nimm heute eine offene Frage mit ins Gebet, statt sie wegzuschieben."
        ),
        80: Content(
            title: "Lass dein Angesicht leuchten",
            reflection: "Der Psalm betet gemeinsam: Tröste uns. Heilung geschieht oft nicht allein, sondern dort, wo Menschen einander Gottes Licht zusprechen.",
            question: "Wer braucht heute Trost – vielleicht auch du?",
            prayer: "Gott, lass dein Angesicht über uns leuchten. Tröste die Müden und heile, was verwundet ist. Amen.",
            action: "Bete heute bewusst für einen Menschen, der krank oder erschöpft ist."
        ),
        85: Content(
            title: "Gnade erinnern",
            reflection: "Der Psalm erinnert sich an frühere Gnade, um heute hoffen zu können. Was Gott schon getan hat, wird zum Grund für Vertrauen in das, was kommt.",
            question: "An welche gute Wendung in deinem Leben erinnerst du dich?",
            prayer: "Gott, du warst gnädig, und du bist es noch. Schenke Versöhnung, wo Beziehungen zerbrochen sind. Amen.",
            action: "Mache heute einen kleinen Schritt auf einen Menschen zu, mit dem es schwierig ist."
        ),
        91: Content(
            title: "Unter dem Schirm des Höchsten",
            reflection: "Schatten bedeutet in einem heißen Land Schutz und Erholung. Bei Gott zu bleiben heißt, einen Ort zu haben, an dem du aufatmen kannst.",
            question: "Wo findest du heute Schatten und Schutz?",
            prayer: "Gott, du bist meine Zuversicht und meine Burg. Behüte mich und alle, die mir anvertraut sind. Amen.",
            action: "Sprich heute für einen geliebten Menschen einen Segen aus – laut oder still."
        ),
        96: Content(
            title: "Ein neues Lied",
            reflection: "Ein neues Lied entsteht nicht aus Routine. Es wächst, wenn du Gottes Handeln jeden Tag neu wahrnimmst.",
            question: "Was war heute neu oder überraschend gut?",
            prayer: "Gott, gib mir ein neues Lied für diesen Tag. Lass meine Freude auch andere ermutigen. Amen.",
            action: "Höre oder singe heute bewusst ein Lied, das dich zu Gott führt."
        ),
        98: Content(
            title: "Er tut Wunder",
            reflection: "Staunen ist eine Form des Gebets. Wer staunt, hört auf, alles zu bewerten, und beginnt zu empfangen.",
            question: "Worüber hast du zuletzt gestaunt?",
            prayer: "Gott, öffne mir die Augen für deine Wunder im Alltag. Lass mich staunen, statt nur zu funktionieren. Amen.",
            action: "Schau heute eine Minute lang bewusst in den Himmel."
        ),
        103: Content(
            title: "Vergiss nicht das Gute",
            reflection: "Unser Gedächtnis hält Schweres oft fester als Gutes. Der Psalm übt das Gegenteil: Er zählt auf, was Gott Gutes getan hat.",
            question: "Welches Gute möchtest du heute nicht vergessen?",
            prayer: "Gott, ich lobe dich für das Gute in meinem Leben. Lass mich dankbar bleiben, auch an schweren Tagen. Amen.",
            action: "Schreibe drei Dinge auf, für die du heute dankbar bist."
        ),
        104: Content(
            title: "Lobe den Herrn, meine Seele",
            reflection: "Psalm 104 schaut auf Wolken, Wasser, Tiere und Licht. Die ganze Schöpfung wird zum Fenster, durch das Gottes Größe sichtbar wird.",
            question: "Wo hat dich die Schöpfung zuletzt berührt?",
            prayer: "Schöpfer Gott, ich lobe dich für die Welt, die du liebst. Hilf mir, achtsam mit ihr umzugehen. Amen.",
            action: "Geh heute ein paar Minuten nach draußen und nimm bewusst etwas Lebendiges wahr."
        ),
        118: Content(
            title: "Dies ist der Tag",
            reflection: "Der Psalm sagt nicht: Dies ist ein perfekter Tag. Er sagt: Dies ist der Tag, den Gott macht – auch mit allem, was noch unfertig ist.",
            question: "Was macht diesen Tag trotz allem zu einem Geschenk?",
            prayer: "Gott, dies ist dein Tag. Lass mich ihn annehmen, wie er ist, und deine Freude darin finden. Amen.",
            action: "Beginne heute eine Aufgabe mit dem Satz: Dies ist der Tag, den Gott macht."
        ),
        119: Content(
            title: "Ein Licht auf meinem Weg",
            reflection: "Eine Leuchte erhellt nicht die ganze Strecke, nur den nächsten Schritt. Gottes Wort gibt oft genau so viel Licht, wie du heute brauchst.",
            question: "Welcher nächste Schritt liegt heute vor dir?",
            prayer: "Gott, dein Wort sei mein Licht für den nächsten Schritt. Schenke mir Geduld, wenn ich den Weg noch nicht ganz sehe. Amen.",
            action: "Schreibe den Vers auf einen Zettel und trage ihn heute bei dir."
        ),
        121: Content(
            title: "Woher kommt mir Hilfe?",
            reflection: "Der Blick zu den Bergen ist ein Blick nach oben, weg von der eigenen Enge. Hilfe beginnt manchmal damit, den Kopf zu heben.",
            question: "Wobei brauchst du heute Hilfe?",
            prayer: "Gott, meine Hilfe kommt von dir. Behüte mein Gehen und mein Kommen an diesem Tag. Amen.",
            action: "Bitte heute jemanden um Hilfe, statt alles allein zu tragen."
        ),
        126: Content(
            title: "Großes an uns getan",
            reflection: "Dankbarkeit verändert den Blick zurück und nach vorn. Wer sich an Gottes Güte erinnert, kann auch unter Tränen säen und auf Freude hoffen.",
            question: "Was hat Gott Großes an dir getan?",
            prayer: "Gott, du hast Großes an uns getan. Ich danke dir und vertraue dir an, was noch wachsen muss. Amen.",
            action: "Danke heute einem Menschen konkret für etwas, das er für dich getan hat."
        ),
        130: Content(
            title: "Aus der Tiefe",
            reflection: "Auch aus der Tiefe darf gebetet werden. Der Psalm zeigt: Klage ist kein Ende des Glaubens, sondern oft sein ehrlichster Anfang.",
            question: "Was möchtest du Gott heute ehrlich klagen?",
            prayer: "Gott, aus der Tiefe rufe ich zu dir. Höre meine Stimme und halte mich, bis es wieder hell wird. Amen.",
            action: "Wenn dich heute etwas schwer belastet, sprich mit einem vertrauten Menschen oder einer Seelsorgerin bzw. einem Seelsorger darüber."
        ),
        131: Content(
            title: "Eine gestillte Seele",
            reflection: "Ein Kind, das bei seiner Mutter zur Ruhe kommt, muss nichts mehr erreichen. Der Psalm lädt dich ein, für einen Moment einfach bei Gott zu sein.",
            question: "Was darf heute einfach ruhen?",
            prayer: "Gott, stille meine Seele bei dir. Ich muss jetzt nichts leisten, nur da sein. Amen.",
            action: "Lass heute bewusst eine Erwartung an dich selbst los."
        ),
        139: Content(
            title: "Ganz gekannt",
            reflection: "Von Gott gekannt zu sein ist keine Überwachung, sondern Zuwendung. Gott sieht auch das, was du selbst noch nicht in Worte fassen kannst.",
            question: "Was an dir möchte heute gesehen werden?",
            prayer: "Gott, du kennst mich besser als ich mich selbst. Lass mich in deinem liebevollen Blick zur Ruhe kommen. Amen.",
            action: "Sage heute einem Menschen, was du an ihm schätzt."
        ),
        143: Content(
            title: "Früh deine Gnade hören",
            reflection: "Der Psalm bittet darum, den Tag mit Gnade zu beginnen statt mit Druck. Was du zuerst hörst, prägt oft, wie du durch den Tag gehst.",
            question: "Was möchtest du heute zuerst hören?",
            prayer: "Gott, lass mich heute deine Gnade hören, bevor die Stimmen des Tages laut werden. Zeige mir den Weg, den ich gehen soll. Amen.",
            action: "Beginne morgen mit einem Satz der Dankbarkeit, bevor du Nachrichten liest."
        ),
        145: Content(
            title: "Gott ist nahe",
            reflection: "Gottes Nähe hängt nicht an großen Worten. Der Psalm sagt: nahe allen, die ihn anrufen – auch mit einem einzigen ehrlichen Satz.",
            question: "Welcher eine Satz ist heute dein Gebet?",
            prayer: "Gott, du bist nahe. Ich rufe dich an, so wie ich bin, und vertraue, dass du hörst. Amen.",
            action: "Sprich heute dreimal zwischendurch ein kurzes Gebet: Gott, du bist da."
        ),
        147: Content(
            title: "Er verbindet die Wunden",
            reflection: "Der Psalm spricht zart von zerbrochenen Herzen. Gott übergeht Schmerz nicht, sondern verbindet ihn – oft langsam und durch Menschen.",
            question: "Welche Wunde darf heute behutsam angesehen werden?",
            prayer: "Gott, heile, was in mir und in anderen zerbrochen ist. Lass mich geduldig mit meinem Herzen sein. Amen.",
            action: "Gönne dir heute etwas, das dir guttut, ohne es dir verdienen zu müssen."
        )
    ]
}
