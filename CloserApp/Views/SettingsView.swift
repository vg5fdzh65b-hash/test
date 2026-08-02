import SwiftUI

struct SettingsView: View {
    @Environment(JourneyStore.self) private var store
    @State private var showingResetConfirmation = false

    var body: some View {
        @Bindable var store = store

        Form {
            Section("Jahreszeiten") {
                Picker("Halbkugel", selection: $store.hemisphere) {
                    ForEach(Hemisphere.allCases, id: \.self) { hemisphere in
                        Text(hemisphere.title).tag(hemisphere)
                    }
                }
                Text("Damit natürliche Jahreszeiten zu deinem Standort passen.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Deine Daten") {
                Label("Reflexionen bleiben auf diesem Gerät", systemImage: "lock.shield")
                Button("Alle lokalen Daten löschen", role: .destructive) {
                    showingResetConfirmation = true
                }
            }

            Section("Über Closer") {
                LabeledContent("Version", value: "0.1.0")
                Text("Helping people grow closer to God, one day at a time.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Einstellungen")
        .confirmationDialog(
            "Alle lokalen Daten löschen?",
            isPresented: $showingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Daten endgültig löschen", role: .destructive) {
                store.resetAllData()
            }
        } message: {
            Text("Fortschritt und Reflexionen werden von diesem Gerät entfernt.")
        }
    }
}
