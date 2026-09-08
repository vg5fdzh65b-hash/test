import SwiftUI

struct WatchHomeView: View {
    @Environment(WatchJourneyStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    dailyPsalmCard

                    NavigationLink {
                        WatchPrayerView()
                    } label: {
                        Label(
                            store.completedToday ? localized("Heute vollendet", "Completed today") : localized("Gebetsmoment", "Prayer moment"),
                            systemImage: store.completedToday ? "checkmark.circle.fill" : "hands.sparkles.fill"
                        )
                    }
                    .tint(store.completedToday ? .green : .indigo)
                    .accessibilityHint(
                        localized(
                            "Öffnet den heutigen ruhigen Moment.",
                            "Opens today's quiet moment."
                        )
                    )

                    Label(
                        String(format: localized("%d Momente diese Woche", "%d moments this week"), store.snapshot.recentMoments),
                        systemImage: "heart.fill"
                    )
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(String(format: localized("%d Momente in den letzten sieben Tagen", "%d moments in the last seven days"), store.snapshot.recentMoments))
                }
                .padding(.horizontal, 4)
            }
            .navigationTitle("Closer")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(store.snapshot.season.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.indigo)
            Text(store.snapshot.title)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            Text(store.snapshot.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var dailyPsalmCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "book.closed.fill")
                .foregroundStyle(.yellow)
                .accessibilityHidden(true)
            Text(store.snapshot.psalmLabel.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.indigo)
            Text(store.snapshot.psalmText)
                .font(.system(.caption, design: .serif, weight: .medium))
                .fixedSize(horizontal: false, vertical: true)
            Text(store.snapshot.psalmCitation)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(store.snapshot.psalmCycle)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(10)
        .background(.indigo.opacity(0.16), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }

    private func localized(_ german: String, _ english: String) -> String {
        Locale.current.language.languageCode?.identifier == "de" ? german : english
    }
}

struct WatchPrayerView: View {
    @Environment(WatchJourneyStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if !store.snapshot.scripture.isEmpty {
                    step(
                        title: localized("Wort", "Scripture"),
                        symbol: "text.book.closed.fill",
                        text: store.snapshot.scripture,
                        citation: store.snapshot.citation
                    )
                }
                step(title: localized("Impuls", "Reflection"), symbol: "sparkles", text: store.snapshot.reflection)
                step(title: localized("Gebet", "Prayer"), symbol: "hands.sparkles.fill", text: store.snapshot.prayer)
                step(title: localized("Mitnehmen", "Carry with you"), symbol: "sun.max.fill", text: store.snapshot.action)

                Button {
                    store.completePrayerMoment()
                } label: {
                    Label(
                        store.completedToday ? localized("Vollendet", "Completed") : localized("Amen · Vollenden", "Amen · Complete"),
                        systemImage: store.completedToday ? "checkmark" : "heart.fill"
                    )
                }
                .tint(store.completedToday ? .green : .indigo)
                .disabled(store.completedToday)
                .accessibilityHint(
                    store.completedToday
                        ? localized(
                            "Für heute bereits abgeschlossen. Du musst nichts weiter tun.",
                            "Already completed for today. Nothing else is needed."
                        )
                        : localized(
                            "Speichert diesen Moment für heute auf deinem Gerät.",
                            "Saves this moment for today on your device."
                        )
                )
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle(localized("Heute", "Today"))
    }

    private func step(title: String, symbol: String, text: String, citation: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(.indigo)
            Text(text)
                .font(.system(.caption, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            if let citation, !citation.isEmpty {
                Text(citation)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func localized(_ german: String, _ english: String) -> String {
        Locale.current.language.languageCode?.identifier == "de" ? german : english
    }
}
