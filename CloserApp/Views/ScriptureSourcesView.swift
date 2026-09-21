import SwiftUI

/// Makes the edition and public-domain source of bundled excerpts easy to verify.
/// It does not download Scripture or send any reading activity off the device.
struct ScriptureSourcesView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "text.book.closed")
                        .font(.largeTitle)
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                    Text("Bibeltexte in Closer")
                        .font(.title2.bold())
                    Text("Die kurzen Schriftstellen in Closer stammen aus gemeinfreien Ausgaben. Die verwendete Ausgabe wird direkt bei jedem Auszug angezeigt.")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            Section("Ausgaben") {
                sourceLink(
                    title: "Deutsch · Lutherbibel 1912",
                    detail: "Gemeinfrei · Quellen- und Urheberrechtshinweis",
                    url: AppLinks.lutherBible1912
                )
                sourceLink(
                    title: "English · World English Bible",
                    detail: "Public domain · source and copyright notice",
                    url: AppLinks.worldEnglishBible
                )
            }

            Section("Hinweis") {
                Text("Closer zeigt ausgewählte kurze Auszüge und ersetzt keine vollständige Bibelausgabe oder offizielle Leseordnung.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Bibelquellen")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func sourceLink(title: LocalizedStringKey, detail: LocalizedStringKey, url: URL) -> some View {
        Link(destination: url) {
            Label {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "arrow.up.right.square")
                    .foregroundStyle(Color.closerIndigo)
            }
        }
        .accessibilityHint("Öffnet die Quellenangabe im Browser")
    }
}
