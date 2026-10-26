import SwiftUI
import WidgetKit

/// Today's Psalm, computed on the device from the date alone. The widget reads no personal data.
struct PsalmEntry: TimelineEntry {
    let date: Date
    let text: String
    let citation: String
    let theme: String
    let number: Int
    let season: LiturgicalSeason

    init(date: Date) {
        let psalm = DailyPsalm.current(on: date)
        self.date = date
        text = psalm.text
        citation = psalm.citation
        theme = psalm.theme
        number = psalm.number
        season = psalm.season
    }
}

struct PsalmProvider: TimelineProvider {
    func placeholder(in context: Context) -> PsalmEntry {
        PsalmEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (PsalmEntry) -> Void) {
        completion(PsalmEntry(date: .now))
    }

    /// One entry now and one at each of the next local midnights, so the Psalm turns over on time.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PsalmEntry>) -> Void) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let midnights = (1...3).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
        let entries = [PsalmEntry(date: .now)] + midnights.map { PsalmEntry(date: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct PsalmWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PsalmEntry

    var body: some View {
        content
            .widgetURL(URL(string: "closer://psalm"))
            .containerBackground(for: .widget) {
                LinearGradient(
                    colors: [entry.season.deepColor, Color(red: 0.07, green: 0.06, blue: 0.11)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryInline:
            Label("Psalm \(entry.number) · \(entry.theme)", systemImage: "book.closed")
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("Psalm \(entry.number)")
                    .font(.headline)
                    .widgetAccentable()
                Text(entry.text)
                    .font(.system(.caption, design: .serif))
                    .lineLimit(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .systemMedium:
            VStack(alignment: .leading, spacing: 8) {
                header
                Text(entry.text)
                    .font(.system(.body, design: .serif, weight: .medium))
                    .lineLimit(4)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                Text(entry.citation)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        default:
            VStack(alignment: .leading, spacing: 6) {
                header
                Text(entry.text)
                    .font(.system(.callout, design: .serif, weight: .medium))
                    .lineLimit(5)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                Text("Psalm \(entry.number)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var header: some View {
        HStack(spacing: 5) {
            Image(systemName: "text.book.closed.fill")
            Text(family == .systemSmall ? entry.theme : AppText.localized("Psalm des Tages"))
                .lineLimit(1)
        }
        .font(.caption2.weight(.bold))
        .textCase(.uppercase)
        .foregroundStyle(.white.opacity(0.8))
        .widgetAccentable()
    }
}

struct PsalmWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CloserPsalmWidget", provider: PsalmProvider()) { entry in
            PsalmWidgetView(entry: entry)
        }
        .configurationDisplayName(Text(AppText.localized("Psalm des Tages")))
        .description(Text(AppText.localized("Der heutige Psalm auf deinem Home- und Sperrbildschirm.")))
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}

@main
struct CloserWidgetBundle: WidgetBundle {
    var body: some Widget {
        PsalmWidget()
    }
}
