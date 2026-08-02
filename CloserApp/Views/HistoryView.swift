import SwiftUI

struct HistoryView: View {
    @Environment(JourneyStore.self) private var store

    var body: some View {
        Group {
            if store.completions.isEmpty {
                ContentUnavailableView(
                    "Noch kein Rückblick",
                    systemImage: "book.pages",
                    description: Text("Abgeschlossene Journeys erscheinen hier – ohne Druck und ohne verlorene Serien.")
                )
            } else {
                List(store.completions) { completion in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(completion.journeyTitle)
                            .font(.headline)
                        Text(completion.completedAt.formatted(date: .long, time: .shortened))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if !completion.reflection.isEmpty {
                            Text(completion.reflection)
                                .font(.body)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
        .navigationTitle("Rückblick")
    }
}
