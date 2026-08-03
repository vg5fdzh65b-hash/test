import Foundation

enum RelevantTopics {
    static let editorialDate = Calendar(identifier: .gregorian).date(
        from: DateComponents(year: 2026, month: 8, day: 3)
    ) ?? .now

    static let current: [RelevantTopic] = [
        RelevantTopic(
            id: "peace-without-sides",
            tone: .peace,
            eyebrow: "Krieg & Frieden",
            title: "Beten, ohne Menschen in Lager zu teilen",
            summary: "Kriege machen Leid schnell zu einem Streit um Positionen. Christliche Hoffnung beginnt damit, jedes menschliche Leben zu sehen.",
            reflection: "Informiere dich aus überprüfbaren Quellen, vermeide entmenschlichende Sprache und bete für Betroffene, Helfende und Wege zum Frieden – unabhängig von Herkunft oder Religion.",
            prompt: "Wessen Leid wird in meinem Blick gerade unsichtbar?",
            youtubeURL: searchURL(host: "www.youtube.com", path: "/results", key: "search_query", query: "Christian prayer for peace war civilians"),
            tiktokURL: searchURL(host: "www.tiktok.com", path: "/search", key: "q", query: "prayer for peace Christian"),
            contextURL: URL(string: "https://www.icrc.org/en/where-we-work")!,
            contextSource: "International Committee of the Red Cross"
        ),
        RelevantTopic(
            id: "faith-with-discernment",
            tone: .discernment,
            eyebrow: "Glaube im Feed",
            title: "Zwischen Zeugnis, Ästhetik und Wahrheit",
            summary: "Persönliche Glaubensgeschichten, kurze Gebete und christliche Bildwelten erreichen viele Menschen auf Shorts und TikTok.",
            reflection: "Reichweite ist kein Wahrheitsbeweis. Prüfe Aussagen im Kontext, achte auf Quellen und frage, ob ein Beitrag Liebe, Freiheit und ehrliche Nachfolge fördert – oder Angst und Abwertung.",
            prompt: "Welche Stimme hilft mir wirklich, näher zu Gott und zu Menschen zu wachsen?",
            youtubeURL: searchURL(host: "www.youtube.com", path: "/results", key: "search_query", query: "Christian faith testimony discernment"),
            tiktokURL: searchURL(host: "www.tiktok.com", path: "/search", key: "q", query: "Christian testimony faith questions"),
            contextURL: URL(string: "https://ads.tiktok.com/business/en-US/next")!,
            contextSource: "TikTok Next 2026 Trend Report"
        ),
        RelevantTopic(
            id: "listen-across-faiths",
            tone: .community,
            eyebrow: "Glaubenskonflikte",
            title: "Überzeugt glauben und trotzdem zuhören",
            summary: "Religiöse Identität kann Halt geben – und zugleich politisch instrumentalisiert werden. Begegnung schützt vor einfachen Feindbildern.",
            reflection: "Unterscheide zwischen einer Religion, ihren vielfältigen Gläubigen und dem Handeln politischer Akteure. Suche Stimmen, die Würde bewahren und konkrete Zusammenarbeit ermöglichen.",
            prompt: "Wem könnte ich heute mit einer ehrlichen Frage statt mit einem Urteil begegnen?",
            youtubeURL: searchURL(host: "www.youtube.com", path: "/results", key: "search_query", query: "Christian interfaith dialogue peace"),
            tiktokURL: searchURL(host: "www.tiktok.com", path: "/search", key: "q", query: "interfaith dialogue peace"),
            contextURL: URL(string: "https://www.rfp.org/")!,
            contextSource: "Religions for Peace"
        )
    ]

    private static func searchURL(host: String, path: String, key: String, query: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host
        components.path = path
        components.queryItems = [URLQueryItem(name: key, value: query)]
        return components.url!
    }
}
