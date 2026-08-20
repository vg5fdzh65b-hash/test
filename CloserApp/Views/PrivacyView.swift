import SwiftUI

struct PrivacyView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "lock.shield.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                    Text("Dein Glaubensweg bleibt privat")
                        .font(.title2.bold())
                    Text("Closer wurde so entwickelt, dass deine persönlichen Inhalte auf deinem Gerät bleiben.")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            Section("Auf diesem Gerät gespeichert") {
                privacyRow("Freiwillige Reflexionen", systemImage: "square.and.pencil")
                privacyRow("Journey-Fortschritt und Feedback", systemImage: "checkmark.circle")
                privacyRow("Gebetsfokusse und lokale Zähler", systemImage: "hands.sparkles")
                privacyRow("Einstellungen und Erinnerungszeit", systemImage: "gearshape")
            }

            Section("Nicht gesammelt") {
                privacyRow("Kein Konto und keine Anmeldung", systemImage: "person.crop.circle.badge.xmark")
                privacyRow("Keine Werbung und kein Tracking", systemImage: "eye.slash")
                privacyRow("Keine Übertragung an Closer oder Dritte", systemImage: "network.slash")
            }

            Section("Apple Watch") {
                Text("Wenn du eine gekoppelte Apple Watch verwendest, synchronisiert Closer nur vorbereitete Tagesinhalte und den Abschlussstatus. Reflexionen, Gebetsfokusse und persönliches Feedback werden nicht übertragen.")
                    .foregroundStyle(.secondary)
            }

            Section {
                Text("Du kannst alle lokal gespeicherten Inhalte jederzeit in den Einstellungen löschen. Bevor Closer künftig zusätzliche Synchronisierung, Analyse oder Zahlungen einführt, wird diese Information aktualisiert und erforderliche Zustimmung eingeholt.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Datenschutz")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func privacyRow(_ title: LocalizedStringKey, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .accessibilityElement(children: .combine)
    }
}
