import SwiftUI

struct RootView: View {
    @Environment(JourneyStore.self) private var store

    var body: some View {
        @Bindable var store = store

        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem { Label("Heute", systemImage: "sun.max.fill") }

            NavigationStack {
                HistoryView()
            }
            .tabItem { Label("Rückblick", systemImage: "clock.arrow.circlepath") }

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Einstellungen", systemImage: "gearshape") }
        }
        .tint(.closerIndigo)
        .sheet(isPresented: Binding(
            get: { !store.hasSeenWelcome },
            set: { if !$0 { store.hasSeenWelcome = true } }
        )) {
            WelcomeView()
                .interactiveDismissDisabled()
        }
    }
}
