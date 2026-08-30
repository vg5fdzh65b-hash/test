import SwiftUI

struct AccessibilityView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "accessibility")
                        .font(.largeTitle)
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                    Text("Bedienungshilfen in Closer")
                        .font(.title2.bold())
                    Text("Closer ist für einen ruhigen, selbstbestimmten Weg gestaltet – mit Unterstützung für die Bedienungshilfen deines Geräts.")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            Section("VoiceOver") {
                accessibilityRow(
                    "Beschriftete Elemente",
                    detail: "Zentrale Aktionen, Tagesinhalt und Fortschritt sind mit verständlichen VoiceOver-Beschriftungen versehen.",
                    systemImage: "speaker.wave.2"
                )
            }

            Section("Text, Farbe und Bewegung") {
                accessibilityRow(
                    "Dynamische Schriftgrößen",
                    detail: "Viele Ansichten passen sich an größere Systemschrift an und ordnen Inhalte bei Bedarf untereinander an.",
                    systemImage: "textformat.size"
                )
                accessibilityRow(
                    "Mehr als Farbe",
                    detail: "Wichtige Zustände verwenden zusätzlich Text oder Symbole, nicht nur Farbe.",
                    systemImage: "circle.lefthalf.filled"
                )
                accessibilityRow(
                    "Weniger Bewegung",
                    detail: "Closer berücksichtigt die Systemeinstellung „Bewegung reduzieren“ bei seinen ruhigen Übergängen.",
                    systemImage: "figure.walk.motion"
                )
            }

            Section("Hilfe") {
                Link(destination: AppLinks.support) {
                    Label("Barrierefreiheitsfeedback senden", systemImage: "envelope")
                }
            }
        }
        .navigationTitle("Bedienungshilfen")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func accessibilityRow(_ title: LocalizedStringKey, detail: LocalizedStringKey, systemImage: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(Color.closerIndigo)
        }
        .accessibilityElement(children: .combine)
    }
}
