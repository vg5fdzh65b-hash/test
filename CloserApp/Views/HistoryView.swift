import SwiftUI

struct HistoryView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var savedPsalmsPendingDeletion: [SavedPsalm] = []

    var body: some View {
        List {
            Section("Dein sanfter Rhythmus") {
                Group {
                    if dynamicTypeSize.isAccessibilitySize {
                        VStack(spacing: 12) { insightCards }
                    } else if horizontalSizeClass == .regular {
                        HStack(spacing: 12) { insightCards }
                    } else {
                        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                            GridRow {
                                recentInsightCard
                                totalInsightCard
                            }
                            helpfulInsightCard
                                .gridCellColumns(2)
                        }
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                MomentsCalendar(days: store.daysWithMoments())
                    .padding(.vertical, 6)
            } header: {
                Text("Tage mit Gott")
            } footer: {
                Text("Jeder Punkt ist ein bewahrter Moment. Lücken zählen nicht – es gibt nichts nachzuholen.")
            }

            if !reasonsWithFeedback.isEmpty {
                Section("Was wirkt?") {
                    ForEach(reasonsWithFeedback) { reason in
                        HStack(spacing: 14) {
                            Image(systemName: reason.systemImage)
                                .font(.title3)
                                .foregroundStyle(Color.closerIndigo)
                                .frame(width: 28)
                                .accessibilityHidden(true)

                            Text(reason.title)
                                .font(.headline)

                            Spacer(minLength: 8)

                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 12) { feedbackCounts(for: reason) }
                                VStack(alignment: .trailing, spacing: 4) { feedbackCounts(for: reason) }
                            }
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                    }

                    Text("Freiwilliges Feedback, ausschließlich lokal ausgewertet.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if !store.savedPsalms.isEmpty {
                Section("Gemerkte Psalmen") {
                    ForEach(store.savedPsalms) { psalm in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(psalm.theme)
                                    .font(.headline)
                                Spacer(minLength: 12)
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(Color.closerIndigo)
                                    .accessibilityHidden(true)
                            }
                            Text(psalm.text)
                                .font(.system(.body, design: .serif))
                            Text(psalm.citation)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(psalm.savedAt.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 6)
                        .accessibilityElement(children: .combine)
                    }
                    .onDelete { offsets in
                        savedPsalmsPendingDeletion = offsets.compactMap { index in
                            guard store.savedPsalms.indices.contains(index) else { return nil }
                            return store.savedPsalms[index]
                        }
                    }

                    Text("Deine Auswahl bleibt ausschließlich auf diesem Gerät.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if store.catholicMode {
                Section("Fegefeuer-O-Meter") {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Nicht messbar", systemImage: "questionmark.circle")
                            .font(.headline)
                            .foregroundStyle(Color.closerIndigo)
                        Text("Gnade passt in keine Skala.")
                            .font(.headline)
                        Text("100 % Humor, 0 % theologische Aussage. Niemals mit Zahlungen, Ablass oder geistlichem Status verbunden.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }
            }

            Section("Deine Journeys") {
                if store.completions.isEmpty {
                    ContentUnavailableView(
                        "Noch kein Rückblick",
                        systemImage: "book.pages",
                        description: Text("Abgeschlossene Journeys erscheinen hier – ohne Druck und ohne verlorene Serien.")
                    )
                } else {
                    ForEach(store.completions) { completion in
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
                            if let feedback = completion.feedback {
                                HStack(spacing: 10) {
                                    Label(
                                        feedback == .helpful
                                            ? AppText.localized("Hilfreich")
                                            : AppText.localized("Nicht hilfreich"),
                                        systemImage: feedback == .helpful ? "hand.thumbsup" : "hand.thumbsdown"
                                    )
                                    if let reason = completion.feedbackReason {
                                        Label(reason.title, systemImage: reason.systemImage)
                                    }
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.top, 3)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
        }
        .navigationTitle("Rückblick")
        .toolbar {
            if !store.savedPsalms.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    EditButton()
                }
            }
        }
        .confirmationDialog(
            savedPsalmsPendingDeletion.count == 1 ? "Gemerkten Psalm löschen?" : "Gemerkte Psalmen löschen?",
            isPresented: isSavedPsalmDeletionConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Löschen", role: .destructive) {
                removePendingSavedPsalms()
            }
        } message: {
            Text(savedPsalmsPendingDeletion.count == 1
                 ? "Der Psalm wird nur aus deiner lokalen Merkliste entfernt."
                 : "Die ausgewählten Psalmen werden nur aus deiner lokalen Merkliste entfernt.")
        }
    }

    private var isSavedPsalmDeletionConfirmationPresented: Binding<Bool> {
        Binding(
            get: { !savedPsalmsPendingDeletion.isEmpty },
            set: { isPresented in
                if !isPresented {
                    savedPsalmsPendingDeletion = []
                }
            }
        )
    }

    private func removePendingSavedPsalms() {
        let pendingPsalms = Set(savedPsalmsPendingDeletion)
        let offsets = IndexSet(store.savedPsalms.indices.filter { index in
            pendingPsalms.contains(store.savedPsalms[index])
        })
        store.removeSavedPsalms(at: offsets)
        savedPsalmsPendingDeletion = []
    }

    @ViewBuilder
    private var insightCards: some View {
        recentInsightCard
        totalInsightCard
        helpfulInsightCard
    }

    private var recentInsightCard: some View {
        insightCard(
            value: "\(store.completionCount(inLastDays: 7))",
            label: "Momente in 7 Tagen",
            systemImage: "calendar"
        )
    }

    private var totalInsightCard: some View {
        insightCard(
            value: "\(store.completions.count)",
            label: "Journeys insgesamt",
            systemImage: "leaf"
        )
    }

    private var helpfulInsightCard: some View {
        insightCard(
            value: "\(store.helpfulCount) / \(store.helpfulCount + store.notHelpfulCount)",
            label: "Als hilfreich markiert",
            systemImage: "hand.thumbsup"
        )
    }

    private var reasonsWithFeedback: [JourneyFeedbackReason] {
        JourneyFeedbackReason.allCases.filter { reason in
            store.feedbackCount(for: reason, outcome: .helpful)
                + store.feedbackCount(for: reason, outcome: .notHelpful) > 0
        }
    }

    @ViewBuilder
    private func feedbackCounts(for reason: JourneyFeedbackReason) -> some View {
        Label(
            "\(store.feedbackCount(for: reason, outcome: .helpful))",
            systemImage: "hand.thumbsup.fill"
        )
        .foregroundStyle(.green)

        Label(
            "\(store.feedbackCount(for: reason, outcome: .notHelpful))",
            systemImage: "hand.thumbsdown.fill"
        )
        .foregroundStyle(.secondary)
    }

    private func insightCard(value: String, label: LocalizedStringKey, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(Color.closerIndigo)
                .accessibilityHidden(true)
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
        .padding(16)
        .background(Color.closerIndigo.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// The last twelve weeks as soft dots. Empty days stay quiet instead of looking like failures.
private struct MomentsCalendar: View {
    let days: Set<Date>
    private let weeks = 12

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let firstDay = calendar.date(byAdding: .weekOfYear, value: -(weeks - 1), to: weekStart) ?? today
        let columns = (0..<weeks).map { week in
            (0..<7).compactMap { offset in
                calendar.date(byAdding: .day, value: week * 7 + offset, to: firstDay)
            }
        }
        let visibleCount = days.filter { $0 >= firstDay && $0 <= today }.count

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 5) {
                ForEach(columns.indices, id: \.self) { index in
                    VStack(spacing: 5) {
                        ForEach(columns[index], id: \.self) { day in
                            Circle()
                                .fill(fill(for: day, today: today))
                                .overlay {
                                    if calendar.isDate(day, inSameDayAs: today) {
                                        Circle().stroke(Color.closerIndigo, lineWidth: 1.5)
                                    }
                                }
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
            .frame(maxWidth: 340)
            .accessibilityHidden(true)

            Text(String.localizedStringWithFormat(AppText.localized("%d Tage mit einem Moment in den letzten 12 Wochen"), visibleCount))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func fill(for day: Date, today: Date) -> Color {
        if day > today { return .clear }
        return days.contains(day) ? Color.closerIndigo : Color.closerIndigo.opacity(0.08)
    }
}
