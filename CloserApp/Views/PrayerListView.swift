import SwiftUI

struct PrayerListView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showingAddPrayer = false
    @State private var prayerPendingDeletion: PrayerIntention?

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 14) {
                    Label("Deine Gebetsfokusse", systemImage: "hands.sparkles.fill")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.closerIndigo)
                    Text("Wähle allgemeine Themen, die du vor Gott bringen möchtest. Closer speichert keine Namen, Gebete oder persönlichen Notizen.")
                        .foregroundStyle(.secondary)

                    Group {
                        if dynamicTypeSize.isAccessibilitySize {
                            VStack(alignment: .leading, spacing: 12) {
                                prayerSummary
                            }
                        } else {
                            HStack(spacing: 24) {
                                prayerSummary
                            }
                        }
                    }
                }
                .padding(18)
                .background(Color.closerIndigo.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if store.activePrayerIntentions.isEmpty {
                Section {
                    ContentUnavailableView {
                        Label("Noch kein Gebetsfokus", systemImage: "heart.text.square")
                    } description: {
                        Text("Beginne mit einem allgemeinen Thema wie Dankbarkeit, Frieden oder Heilung.")
                    } actions: {
                        Button("Fokus hinzufügen") { showingAddPrayer = true }
                            .buttonStyle(.borderedProminent)
                            .tint(.closerIndigoFill)
                    }
                }
            } else {
                Section("Im Gebet begleiten") {
                    ForEach(store.activePrayerIntentions) { intention in
                        prayerRow(intention)
                    }
                }
            }

            if !store.archivedPrayerIntentions.isEmpty {
                Section("Zurückgelegt") {
                    ForEach(store.archivedPrayerIntentions) { intention in
                        prayerRow(intention)
                    }
                }
            }

            Section {
                Label("Nur Fokus und Anzahl bleiben auf diesem Gerät. Es werden keine Gebetstexte erfasst oder an die Apple Watch übertragen.", systemImage: "lock.shield")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Gebete")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showingAddPrayer = true } label: {
                    Label("Fokus hinzufügen", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddPrayer) {
            AddPrayerFocusView { focus in
                store.addPrayerIntention(focus: focus)
            }
        }
        .confirmationDialog(
            "Gebetsfokus löschen?",
            isPresented: isPrayerDeletionConfirmationPresented,
            titleVisibility: .visible
        ) {
            if let intention = prayerPendingDeletion {
                Button("Löschen", role: .destructive) {
                    store.removePrayerIntention(intention.id)
                    prayerPendingDeletion = nil
                }
            }
        } message: {
            Text("Dieser Fokus und seine lokale Anzahl an Gebetsmomenten werden von diesem Gerät entfernt.")
        }
    }

    private var isPrayerDeletionConfirmationPresented: Binding<Bool> {
        Binding(
            get: { prayerPendingDeletion != nil },
            set: { isPresented in
                if !isPresented {
                    prayerPendingDeletion = nil
                }
            }
        )
    }

    private func summaryValue(_ value: Int, label: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value.formatted()).font(.title2.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var prayerSummary: some View {
        summaryValue(store.activePrayerIntentions.count, label: "Aktive Fokusse")
        summaryValue(store.prayerMomentCount, label: "Gebetsmomente")
    }

    private func prayerRow(_ intention: PrayerIntention) -> some View {
        let prayedToday = store.hasPrayedToday(for: intention.id)
        return HStack(spacing: 14) {
            Image(systemName: intention.focus.systemImage)
                .font(.title3)
                .foregroundStyle(Color.closerIndigo)
                .frame(width: 32)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(intention.focus.title).font(.headline)
                if let date = intention.lastPrayedAt {
                    Text(String(format: AppText.localized("Zuletzt begleitet: %@"), date.formatted(date: .abbreviated, time: .omitted)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                store.recordPrayerMoment(for: intention.id)
            } label: {
                Image(systemName: prayedToday ? "checkmark.circle.fill" : "hands.sparkles")
                    .font(.title2)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .foregroundStyle(prayedToday ? Color.green : Color.closerIndigo)
            .disabled(prayedToday)
            .accessibilityLabel(
                prayedToday
                    ? AppText.localized("Heute begleitet")
                    : AppText.localized("Heute beten")
            )
            .accessibilityHint(String(format: AppText.localized("%d Gebetsmomente"), intention.prayerCount))
        }
        .padding(.vertical, 6)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) { prayerPendingDeletion = intention } label: {
                Label("Löschen", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            Button { store.togglePrayerArchive(intention.id) } label: {
                Label(intention.isArchived ? "Zurückholen" : "Zurücklegen", systemImage: intention.isArchived ? "arrow.uturn.backward" : "archivebox")
            }
            .tint(.closerIndigoFill)
        }
    }
}

private struct AddPrayerFocusView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selection: PrayerFocus = .gratitude
    let onSave: (PrayerFocus) -> Void

    var body: some View {
        NavigationStack {
            List(PrayerFocus.allCases) { focus in
                Button {
                    selection = focus
                } label: {
                    HStack {
                        Label(focus.title, systemImage: focus.systemImage)
                        Spacer()
                        if selection == focus {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.closerIndigo)
                        }
                    }
                }
                .foregroundStyle(.primary)
                .accessibilityValue(
                    selection == focus
                        ? AppText.localized("Ausgewählt")
                        : AppText.localized("Nicht ausgewählt")
                )
            }
            .navigationTitle("Gebetsfokus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hinzufügen") {
                        onSave(selection)
                        dismiss()
                    }
                    .disabled(false)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
