import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var showingResetConfirmation = false
    @State private var showingReminderPermissionAlert = false
    @State private var reminderRequestID = UUID()

    var body: some View {
        @Bindable var store = store

        Form {
            Section("Tägliche Erinnerung") {
                Toggle("Erinnerung aktivieren", isOn: reminderEnabledBinding)

                if store.reminderEnabled {
                    DatePicker(
                        "Zeit",
                        selection: reminderTimeBinding,
                        displayedComponents: .hourAndMinute
                    )
                }

                Text("Eine freundliche lokale Erinnerung – ohne Druck und ohne verlorene Serien.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Vorlesen") {
                Picker("Tempo", selection: $store.readingPace) {
                    ForEach(ReadingPace.allCases) { pace in
                        Text(pace.title).tag(pace)
                    }
                }
                Text("Closer nutzt die Stimme deines Geräts. Eine natürlichere Stimme kannst du unter Einstellungen > Bedienungshilfen > Gesprochene Inhalte > Stimmen laden.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Widget & Siri") {
                Label("Halte den Home- oder Sperrbildschirm gedrückt, tippe auf Bearbeiten und füge das Closer-Widget „Psalm des Tages“ hinzu.", systemImage: "square.grid.2x2")
                Label("Sag zum Beispiel: „Psalm des Tages in Closer“ oder „Eine Minute Stille mit Closer“.", systemImage: "mic")
            }
            .font(.subheadline)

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

            Section("Glaubenstradition") {
                Toggle("Catholic Mode", isOn: $store.catholicMode)
                Text("Zeigt optionale katholische Akzente. Die tägliche Kern-Journey bleibt ökumenisch offen.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Deine Daten") {
                Label("Reflexionen bleiben auf diesem Gerät", systemImage: "lock.shield")
                NavigationLink {
                    PrivacyView()
                } label: {
                    Label("Datenschutz in Closer", systemImage: "hand.raised")
                }
                Button("Alle lokalen Daten löschen", role: .destructive) {
                    showingResetConfirmation = true
                }
            }

            Section("Hilfe & Rechtliches") {
                Link(destination: AppLinks.support) {
                    Label("Support öffnen", systemImage: "questionmark.circle")
                }
                NavigationLink {
                    ScriptureSourcesView()
                } label: {
                    Label("Bibelquellen", systemImage: "text.book.closed")
                }
                NavigationLink {
                    AccessibilityView()
                } label: {
                    Label("Bedienungshilfen in Closer", systemImage: "accessibility")
                }
                Link(destination: AppLinks.privacyPolicy) {
                    Label("Datenschutzerklärung öffnen", systemImage: "doc.text")
                }
            }

            Section("Über Closer") {
                LabeledContent("Version", value: AppBuildInfo.current.displayValue)
                Text("Helping people grow closer to God, one day at a time.")
                    .foregroundStyle(.secondary)
                ShareLink(item: AppLinks.appStore) {
                    Label("Closer weiterempfehlen", systemImage: "square.and.arrow.up")
                }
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
            Text("Fortschritt, Reflexionen, Psalmen und Gebetsfokusse werden von diesem Gerät entfernt.")
        }
        .alert("Benachrichtigungen sind deaktiviert", isPresented: $showingReminderPermissionAlert) {
            Button("Einstellungen öffnen") {
                guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
                openURL(settingsURL)
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Du kannst Benachrichtigungen später in den iOS-Einstellungen für Closer erlauben.")
        }
        .onChange(of: store.catholicMode) { _, _ in
            // Catholic Mode changes the reading-cycle context included in the Watch snapshot.
            PhoneWatchSyncService.shared.pushSnapshot(from: store)
        }
        .onChange(of: store.hemisphere) { _, _ in
            // The Watch header includes the natural season chosen for this hemisphere.
            PhoneWatchSyncService.shared.pushSnapshot(from: store)
        }
    }

    private var reminderEnabledBinding: Binding<Bool> {
        Binding(
            get: { store.reminderEnabled },
            set: { enabled in
                let requestID = UUID()
                reminderRequestID = requestID
                if enabled {
                    let hour = store.reminderHour
                    let minute = store.reminderMinute
                    Task {
                        let granted = await ReminderService.enableDailyReminder(
                            hour: hour,
                            minute: minute
                        )
                        guard requestID == reminderRequestID else { return }
                        store.reminderEnabled = granted
                        showingReminderPermissionAlert = !granted
                    }
                } else {
                    ReminderService.disableDailyReminder()
                    store.reminderEnabled = false
                }
            }
        )
    }

    private var reminderTimeBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    from: DateComponents(hour: store.reminderHour, minute: store.reminderMinute)
                ) ?? .now
            },
            set: { date in
                let hour = Calendar.current.component(.hour, from: date)
                let minute = Calendar.current.component(.minute, from: date)
                store.reminderHour = hour
                store.reminderMinute = minute
                let requestID = UUID()
                reminderRequestID = requestID
                Task {
                    let granted = await ReminderService.enableDailyReminder(
                        hour: hour,
                        minute: minute
                    )
                    guard requestID == reminderRequestID else { return }
                    store.reminderEnabled = granted
                    showingReminderPermissionAlert = !granted
                }
            }
        )
    }
}
